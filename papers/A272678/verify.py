#!/usr/bin/env python3
"""Verify first occurrences and the decimal stream scan for A272678."""

import argparse
from collections import Counter
from itertools import count
from math import isqrt
from pathlib import Path

from gaps import exact, first_square, hit, parameters

HERE = Path(__file__).resolve().parent


def table(path):
    entries = []
    for line in Path(path).read_text().splitlines():
        row = line.split('#')[0].split()
        if row:
            n, value = map(int, row)
            assert n == len(entries)
            entries.append(value)
    return entries


def check(path, contents, write):
    if write:
        path.write_text(contents)
    assert path.read_text() == contents


def brute():
    seen = {}
    for m in range(exact(6)[0]+1):
        d, _ = first_square(m)
        seen.setdefault(d, m)
    assert [seen[n] for n in range(7)] == [exact(n)[0] for n in range(7)]
    for H in (100, 1000, 10000, 100000):
        via_gaps = [H//4 + isqrt(k*H-1) + k for k in range(1, H//4+1)]
        assert via_gaps == [m for m in range(H) if not hit(m, H)]


def large_exact(n):
    """Evaluate every gap through the first success with full-sized integers."""
    import gmpy2 as g
    H = g.mpz(10)**(n-1)
    D = H//10
    for k in count(1):
        m = H//4 + g.isqrt(k*H-1) + k
        if g.isqrt((m+1)*D-1)**2 < m*D:
            return k


def scan(write):
    last = 0
    records, counts = [], Counter()
    for n, k in parameters(10**6):
        counts[k] += 1
        if n <= 1200:
            assert k == exact(n)[1]
        if k > last:
            assert large_exact(n) == k
            records.append((n, k))
            last = k
    assert sum(counts.values()) == 10**6-2 and records[-1] == (872260, 17)
    text = '# Record pairs n k for n from 3 through 1000000\n'
    text += ''.join(f'{n} {k}\n' for n, k in records)
    text += '# Frequencies k count\n'
    text += ''.join(f'{k} {counts[k]}\n' for k in range(1, last+1))
    check(HERE / 'records.txt', text, write)
    print('All k through n=1000000 scanned. Each record checked by full integer roots.')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--write', action='store_true', help='regenerate local data')
    parser.add_argument('--million', action='store_true', help='check records using gmpy2')
    parser.add_argument('--tables', type=Path, help='directory of reference files')
    args = parser.parse_args()
    brute()
    answer = [exact(n)[0] for n in range(1001)]
    assert answer[:19] == [
        0, 2, 5, 35, 296, 2600, 25317, 251416, 2504474, 25010000, 250044723,
        2500100000, 25000316228, 250002000003, 2500004472137, 25000010000000,
        250000044721361, 2500000141421358, 25000000316227767]
    check(HERE / 'b272678.txt', ''.join(f'{i} {m}\n' for i, m in enumerate(answer)),
          args.write)
    print('Gap enumeration through H=100000 and all 1001 local values verified.')
    if args.tables:
        assert table(args.tables / 'a272678.txt') == answer
        print("Wu's 1001 upper bounds are exact.")
        for seq, length, extract in [('018796', 100001, lambda d, w: w*w),
                                     ('018851', 20001, lambda d, w: w),
                                     ('272677', 20001, lambda d, w: d)]:
            old = table(args.tables / f'b{seq}.txt')
            assert len(old) == length
            assert all(extract(*first_square(m)) == x for m, x in enumerate(old))
            print(f'A{seq} matched at all {length} indices.')
    if args.million:
        scan(args.write)


if __name__ == '__main__':
    main()
