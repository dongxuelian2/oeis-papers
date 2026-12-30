#!/usr/bin/env python3
"""Force odd prime factors of a square-index offset on the zero anchor."""

from collections import defaultdict
from functools import cache
from math import gcd, lcm, prod

from verify_anchor_forcing import A, B, I, M, factors, mp, primes, val
from verify_composite_lifting import generalized_round


PANEL_MULTIPLIER_RESIDUE = int(
    "87045807135233071011799809909782676376711989345627789500360349096"
    "15141688958224188311513128476490933486065431495901844316456942901"
    "6141453673847619741622582501840131423758432967563955196915833347"
)


def valuation_below(value, prime, precision):
    """Return the valuation capped at precision for an integer, with zero assigned the cap."""
    if value == 0:
        return precision
    exponent = 0
    while exponent < precision and value % prime == 0:
        value //= prime
        exponent += 1
    return exponent


def local_linear_profile(shift, prime, period):
    """Give the value parity and quotient unit when the linear term controls the class."""
    assert shift % period == 0 and period % prime != 0
    for precision in (3, 6, 12):
        modulus = prime**precision
        # period*prime**(precision-1) is a common period modulo modulus.
        exponent = shift % (period * prime**(precision - 1))
        lucas = mp(A, exponent, modulus)
        pell = mp(B, exponent, modulus)
        value = (-lucas[0] + 2*lucas[1] + pell[0]) % modulus
        value_depth = valuation_below(value, prime, precision)
        if value_depth == precision:
            continue
        matrix_depth = min(
            valuation_below((entry - identity) % modulus, prime, precision)
            for power in (lucas, pell)
            for entry, identity in zip(power, I)
        )
        if value_depth < 2*matrix_depth:
            unit = value // prime**value_depth * pow(period, -1, prime) % prime
            return value_depth % 2, unit
        return None
    return None


def verify_squarefree_support(profiles):
    """Reject squarefree kernels supported on primes at most 1,050,000."""
    unknown = [p for p in primes(1_050_000) if p not in profiles]
    assert len(profiles) == 78_330 and len(unknown) == 3_804
    known_kernel = prod(p for p, (parity, _) in profiles.items() if parity)
    assert known_kernel % 120 == 29
    basis = {}
    for count, (p, (parity, unit)) in enumerate(profiles.items(), 1):
        exponent = (p - 1) // 2
        known_unit = (known_kernel // p if parity else known_kernel) % p
        rhs = int(pow(unit * known_unit % p, exponent, p) == p - 1)
        row = sum(1 << j for j, q in enumerate(unknown) if pow(q, exponent, p) == p - 1)
        while row:
            pivot = row.bit_length() - 1
            if pivot not in basis:
                basis[pivot] = row, rhs
                break
            old_row, old_rhs = basis[pivot]
            row ^= old_row
            rhs ^= old_rhs
        if not row and rhs:
            assert (count, len(basis)) == (3_806, 3_804)
            print("Zero anchor: a prime greater than 1,050,000 divides the offset to odd valuation.")
            return
    raise AssertionError("Expected an inconsistent squarefree-support system")


def force_with_unit_characters(divisor, residual_orders, periods, offset_exponent):
    """Intersect the unit condition at q with the tests of residual period q."""
    groups = defaultdict(list)
    for p, period in residual_orders:
        residual = period // gcd(divisor, period)
        if residual == 5 or residual in periods:
            groups[residual].append((p, period, divisor % period))

    forced = []
    for q, witnesses in sorted(groups.items()):
        if q == 5:
            scaled_divisor = divisor // M
            depth = valuation_below(scaled_divisor, 5, divisor.bit_length())
            assert depth % 2 == 1
            leading_unit = 3 * (scaled_divisor // 5**depth) % 5
        else:
            period = periods[q]
            if divisor % period:
                continue
            depth = offset_exponent(q)
            profile = local_linear_profile(period * q**depth, q, period)
            if profile is None:
                continue
            parity, unit = profile
            assert parity == 0
            leading_unit = (divisor // q**depth) * unit % q

        if all(
            any(pow(val((step * t - 1) % period, p), (p - 1) // 2, p) == p - 1
                for p, period, step in witnesses)
            for t in range(1, q) if pow(leading_unit * t % q, (q - 1) // 2, q) == 1
        ):
            forced.append(q)
    return forced


def verify_panel_saturation(divisor, residual_orders, orders, offset_exponent):
    """Certify a unit multiplier at every prime in the panel simultaneously."""
    modulus = lcm(*(period // gcd(divisor, period) for _, period in residual_orders))
    t = PANEL_MULTIPLIER_RESIDUE
    assert modulus.bit_length() == 646 and 0 < t < modulus and gcd(t, modulus) == 1
    residual_primes = set()
    for p, period in residual_orders:
        value = val((divisor * t - 1) % period, p)
        assert pow(value, (p - 1) // 2, p) == 1, (p, value)
        residual_primes.add(p)

    scaled_divisor = divisor // M
    for p in (2, 3):
        assert modulus % p and valuation_below(scaled_divisor, p, divisor.bit_length()) % 2 == 0
    depth = valuation_below(scaled_divisor, 5, divisor.bit_length())
    assert depth % 2 == 1 and modulus % 5 == 0
    assert pow((scaled_divisor // 5**depth) * t % 5, 2, 5) == 4

    for p, period in orders:
        if p in residual_primes:
            continue
        depth = offset_exponent(p)
        profile = local_linear_profile(period * p**depth, p, period)
        assert profile is not None and profile[0] == 0, p
        if modulus % p == 0:
            _, unit = profile
            unit = (divisor // p**depth) * unit * t % p
            assert pow(unit, (p - 1) // 2, p) == 1, (p, unit)


def verify_zero_branch(combined_divisor, orders):
    scaled_offset = combined_divisor // M
    assert scaled_offset * M == combined_divisor
    assert scaled_offset % 3**6 == 0 and scaled_offset // 3**6 % 3 == 2
    assert valuation_below(scaled_offset, 5, 6) == 4
    assert valuation_below(scaled_offset, 11, 6) == 3
    starting_divisor = combined_divisor * 9 * 5 * 11

    @cache
    def starting_exponent(p):
        return valuation_below(starting_divisor, p, starting_divisor.bit_length())

    @cache
    def factor_exponents(period):
        return tuple((q, valuation_below(period, q, period.bit_length())) for q in factors(period))

    extra = {}

    def current_exponent(p):
        return starting_exponent(p) + extra.get(p, 0)

    def in_current_divisor(period):
        return all(current_exponent(q) >= needed for q, needed in factor_exponents(period))

    def increasing_pass():
        previous = 0
        for p, period in orders:
            assert p > previous and all(q < p for q, _ in factor_exponents(period))
            previous = p
            if in_current_divisor(period):
                shift = period * p**current_exponent(p)
                profile = local_linear_profile(shift, p, period)
                if profile is not None and profile[0]:
                    extra[p] = extra.get(p, 0) + 1

    increasing_pass()
    assert len(extra) == 77_309
    intermediate = starting_divisor * prod(p**e for p, e in extra.items())
    assert intermediate.bit_length() == 1_438_096

    def residual_periods(cap=None):
        selected = []
        for p, period in orders:
            residual = prod(q**max(0, needed - current_exponent(q))
                            for q, needed in factor_exponents(period))
            if residual > 1 and (cap is None or residual <= cap):
                selected.append((p, period))
        return selected

    selected = residual_periods(2000)
    assert len(selected) == 152
    multiplier, forced = generalized_round(-1, intermediate, selected, cap=2000, singleton_cap=2000)
    assert multiplier == 113 * 131 and forced == [(113, 113), (131, 131)]
    for p, _ in forced:
        extra[p] = extra.get(p, 0) + 1

    increasing_pass()
    strengthened = starting_divisor * prod(p**e for p, e in extra.items())
    assert (len(extra), sum(extra.values())) == (77_343, 77_345)
    assert strengthened.bit_length() == 1_438_722
    assert strengthened - 2 >= 10**433_090
    print("Zero anchor: 77,345 additional prime factors counted with multiplicity.")
    print("Zero anchor: the interval [0, 10^433090] contains zero square indices on this branch.")

    profiles = {}
    for p, period in orders:
        if in_current_divisor(period):
            offset_depth = current_exponent(p)
            profile = local_linear_profile(period * p**offset_depth, p, period)
            if profile is not None:
                parity, unit = profile
                assert parity == 0, (p, offset_depth)
                profiles[p] = offset_depth % 2, unit
    selected = residual_periods(2000)
    assert len(selected) == 132
    multiplier, forced = generalized_round(-1, strengthened, selected, cap=2000, singleton_cap=2000)
    assert multiplier == 1 and forced == []
    print("Zero anchor: certified a fixed point for the selected prime and residual-period ranges.")
    verify_squarefree_support(profiles)

    periods = dict(orders)
    remaining = residual_periods()
    assert len(remaining) == 165
    forced = force_with_unit_characters(strengthened, remaining, periods, current_exponent)
    assert forced == [13, 97, 107]
    for p in forced:
        extra[p] = extra.get(p, 0) + 2

    increasing_pass()
    final_divisor = starting_divisor * prod(p**e for p, e in extra.items())
    assert (len(extra), sum(extra.values())) == (77_366, 77_371)
    assert final_divisor.bit_length() == 1_439_126
    assert final_divisor - 2 >= 10**433_219
    remaining = residual_periods()
    assert len(remaining) == 145
    assert force_with_unit_characters(final_divisor, remaining, periods, current_exponent) == []
    print("Zero anchor: unit characters force 13², 97² and 107² in the multiplier.")
    print("Zero anchor: the combined descent excludes the branch through 10^433219.")
    verify_panel_saturation(final_divisor, remaining, orders, current_exponent)
    print("Zero anchor: the full local prime panel allows multipliers coprime to the panel.")
