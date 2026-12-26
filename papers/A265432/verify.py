#!/usr/bin/env python3
"""Check inverse tables, two-prefix minima, and the rational log estimate."""

import argparse
from bisect import bisect_left, bisect_right
from fractions import Fraction as F
from itertools import islice
from math import gcd, isqrt
from pathlib import Path

from squares import common, eligible, first, forward, is_square, minimum_at, scale

HERE = Path(__file__).resolve().parent


def log_bounds(m):
    x = F(m-1, m+1)
    s = 2*sum(x**j / j for j in range(1, 120, 2))
    return s, s + 2*x**121 / (121*(1-x*x))


def factor_gap():
    a, b = log_bounds(2)
    c, d = log_bounds(5)
    p, q = 97879, 227268
    assert gcd(p, q) == 1
    assert F(p,q)-F(1,10*q*q) < a/d < b/c < F(p,q)+F(1,10*q*q)
    minima = []
    for width in range(2, 16):
        B = 10**width
        N = B*B//10
        gap = min(abs(u-N//u) for i in range(2*width) for j in range(2*width)
                  for u in [2**i * 5**j])
        minima.append(F(gap*gap, B))
    assert min(minima) == F(9,16) and minima.index(F(9,16)) == 2
    print('Logarithm interval and all small factor gaps verified.')


def by_all_factors(n, bound):
    """Independent A247885 search with (w-v)(w+v) = n*10^d.

    Enumerate all divisors in the interval for w-v, including imprimitive
    pairs. Supply a candidate bound to delimit the search.
    """
    H, a, b = n, 0, 0
    while H % 2 == 0:
        a += 1
        H //= 2
    while H % 5 == 0:
        b += 1
        H //= 5
    divs = [h for h in range(1, H+1) if H % h == 0]
    powers = [5**j for j in range(len(str(bound)) + b + 1)]
    B = 1
    for d in range(1, len(str(bound))+1):
        B *= 10
        N = n*B
        hi = isqrt(N)
        lo = max(1, hi-isqrt(B)-1)
        best = B
        for h in divs:
            for i in range(1, d+a):
                part = h << i
                if part > hi:
                    break
                left = bisect_left(powers, (lo+part-1)//part, 0, b+d+1)
                right = bisect_right(powers, hi//part, 0, b+d+1)
                for j in range(left, right):
                    u = part*powers[j]
                    v = (N//u-u)//2
                    if B//10 <= v*v < best:
                        best = v*v
        if best < B:
            return best
    raise AssertionError(n)


def table(path):
    data = []
    for line in path.read_text().splitlines():
        row = line.split('#')[0].split()
        if row:
            i, value = map(int, row)
            assert i == (data[-1][0]+1 if data else i)
            data.append((i, value))
    return data


def write_or_check(name, content, write):
    path = HERE / name
    if write:
        path.write_text(content)
    assert path.read_text() == content


def bfile(seq, values, write):
    content = ''.join(f'{i} {n}\n' for i, n in enumerate(values, 1))
    write_or_check(f'b{seq}.txt', content, write)


def inverse_tables(write):
    raw, primitive, inv, at = [], [], [], []
    for k, v in eligible():
        m = first(k)
        if len(raw) < 10000:
            raw.append(k)
            at.append(m)
        if k % 10:
            primitive.append(k)
            inv.append(m)
            B = scale(k)
            assert 0 <= m < 10*B
            assert forward(m) == k and is_square(m*B+k)
            if len(primitive) <= 500:
                assert minimum_at(m, k)
                t = 10*v
                assert any(minimum_at(1+2*v*s+B*s*s, k) for s in (t, 2*t))
        else:
            assert m == -1
        if len(primitive) == 10000:
            break
    for d, expected in enumerate([1, 15, 217], 1):
        indices = []
        for k in range(10**(d-1), 10**d):
            if k % 10 and is_square(10**d+k):
                indices.append(next(m for m in range(218) if minimum_at(m, k)))
        assert max(indices) == expected
    for k in primitive:
        B = scale(k)
        if B >= 10**4:
            v = isqrt(B+k)
            assert any(minimum_at(1+v*t+B*t*t//4,k)
                       for j in range(1,7) for t in (-j,j))
    assert inv[:20] == [1, 15, 14, 13, 12, 217, 0, 215, 45, 213,
                        44, 43, 209, 42, 207, 2, 573, 1327, 572, 130]
    assert is_square(12996) and forward(129) == 6
    # Check first occurrences independently by scanning the forward sequence.
    scan = {}
    for m in range(20001):
        scan.setdefault(forward(m), m)
    for k, m in zip(primitive, inv):
        assert scan.get(k) == (m if m <= 20000 else None)
    bfile('272684', primitive, write)
    bfile('272685', inv, write)
    bfile('273369', at, write)
    print('Verified 10000 entries in each local inverse/primitive table.')
    return raw, at


def square_table(original, write):
    values = [next(common(0, n)) for n in range(1, 10001)]
    bfile('247885', values, write)
    fixes = []
    for n, k in enumerate(values, 1):
        other = int(str(n)+str(k))
        assert is_square(k) and is_square(other)
        assert by_all_factors(n, k) == k
        if original is not None:
            old = original[n]
            if k != old:
                assert k < old and is_square(old) and is_square(int(str(n)+str(old)))
                fixes.append((n, isqrt(k), isqrt(other)))
    if original is not None:
        assert len(fixes) == 63 and fixes[0] == (1494, 225, 12225)
        content = '# n  sqrt(k)  sqrt(concat(n,k))\n'
        content += ''.join(f'{n} {v} {w}\n' for n, v, w in fixes)
        write_or_check('corrections.txt', content, write)
        print('A247885: all 63 differences from the 2014 table are strict improvements.')
    else:
        fixes = [tuple(map(int, line.split())) for line in
                 (HERE / 'corrections.txt').read_text().splitlines()[1:]]
        assert len({n for n, _, _ in fixes}) == len(fixes) == 63
        for n, v, w in fixes:
            assert v*v == values[n-1] and w*w == int(str(n)+str(v*v))
    print('A247885: all 10000 minima matched the full factor search.')


def reference_tests(folder, raw, at):
    def ref(seq):
        return table(folder / f'b{seq}.txt')
    for seq, end, func in [
        ('265432', 20000, forward),
        ('272682', 10000, lambda m: isqrt(m*scale(forward(m))+forward(m))),
        ('272683', 10000, lambda m: isqrt(scale(forward(m))+forward(m)))]:
        data = ref(seq)
        assert data[0][0] == 0 and data[-1][0] == end
        assert all(func(i) == value for i, value in data)
        print(f'A{seq}: all indices 0 through {end} matched.')
    data = ref('272671')
    assert data == [(i, k) for i, (k, _) in enumerate(islice(eligible(), 20000), 1)]
    assert raw == [k for _, k in data[:len(raw)]]
    assert ref('273369') == list(enumerate(at[:62], 1))
    primitive = list(common(1, 2, 1000))
    assert list(enumerate(primitive, 1)) == table(folder / 'a272672.txt')
    data = ref('272672')
    full = []
    for k in primitive:
        while k <= data[-1][1]:
            full.append(k)
            k *= 100
    assert list(enumerate(sorted(full), 1)) == data
    print('A272671, A273369 and both A272672 reference tables matched.')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--write', action='store_true', help='regenerate local b-files')
    parser.add_argument('--tables', type=Path, help='directory of reference files')
    args = parser.parse_args()
    factor_gap()
    raw, at = inverse_tables(args.write)
    original = None
    if args.tables:
        reference_tests(args.tables, raw, at)
        original = dict(table(args.tables / 'b247885.txt'))
    square_table(original, args.write)


if __name__ == '__main__':
    main()
