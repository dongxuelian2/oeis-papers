#!/usr/bin/env python3
"""Exact checks for greedy decimal extensions and their one-step map."""

import argparse
from itertools import count
from math import isqrt
from pathlib import Path


def root_floor(x, power):
    if power == 2:
        return isqrt(x)
    lo, hi = 0, 1 << ((x.bit_length() + power - 1) // power)
    while hi - lo > 1:
        m = (hi + lo) // 2
        if m**power <= x:
            lo = m
        else:
            hi = m
    return lo


def step(prefix, power=2, padded=False, base=10):
    """Minimize the appended width, then the positive block within that width."""
    D = 1
    for width in count(1):
        D *= base
        low = prefix * D + (1 if padded else D // base)
        root = root_floor(low - 1, power) + 1
        suffix = root**power - prefix * D
        if suffix < D:
            return suffix, width, root


def digits(n):
    return len(str(n))


def smallest(x):
    """The single even width and the shorter odd widths in Theorem 3.1."""
    t = digits(2 * x)
    for i in range(t):
        D = 10 ** (2 * i + 1)
        w = isqrt(D * x * x + D // 10 - 1) + 1
        if w * w < D * (x * x + 1):
            return w * w - D * x * x
    return 2 * x * 10**t + 1


def chain(start, length, power=2, padded=False):
    p = start
    yield start, p
    for _ in range(1, length):
        m, width, root = step(p, power, padded)
        if power == 2 and not padded:
            assert width == digits(m)
            assert smallest(isqrt(p)) == m
        p = root**power
        yield m, p


def pell_step(a, b, x, y):
    return a * x + 10 * b * y, b * x + a * y


def pell_unit(e):
    a, b = 19, 6
    while b % (10**e):
        a, b = pell_step(a, b, 19, 6)
    return a, b


def pell_experiment(limit):
    first = {}
    for x in range(1, limit + 1):
        m = smallest(x)
        assert m == step(x * x)[0]
        width = digits(m)
        if width % 2 == 0:
            assert m == 2 * x * 10 ** digits(2 * x) + 1
            assert m not in first
        else:
            assert m % 100 != 0
        first.setdefault(m, x)
    count_orbits = 0
    for m, x in first.items():
        if digits(m) > 5 or digits(m) % 2 == 0:
            continue
        e = digits(m) // 2
        y = 10**e * x
        w = isqrt(10 * y * y + m)
        a, b = pell_unit(e)
        assert a * a - 10 * b * b == 1
        for _ in range(3):
            w, y = pell_step(a, b, w, y)
            assert w * w - 10 * y * y == m and y % 10**e == 0
            if (2 * y // 10**e)**2 >= 10 ** digits(m):
                assert smallest(y // 10**e) == m
        count_orbits += 1
    return count_orbits


def check_516():
    base = pell_unit(1)
    assert base == (39480499, 12484830)
    columns = []
    for v in range(isqrt(36 * 516 - 1) + 1):
        u = isqrt(516 + 10*v*v)
        if u*u != 516 + 10*v*v:
            continue
        w, y = u, v
        for j in range(5):
            if y % 10 == 0:
                columns.append((u, v, j, y // 10))
                assert smallest(y // 10) == 516
            w, y = pell_step(19, 6, w, y)
        assert (w, y) == pell_step(*base, u, v)
    assert columns == [(26, 4, 4, 1270690), (34, 8, 2, 1352),
                       (166, 52, 2, 7534), (254, 80, 0, 8)]
    assert pell_step(*base, 254, 80)[1] == 6329586740


def local_table(seq, first, values, write):
    path = Path(__file__).with_name(f'b{seq}.txt')
    contents = ''.join(f'{i} {n}\n' for i, n in enumerate(values, first))
    if write:
        path.write_text(contents)
    assert path.read_text() == contents


def read_table(path):
    for line in Path(path).read_text().splitlines():
        line = line.split('#')[0].strip()
        if line:
            yield tuple(map(int, line.split()))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--tables', type=Path, help='directory containing OEIS b-files')
    parser.add_argument('--write', action='store_true', help='regenerate the local b-files')
    args = parser.parse_args()
    c1 = list(chain(1, 12))
    c4 = list(chain(4, 11))
    assert [m for m, p in c1[:8]] == [
        1, 6, 9, 744, 41796, 60172924176, 8240010144800000000001,
        82400101448000000000020000000000000000000001]
    assert [m for m, p in c4[:7]] == [
        4, 9, 284, 61209, 14204828164, 4440027571600000000001,
        7667716927194638935286982918857620344809476]
    assert [smallest(x) for x in (3, 8, 1352, 632958674)] == [61, 516, 516, 516]
    padded = list(chain(1, 11, padded=True))
    assert padded[:9] == c1[:9]
    assert [digits(p) for _, p in padded[8:]] == [176, 351, 702]
    assert str(padded[9][1])[176:].startswith("01681387")
    assert [digits(p) for _, p in c1[8:]] == [176, 352, 703, 1406]
    assert c4 == list(chain(4, 11, padded=True))
    local_table("061110", 1, [s for s, _ in c1], args.write)
    local_table("051671", 0, [s for s, _ in c4], args.write)
    local_table("048559", 0, [p for _, p in c4[:10]], args.write)
    print("A061110, A051671 and A048559 matched. Seed 1 first diverges at step 10.")
    check_516()
    for power in range(2, 7):
        for base in range(2, 14):
            for x in range(1, 40):
                D = 1
                while D <= power * x ** (power - 1):
                    D *= base
                remainder = (D*x+1)**power - (D*x)**power
                if x >= power:
                    assert D**power // base <= remainder < D**power
    print('Odd-length Pell orbits checked:', pell_experiment(10000))
    if args.tables:
        for seq, start, power, size in [('048557', 1, 2, 11), ('048563', 0, 3, 7)]:
            entries = list(read_table(args.tables / f'b{seq}.txt'))
            assert [i for i, _ in entries] == list(range(start, start+size))
            assert [p for _, p in entries] == [
                p for _, p in chain(1, size, power, padded=True)]
            print(f'A{seq}: {size} prefix values matched')
        table = list(read_table(args.tables / 'b359800.txt'))
        assert [i for i, _ in table] == list(range(1, 10001))
        assert all(m == smallest(x) for x, m in table)
        print('A359800: 10000 values matched')


if __name__ == '__main__':
    main()
