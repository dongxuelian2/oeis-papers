#!/usr/bin/env python3
"""Check the odd residue reductions and the zero-anchor quadratic roots."""

from verify_anchor_forcing import A, B, I, mp, primes
from verify_extended_lifting import period
from verify_zero_branch_descent import valuation_below


def value_at_offset(h, t, modulus):
    lucas, pell = mp(A, h*t, modulus), mp(B, h*t, modulus)
    return (-lucas[0] + 2*lucas[1] + pell[0]) % modulus


def matrix_depth(p, h):
    """Lift the period matrices through twice their common depth."""
    for precision in (3, 6, 12):
        modulus = p**precision
        lucas, pell = mp(A, h, modulus), mp(B, h, modulus)
        depth = min(
            valuation_below((entry - identity) % modulus, p, precision)
            for power in (lucas, pell)
            for entry, identity in zip(power, I)
        )
        if 2*depth < precision:
            break
    else:
        raise AssertionError((p, h, "period depth"))

    assert h % 2 == 0 and depth >= 1
    return depth, lucas, pell


def quadratic_reduction(p, depth, lucas, pell):
    """Find the two coefficients modulo p in the quadratic case."""
    modulus = p**(2*depth + 1)
    positive = -lucas[0] + 2*lucas[1] + pell[0]
    negative = -lucas[3] - 2*lucas[1] + pell[3]
    linear = (positive - negative) * pow(2, -1, modulus) % modulus
    scale = p**(2*depth)
    if linear % scale:
        return None
    assert (positive - linear) % scale == 0
    quadratic = (positive - linear) // scale % p
    assert quadratic and pow(quadratic, (p - 1) // 2, p) == pow(10, (p - 1) // 2, p)
    linear //= scale
    return depth, -linear * pow(quadratic, -1, p) % p, quadratic


def lift_root(p, h, depth, residue, digits):
    root = residue
    for k in range(1, digits):
        place = p**k
        modulus = p**(2*depth + k + 1)
        candidates = [
            root + j*place for j in range(p)
            if value_at_offset(h, root + j*place, modulus) == 0
        ]
        assert len(candidates) == 1, (p, k)
        root = candidates[0]
    return root


def verify():
    test_primes = [p for p in primes(10**6) if p > 5]
    assert len(test_primes) == 78_495
    found = []
    for p in test_primes:
        h = period(p)
        depth, lucas, pell = matrix_depth(p, h)
        if p % 4 == 1 and p % 5 in (1, 4):
            scale = p**depth
            assert lucas[1] % scale == pell[1] % scale == 0
            fibonacci_unit = lucas[1] // scale % p
            pell_unit = pell[1] // scale % p
            if fibonacci_unit and pell_unit:
                assert (pell_unit**2 + 5*fibonacci_unit**2) % p, (p, h)
        reduction = quadratic_reduction(p, depth, lucas, pell)
        if reduction is not None:
            found.append((p, h, *reduction))
    assert found == [(19, 360, 1, 4, 15), (307, 616, 1, 297, 1)]
    anchors = {
        19: (12, 1350020572964207),
        307: (8, 9 * 69800898470995632160 % 307**8),
    }
    for p, h, depth, residue, quadratic in found:
        root = lift_root(p, h, depth, residue, 12)
        digits, reference = anchors[p]
        assert root % p**digits == reference
        # Sample both root neighborhoods with exact recurrence arithmetic.
        for center in (0, root):
            for k in range(1, 6):
                t = center + 2*p**k
                other = t - root
                vt = valuation_below(t, p, 12)
                vo = valuation_below(other, p, 12)
                valuation = 2*depth + vt + vo
                value = value_at_offset(h, t, p**(valuation + 1))
                unit = quadratic * (t // p**vt) * (other // p**vo) % p
                assert value == p**valuation * unit
    print("Verified reduction degree at most two for odd residue classes at 78,495 primes.")
    print("Verified both quadratic cases and their roots through 12 p-adic digits.")


if __name__ == "__main__":
    verify()
