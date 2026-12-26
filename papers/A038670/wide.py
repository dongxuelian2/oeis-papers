#!/usr/bin/env python3
"""Enumerate the two outer cuts needed for A192993 at large separations."""

import argparse
from math import isqrt
from multiprocessing import get_context
from pathlib import Path


def initialize():
    global pari, form
    from cypari2 import Pari
    pari = Pari()
    pari.allocatemem(64_000_000, 256_000_000, silent=True)
    pari.default('nbthreads', 1)
    pari.default('factor_proven', 1)
    assert int(pari.default('factor_proven')) == 1
    form = pari.Qfb(1, 0, -10)


def smaller_solutions(K, odd):
    """All 0 < U, U^2 <= 2*K with U^2 - (10 if odd else 1)*V^2 = -K."""
    if not odd:
        for f in pari(K).divisors():
            f = int(f)
            if f*f >= K:
                break
            h = K//f
            if (h-f) % 2 == 0 and (h-f)**2 <= 8*K:
                yield (h-f)//2, (h+f)//2
        return

    # Within each orbit choose the first strictly positive U, keeping V > 0.
    for sol in form.qfbsolve(-K, 3):
        u, v = map(int, sol)
        assert u*u - 10*v*v == -K
        if v < 0:
            u, v = -u, -v
        while u <= 0:
            u, v = 19*u + 60*v, 6*u + 19*v
        while 19*u > 60*v:
            u, v = 19*u - 60*v, 19*v - 6*u
        assert v > 0 and u > 0 and u*u - 10*v*v == -K
        if u*u <= 2*K:
            yield u, v


def roots(width):
    return range(isqrt(10**(width-1)-1)+1, isqrt(10**width-1)+1)


def enumerate_pair(job):
    a, g, d = job
    B = 10**(d+g)
    scale = 10**(d//2)
    tail = 10**d
    hits = set()
    attempts = 0
    for x in roots(a):
        prefix = x*x*B
        for w in roots(d):
            if w % 10 == 0:
                continue
            attempts += 1
            K = prefix-w*w
            for u, v in smaller_solutions(K, d % 2):
                if v % scale or not B//10 <= u*u < B:
                    continue
                n = prefix+u*u
                assert n == (v//scale)**2*tail+w*w
                hits.add(n)
    return job, attempts, sorted(hits)


def wide_pair(job):
    try:
        return enumerate_pair(job)
    except Exception as exc:
        # Keep PARI objects inside the process that owns its arithmetic stack.
        raise RuntimeError(f'Failed at {job}: {exc}') from None


def jobs(outer=False):
    if outer:
        # Three cuts from 37 to 48 digits with at most eight digits
        # in the two outside blocks combined.
        for length in range(37, 49):
            for d in range(1, 8):
                for a in range(1, 9-d):
                    yield a, length-a-d, d
        return
    # Two cuts through 23 digits. Three cuts through 36 digits.
    for g in range(13, 35):
        cap = 36 if g >= 26 else 23
        for a in range(1, cap-g):
            for d in range(1, cap-g-a+1):
                yield a, g, d


def small_check():
    initialize()
    for odd in (False, True):
        for K in range(1, 10001):
            direct = set()
            for v in range(1, isqrt(3*K//(10 if odd else 1))+1):
                u2 = (10 if odd else 1)*v*v-K
                if u2 > 0 and isqrt(u2)**2 == u2:
                    direct.add((isqrt(u2), v))
            assert set(smaller_solutions(K, odd)) == direct, (K, odd)
    print('Both norm equations agree with direct enumeration for 1 <= K <= 10000.')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('output', type=Path, nargs='?')
    parser.add_argument('-j', type=int, default=1)
    parser.add_argument('--test', action='store_true')
    parser.add_argument('--outer', action='store_true',
                        help='check the outer blocks in the 37–48 digit search')
    args = parser.parse_args()
    if not __debug__:
        parser.error('Enable Python assertions for verification.')
    if args.test:
        small_check()
    if args.output is None:
        return
    with get_context('spawn').Pool(args.j, initializer=initialize) as pool:
        work = sorted(jobs(args.outer), key=lambda t: -(sum(t)+2*(t[0]+t[2])))
        results = []
        for result in pool.imap_unordered(wide_pair, work):
            results.append(result)
            if len(results) % 10 == 0:
                print(f'{len(results)}/{len(work)} width triples checked', flush=True)
        results.sort()
    with args.output.open('w') as out:
        for (a, g, d), count, numbers in results:
            print('#', a, g, d, count, len(numbers), file=out)
            for n in numbers:
                print(g, d, n, file=out)
    print(len(results), 'width triples,', sum(t[1] for t in results), 'root pairs,',
          sum(len(t[2]) for t in results), 'solutions.')


if __name__ == '__main__':
    main()
