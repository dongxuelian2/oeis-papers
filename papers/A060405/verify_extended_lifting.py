#!/usr/bin/env python3
"""Extend the square-index exclusion using exact recurrence periods."""

from argparse import ArgumentParser
from math import gcd, lcm
from verify_anchor_forcing import A, B, I, M, ANCHORS, factors, four_anchors, mp, primes, val
from verify_composite_lifting import generalized_round
from verify_extension import forced_divisor
from verify_shifted_dyadic import CERTIFIED_DEPTH, verify_offset_depths
from verify_zero_branch_descent import verify_zero_branch


PRIME_BOUND = 1_000_000
LIFT_CAP = 2_000
INITIAL_DEPTH = 14
BOUND_EXPONENT = 1200
COFACTOR_WITNESSES = {3: (193549, 127), -3: (297911, 31), -1: (196831, 3)}
EXPECTED = {
    3: ((171, 455), (151, 897), (4, 903), (0, 903)),
    -3: ((170, 451), (154, 901), (2, 904), (0, 904)),
    -1: ((188, 3760), (12, 3777), (0, 3777)),
}


def period(q):
    # For an inert eigenvalue lambda, lambda^(q+1) is the determinant -1.
    periods = []
    for matrix, discriminant in ((A, 5), (B, 8)):
        split = pow(discriminant, (q - 1) // 2, q) == 1
        h = q - 1 if split else 2 * (q + 1)
        for p in factors(h):
            while h % p == 0 and mp(matrix, h // p, q) == I:
                h //= p
        assert mp(matrix, h, q) == I
        periods.append(h)
    return lcm(*periods)



def verify_odd_cofactor_classes(divisors, orders):
    """Exclude whole residue classes of the odd cofactor at unbounded depths."""
    for r, (p, expected_modulus) in COFACTOR_WITNESSES.items():
        h = orders[p]
        depth, step = (CERTIFIED_DEPTH + 2, 4) if r == -1 else (CERTIFIED_DEPTH + 1, 2)
        odd_part = divisors[r] >> INITIAL_DEPTH
        base = odd_part * pow(2, depth, h) % h
        modulus = h // gcd(base, h)
        assert modulus == expected_modulus and modulus % 2 == 1

        orbit = {1}
        t = step % modulus
        while t != 1:
            orbit.add(t)
            t = t * step % modulus
        forbidden = {
            j for j in range(modulus)
            if all(pow(val((r + base*j*t) % h, p), (p - 1) // 2, p) == p - 1
                   for t in orbit)
        }
        assert forbidden == orbit, (r, forbidden, orbit)
    print("Verified odd-cofactor exclusions at all remaining depths.")



def certificate(deepen_zero=False):
    assert four_anchors() == sorted(r % M for r in ANCHORS)
    zero_divisor = forced_divisor()
    test_primes = [q for q in primes(PRIME_BOUND) if q > 5]
    assert len(test_primes) == 78_495
    orders = [(q, period(q)) for q in test_primes]
    print(f"Verified periods for {len(orders):,} primes", flush=True)

    divisors = {}
    for r, expected in EXPECTED.items():
        divisor = zero_divisor if r == -1 else M
        for count, digits in expected:
            multiplier, forced = generalized_round(
                r, divisor, orders, cap=LIFT_CAP, singleton_cap=LIFT_CAP
            )
            divisor *= multiplier
            assert (len(forced), len(str(divisor))) == (count, digits)
            print(f"Anchor {r}: {count} prime powers, {digits} digits", flush=True)
        assert multiplier == 1
        assert (divisor & -divisor) == 2**INITIAL_DEPTH
        divisors[r] = divisor

    verify_offset_depths(divisors)
    verify_odd_cofactor_classes(divisors, dict(orders))
    combined = {}
    for r, divisor in divisors.items():
        depth = CERTIFIED_DEPTH + 1
        if r == -1 and depth % 2:
            depth += 1
        combined[r] = lcm(divisor, 2**depth)

    # The norm descent excludes the even anchor -2.
    limit = min(r + divisor - 1 for r, divisor in combined.items())
    assert limit >= 10**BOUND_EXPONENT
    print(f"Together with the even-index theorem, only index 3 survives in [0, 10^{BOUND_EXPONENT}].")
    if deepen_zero:
        verify_zero_branch(combined[-1], orders)
    return combined


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--zero-branch", action="store_true", help="replay the deeper zero-anchor descent")
    certificate(deepen_zero=parser.parse_args().zero_branch)
