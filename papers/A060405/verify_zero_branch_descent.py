#!/usr/bin/env python3
"""Force odd prime factors of a square-index offset on the zero anchor."""

from functools import cache
from math import prod

from verify_anchor_forcing import A, B, I, M, factors, mp


def valuation_below(value, prime, precision):
    """Return the valuation capped at precision for an integer, with zero assigned the cap."""
    if value == 0:
        return precision
    exponent = 0
    while exponent < precision and value % prime == 0:
        value //= prime
        exponent += 1
    return exponent


def forces_prime(divisor, prime, period):
    if divisor % period:
        return False
    for precision in (3, 6, 12):
        modulus = prime**precision
        # period*prime**(precision-1) is a common period modulo modulus.
        shift = divisor % (period * prime**(precision - 1))
        lucas = mp(A, shift, modulus)
        pell = mp(B, shift, modulus)
        value = (-lucas[0] + 2*lucas[1] + pell[0]) % modulus
        value_depth = valuation_below(value, prime, precision)
        if value_depth == precision:
            continue
        matrix_depth = min(
            valuation_below((entry - identity) % modulus, prime, precision)
            for power in (lucas, pell)
            for entry, identity in zip(power, I)
        )
        return value_depth < 2*matrix_depth and value_depth % 2 == 1
    return False


def verify_zero_branch(combined_divisor, orders):
    scaled_offset = combined_divisor // M
    assert scaled_offset * M == combined_divisor
    assert scaled_offset % 3**6 == 0 and scaled_offset // 3**6 % 3 == 2
    assert valuation_below(scaled_offset, 5, 6) == 4
    assert valuation_below(scaled_offset, 11, 6) == 3
    divisor = combined_divisor * 9 * 5 * 11

    @cache
    def starting_exponent(p):
        return valuation_below(divisor, p, divisor.bit_length())

    forced = set()
    previous = 0
    for p, period in orders:
        assert p > previous
        previous = p
        support = factors(period)
        assert all(q < p for q in support)
        if any(valuation_below(period, q, period.bit_length()) >
               starting_exponent(q) + (q in forced) for q in support):
            continue
        # This smaller period multiple has the same p-adic valuation
        # as the current divisor and already divides a square-index offset.
        shift = period * p**starting_exponent(p)
        if forces_prime(shift, p, period):
            forced.add(p)

    strengthened = divisor * prod(forced)
    assert len(forced) == 77_309
    assert strengthened.bit_length() == 1_438_096
    assert strengthened - 2 >= 10**432_900
    print(f"Zero anchor: {len(forced):,} additional prime factors forced.")
    print("No zero-anchor square index in [0, 10^432900].")
