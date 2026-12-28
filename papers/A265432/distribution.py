#!/usr/bin/env python3
"""Compute the first-index distribution for a complete decimal width."""

import argparse
from fractions import Fraction
from math import isqrt

from squares import first, roots


def mixed_root(v, d):
    """Lemma 5.2 when the equal-sign root v lies below the mixed cutoff."""
    u = v
    r = s = 0
    while u % 2 == 0:
        r += 1
        u //= 2
    while u % 5 == 0:
        s += 1
        u //= 5
    if d - 2*r < 3 or d - 2*s < 1:
        return None
    g = v//u
    P = 2**(d-2*r-2)
    Q = 5**(d-2*s)
    if u >= P*Q:
        return None
    z = pow(Q, -1, P)
    residue = (2*z*Q-1)*u % (2*P*Q)
    return g*min(residue, 2*P*Q-residue)


def sample(d):
    B = 10**d
    count = exceptions = total = raw = 0
    for v in range(isqrt(B+B//10-1)+1, isqrt(2*B-1)+1):
        if v % 10 == 0:
            continue
        k = v*v-B
        W = min(w for w in roots(k) if w != v)
        test = mixed_root(v, d)
        if test is not None:
            assert test == W
        candidate = (W*W-k)//B
        m = first(k)
        assert 0 <= candidate <= m
        count += 1
        exceptions += candidate != m
        raw += candidate
        total += m
    return count, exceptions, Fraction(raw, count*B), Fraction(total, count*B)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--digits', type=int, default=8, help='largest width, at least 2')
    args = parser.parse_args()
    print('digits   values   exceptions   candidate mean    first-index mean')
    for digits in range(2, args.digits+1):
        n, e, raw_mean, mean = sample(digits)
        print(f'{digits:6d} {n:8d} {e:12d} {float(raw_mean):16.10f} {float(mean):19.10f}')
    print('Limiting normalized mean:', Fraction(37, 3472))
