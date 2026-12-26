#!/usr/bin/env python3
"""Check the union of the two exact enumerations of decimal square cuts."""

import argparse
from collections import Counter
from decimal import Decimal, localcontext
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


def check_constructions():
    # The two prefix roots of an example at distance one are 136 and 43.
    n = 136**2 * 10**14 + 5594375**2
    assert n == 43**2 * 10**15 + 25125625**2 and cuts(n) == [14, 15]
    # Check both possible residues in the construction with outer blocks 16.
    for exponent in (303, 909, 1515):
        T = 10**exponent
        assert (T+1) % 91 == (T-1) % 111 == 0
        a, b = (T+1)//91 * 111, (T-1)//111 * 91
        V, U = 2*(a+b), 2*(a-b)
        n = V**2+16
        assert V % 10 == 0 and U % 10 == 4 and n == 16*T**2 + U**2
        assert n % 101**2 == {101: 6464, 303: 3737}[exponent % 404]
        assert cuts(n) == [2, 2*exponent]
    print('Examples at distance 1 and with outer blocks 16 checked up to 3032 digits.')


def check_adjacent():
    """Enumerate Pell representatives and recompute the leading coefficient."""
    expected = {1: [(1, 0)], 4: [(2, 0)], 6: [(4, 1), (16, 5)],
                9: [(3, 0), (7, 2), (13, 4)]}
    with localcontext() as ctx:
        ctx.prec = 50
        total = Decimal(0)
        ten = Decimal(10)
        for L in range(1, 10):
            pairs = []
            for v in range(isqrt(36*L-1)+1):
                u = isqrt(10*v*v+L)
                if u*u == 10*v*v+L:
                    pairs.append((u, v))
            assert pairs == expected.get(L, [])
            K = L
            for p in (2, 5):
                while K % p == 0:
                    K //= p
            tau = sum(K % i == 0 for i in range(1, K+1))
            ratio = ten.sqrt()*(1+Decimal(1+L).sqrt())/(1+Decimal(1+10*L).sqrt())
            total += len(pairs)*2*tau*ratio.ln()/Decimal(5).ln()
        kappa = total*ten.ln()/(4*(19+6*ten.sqrt()).ln())
        assert int(kappa*10**10) == 7808204951
        print('Adjacent widths: all seven Pell representatives checked, kappa_1 =', kappa)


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


def audit_outer(path):
    todo = set(jobs(outer=True))
    counts = Counter()
    remaining = 0
    values = set()
    for line in path.read_text().splitlines():
        if line.startswith('#'):
            assert remaining == 0
            a, gap, tail, tested, remaining = map(int, line[1:].split())
            todo.remove((a, gap, tail))
            assert tested == len(roots(a))*sum(w % 10 != 0 for w in roots(tail))
            counts[a + gap + tail] += tested
        else:
            g, d, n = map(int, line.split())
            assert remaining > 0 and g == gap and d == tail
            assert len(str(n)) == a+g+d and n % 10 and n not in values
            assert cuts(n) == [d, d+g], (n, cuts(n))
            values.add(n)
            remaining -= 1
    assert not todo and remaining == 0
    assert counts == Counter({length: 45040 for length in range(37, 49)})
    print('Outer blocks:', sum(counts.values()), 'root pairs,',
          len(values), 'distinct integers, each with exactly two cuts.')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--narrow', type=Path, help='output of narrow.cpp')
    parser.add_argument('--wide', type=Path, help='output of wide.py')
    parser.add_argument('--outer', type=Path, help='output of wide.py --outer')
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
    if args.outer:
        audit_outer(args.outer)
    check_constructions()
    check_adjacent()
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
