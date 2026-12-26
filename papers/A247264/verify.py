#!/usr/bin/env python3
"""Verify the first hits, the compact table and the five related OEIS tables."""

import argparse
import sys
from pathlib import Path

from prefixes import direct, indices, root, solve

HERE = Path(__file__).resolve().parent


def save_or_check(name, text, write):
    path = HERE / name
    if write:
        path.write_text(text)
    assert path.read_text() == text


def read_entries(path):
    values = []
    for line in path.read_text().splitlines():
        pair = line.split('#')[0].split()
        if pair:
            i, value = map(int, pair)
            assert i == len(values)+1
            values.append(value)
    return values


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--write', action='store_true', help='regenerate local tables')
    parser.add_argument('--tables', type=Path, help='directory of original OEIS b-files')
    args = parser.parse_args()
    if hasattr(sys, 'set_int_max_str_digits'):
        sys.set_int_max_str_digits(25000)
    rows = indices(1000)
    assert rows == solve(1000, 1048) == solve(1000, 1120)
    assert (6, 2171, 1553) in rows
    assert (7, 2986, 2136) in rows
    assert (8, 1493, 1068) in rows
    save_or_check('indices.txt', '# n s j\n' + ''.join(
        f'{n} {s} {j}\n' for n, s, j in rows), args.write)
    expanded = []
    for n, s, j in rows[:10]:
        v = root(s, j)
        w = 5**(j+1) + 2**s * 5**(s+1-j)
        assert len(str(v*v)) == s+2-n and v % 10 == 5
        assert str(w*w) == '1' + '0'*n + str(v*v)
        expanded.append(v)
    assert expanded[:6] == [
        15, 75, 11252109375, 375,
        9694963627295445503856592180983186990852118469774723052978515625,
        6841439843263141047421876154427540653587129781953990459442138671875]
    assert [len(str(v)) for v in expanded[6:]] == [1084, 1491, 744, 10040]
    assert expanded[6] == 5**619 * abs(5**935-2**2171)
    save_or_check('expanded.txt', ''.join(f'{i} {v}\n'
                  for i, v in enumerate(expanded)), args.write)
    # Integer enumeration in order of s, independent of the logarithmic bounds.
    first = {}
    samples = [[], [], [], []]
    for n, s, j, v in direct(20087):
        first.setdefault(n, (s, j, v))
        if n <= 3 and s <= 2100:
            samples[n].append(v)
    assert all(first[n] == (s, j, expanded[n]) for n, s, j in rows[:10])
    assert all(vs == sorted(set(vs)) for vs in samples)
    print('All compact solutions through 1000 certified at two precisions.')
    print('Integer search through s=20087 matched the first 10 minima.')
    squares = [v*v for v in samples[0] if v*v < 10**1000]
    assert len(squares) == 704
    save_or_check('b242268.txt', ''.join(f'{i} {x}\n'
                  for i, x in enumerate(squares, 1)), args.write)
    print('A242268: 704 squares below 10^1000.')
    if args.tables:
        old = read_entries(args.tables / 'b242268.txt')
        assert len(old) == 103 and sorted(old) == squares[:len(old)]
        swapped = [i for i in range(1, len(old)) if old[i-1] > old[i]]
        assert swapped == [52, 58, 64, 69, 74, 79]
        for i in swapped:
            old[i-1], old[i] = old[i], old[i-1]
        assert old == squares[:len(old)]
        print('A242268: all 103 entries agree after six adjacent exchanges.')
        for seq, n, power in [('247261', 1, 2), ('247262', 2, 2),
                              ('247263', 3, 1), ('247312', 2, 1)]:
            old = read_entries(args.tables / f'b{seq}.txt')
            assert old == [v**power for v in samples[n][:len(old)]]
            print(f'A{seq}: {len(old)} matches.')


if __name__ == '__main__':
    main()
