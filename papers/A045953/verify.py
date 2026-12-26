#!/usr/bin/env python3
"""Exact term and digit counts for A045953, with independent insertion tests."""

import argparse
from pathlib import Path


def residues(width):
    """Smaller nontrivial idempotent modulo each 10^t by CRT."""
    for t in range(1, width + 1):
        a, b = 2**t, 5**t
        u = a * pow(a, -1, b)
        yield min(u, a*b + 1 - u)


def terms(k, roots):
    """Proposition 2.1, with duplicates removed across different cuts."""
    if k == 1:
        return {0, 1}
    M = 10**k
    A = M // 10
    ans = {A, A+1}
    T = 1
    for t in range(1, k):
        T *= 10
        r = roots[t-1]
        ans.add(M + 1 - r)
        if 2*r*A + r*r < T*A:
            ans.add(A + r)
        if (T - 2*r)*M <= (T - r)**2:
            ans.add(M - T + r)
        if 2*(r-1)*M <= (T + r - 1)**2:
            ans.add(M - T + 1 - r)
    return ans


def insertion(x):
    a, s = str(x), str(x*x)
    return any(s.startswith(a[:-t]) and s.endswith(a[-t:])
               for t in range(1, len(a)))


def lift(width):
    """Extend every possible last digit, independent of the CRT formula."""
    T, roots = 1, [0]
    for _ in range(width):
        roots = [r + T*j for r in roots for j in range(10)
                 if (r + T*j)*(r + T*j - 1) % (10*T) == 0]
        assert len(roots) == 4
        T *= 10
        yield T, roots


def direct(k, lifted):
    """Test the strings in the three possible prefix intervals."""
    M = 10**k
    ans = set()
    for T, roots in lifted[:k-1]:
        for start in (M//10, M - T, M - 2*T):
            for r in roots:
                x = start + r
                a, s = str(x), str(x*x)
                cut = k - (len(str(T)) - 1)
                if s.startswith(a[:cut]) and s.endswith(a[cut:]):
                    ans.add(x)
    return ans


def check_file(path, values, write):
    content = ''.join(f'{i} {x}\n' for i, x in enumerate(values, 1))
    if write:
        path.write_text(content)
    assert path.read_text() == content


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--table', type=Path, help='the original OEIS b045953.txt')
    parser.add_argument('--write', action='store_true', help='regenerate both tables')
    args = parser.parse_args()
    roots = list(residues(999))
    assert roots[:13] == [5, 25, 376, 625, 9376, 109376, 2890625, 12890625,
                          212890625, 1787109376, 18212890625, 81787109376,
                          81787109376]
    lifted = list(lift(119))
    assert [sorted(rs)[2] for _, rs in lifted] == roots[:119]
    values, lengths = [], []
    for k in range(1, 1001):
        group = terms(k, roots)
        lengths.append(len(group))
        if k <= 6 and k > 1:
            assert group == {m for m in range(10**(k-1), 10**k) if insertion(m)}
        if 2 <= k <= 120:
            assert group == direct(k, lifted)
        if k == 14:
            assert 89918212890625 in group and len(group) == 27
        if k <= 13:
            assert len(group) == 2*k
        else:
            repeats = k-1-len(set(roots[:k-1]))
            assert len(group) <= 2*k-repeats
        if len(values) < 10000:
            values.extend(sorted(group))
    assert len(values) >= 10000
    values = values[:10000]
    base = Path(__file__).resolve().parent
    check_file(base / 'b045953.txt', values, args.write)
    check_file(base / 'counts.txt', lengths, args.write)
    if args.table:
        rows = [tuple(map(int, line.split())) for line in args.table.read_text().splitlines()
                if line.strip() and not line.startswith('#')]
        assert rows == list(enumerate(values[:len(rows)], 1))
        print(f'Matched {len(rows)} OEIS terms.')
    print('Exhaustive through 6 digits. Independent decimal lifts through 120 digits.')
    print('First 20 lengths:', lengths[:20])
    print('First 10000 terms and 1000 counts verified.')


if __name__ == '__main__':
    main()
