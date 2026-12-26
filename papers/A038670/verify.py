#!/usr/bin/env python3
"""Check the union of the two exact enumerations of decimal square cuts."""

import argparse
from collections import Counter
from math import isqrt
from pathlib import Path

from wide import jobs, roots

HERE = Path(__file__).resolve().parent


def cuts(n):
    result = []
    b = 10
    m = 1
    while b <= n:
        p, r = divmod(n, b)
        if r*10 >= b and isqrt(p)**2 == p and isqrt(r)**2 == r:
            result.append(m)
        b *= 10
        m += 1
    return result


def read_table(file, start):
    result = []
    for line in file.read_text().splitlines():
        row = line.split('#')[0].split()
        if row:
            i, value = map(int, row)
            assert i == start+len(result)
            result.append(value)
    return result


def brute():
    # Construct every concatenation below 10^8 without using a gap argument.
    counts = Counter()
    for d in range(1, 8):
        for x in range(1, isqrt(10**(8-d)-1)+1):
            left = x*x*10**d
            for y in roots(d):
                counts[left+y*y] += 1
    assert max(counts.values()) == 2
    return sorted(n for n, count in counts.items() if count == 2)


def audit(narrow, wide):
    numbers = set()
    report = ['# g, prefix pairs, suffix pairs, matched integers']
    small = {}
    large = {}
    observed = Counter()
    for file, short in [(narrow, True), (wide, False)]:
        for line in file.read_text().splitlines():
            if line.startswith('#'):
                if short:
                    g, p, s, t = map(int, line[1:].split())
                    assert g not in small
                    small[g] = (p, s, t)
                else:
                    a, g, d, tested, t = map(int, line[1:].split())
                    assert tested == len(roots(a))*sum(w % 10 != 0 for w in roots(d))
                    assert (a, g, d) not in large
                    large[a, g, d] = tested, t
            else:
                g, d, n = map(int, line.split())
                assert n < 10**36 and n % 10 and n not in numbers
                assert cuts(n) == [d, d+g], (g, d, n, cuts(n))
                numbers.add(n)
                observed[g if short else (len(str(n))-g-d, g, d)] += 1
    assert set(small) == set(range(1, 13)) and set(large) == set(jobs())
    assert set(observed) <= set(small) | set(large)
    for g, (p, s, t) in sorted(small.items()):
        assert t == observed[g]
        report.append(f'{g} {p} {s} {t}')
    report.append('# g, outer root pairs, matched integers')
    for job, (_, t) in large.items():
        assert t == observed[job]
    for g in sorted({key[1] for key in large}):
        rows = [v for k, v in large.items() if k[1] == g]
        report.append(f'{g} {sum(r[0] for r in rows)} {sum(r[1] for r in rows)}')
    print('All cuts recomputed for', len(numbers), 'distinct primitive integers.')
    full = []
    for n in numbers:
        while n < 10**23:
            full.append(n)
            n *= 100
    assert len(set(full)) == len(full)
    return sorted(full), '\n'.join(report)+'\n'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--narrow', type=Path, help='output of narrow.cpp')
    parser.add_argument('--wide', type=Path, help='output of wide.py')
    parser.add_argument('--write', action='store_true', help='regenerate both data files')
    parser.add_argument('--tables', type=Path, help='directory with original OEIS b-files')
    args = parser.parse_args()
    if not __debug__:
        parser.error('Enable Python assertions for verification.')
    if bool(args.narrow) != bool(args.wide) or (args.write and not args.wide):
        parser.error('Supply both search outputs to audit or regenerate the tables.')
    table_path = HERE / 'b192993.txt'
    report_path = HERE / 'counts.txt'
    if args.narrow:
        seq, counts = audit(args.narrow, args.wide)
        table = ''.join(f'{i} {v}\n' for i, v in enumerate(seq, 1))
        if args.write:
            table_path.write_text(table)
            report_path.write_text(counts)
        assert table_path.read_text() == table and report_path.read_text() == counts
    seq = read_table(table_path, 1)
    assert seq == sorted(set(seq)) and all(len(cuts(n)) == 2 for n in seq)
    assert [v for v in seq if v < 10**8] == brute()
    assert [sum(v < 10**k for v in seq) for k in (18, 21, 23)] == [5649, 12262, 19804]
    print('Direct enumeration below 10^8 and all 19804 table rows verified.')
    if args.tables:
        for code in ('192993', '038670'):
            old = read_table(args.tables / f'b{code}.txt', 1)
            assert len(old) >= 5649 and old == seq[:len(old)]
            print(f'A{code} matched at {len(old)} indices.')
        old = read_table(args.tables / 'b193095.txt', 0)
        assert len(old) >= 10001 and old == [len(cuts(i)) for i in range(len(old))]
        print('A193095 matched at', len(old), 'indices.')


if __name__ == '__main__':
    main()
