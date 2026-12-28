#!/usr/bin/env python3
"""Make exact three-dimensional boxes for a search for three square cuts."""

import argparse
from collections import Counter, defaultdict
from math import isqrt
from pathlib import Path

from boxes import branches, coefficient_box, det, frame, hi, lo, signs

CAP = 48
Q = 10**60
stats = Counter()


def reduce_box(rows, images, lower, upper):
    rows, _, directions = coefficient_box(rows, images, lower, upper)
    result = [(l, r, *rows[j]) for l, r, j in directions]
    if not result:
        return []
    assert all(-(1 << 61) < z < (1 << 61) for r in result for z in r[:2])
    # Include the extra increment after each inner loop.
    assert all(
        sum((max(abs(r[0]), abs(r[1])) + 1) * abs(r[j]) for r in result) < 1 << 124
        for j in range(2, 5)
    )
    assert size(result) < 1 << 63
    return result


def prefix_box(g, h, t):
    # Variables are the roots of the prefixes, shortest first.
    rows = [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
    return reduce_box(rows, *frame(g, h, t, Q))


def suffix_boxes(a, b, c):
    lower, upper = list(map(lo, (a, b, c))), list(map(hi, (a, b, c)))
    for A, R, B, S, G in branches(a, b, c):
        for y in signs(B, S, G):
            for x in signs(A, R, y):
                # Y_3 is a multiple of G. Fix its two signs to get Y_2,
                # then the two signs of Y_2 to get Y_1. M_1 divides M_2.
                rows = [[A * R, 0, 0], [0, B * S, 0], [x, y, G]]
                box = reduce_box(rows, rows, lower, upper)
                if box:
                    yield box


def cells(start, end, outer):
    for n in range(start, end + 1):
        for a in range(1, n - 2):
            for b in range(a + 1, n - 1):
                for c in range(b + 1, n):
                    t = n - c
                    if a + t <= outer:
                        stats["outer"] += 1
                        continue
                    # For equal parity i<j, 10^(2*j)>2*N*10^i.
                    if any((j - i) % 2 == 0 and 2 * j < n + i for i, j in ((a, b), (a, c), (b, c))):
                        stats["spacing"] += 1
                        continue
                    if 10**a > 2 * 5 ** ((a + 1) // 2) * (hi(b) + hi(c)):
                        stats["three signs"] += 1
                        continue
                    yield a, b, c, t


def schedule(start, end, outer, bias):
    P, S = defaultdict(list), defaultdict(list)
    for a, b, c, t in cells(start, end, outer):
        g, h = b - a, c - b
        options = branches(a, b, c)
        if not options:
            stats["valuation"] += 1
            continue
        # Compare expected box sizes. Either choice covers the whole cell.
        cp = 10 ** ((g - t) / 2)
        cs = sum(16 * 10 ** ((a + b + c) / 2) / (A * R * B * Z * G) for A, R, B, Z, G in options)
        if cp <= cs * bias:
            P[g, h, t].append(a)
            stats["prefix"] += 1
        else:
            S[a, b, c].append(t)
            stats["suffix"] += 1
    return P, S


def size(box):
    if not box:
        return 0
    r, s, t = box
    return (r[1] - r[0] + 1) * (s[1] - s[0] + 1) * (t[1] - t[0] + 1)


def line(tag, key, values, box):
    assert len(set(values)) == len(values)
    return " ".join(
        map(str, (tag, *key, sum(1 << i for i in values), *(y for r in box for y in r)))
    )


def generate(start, end, outer, bias, directory):
    stats.clear()
    assert 4 <= start <= end <= CAP and 0 <= outer <= CAP
    P, S = schedule(start, end, outer, bias)
    stats["P groups"], stats["S groups"] = len(P), len(S)
    print("Schedule", stats, flush=True)
    assert sum(
        stats[k] for k in ("outer", "spacing", "three signs", "valuation", "prefix", "suffix")
    ) == sum((n - 1) * (n - 2) * (n - 3) // 6 for n in range(start, end + 1))
    for tag, J in (("P", P), ("S", S)):
        with (directory / (tag + ".txt")).open("w") as out:
            for key, values in sorted(J.items()):
                boxes = [prefix_box(*key)] if tag == "P" else suffix_boxes(*key)
                total = 0
                for box in boxes:
                    if box:
                        total += size(box)
                        stats[tag + " boxes"] += 1
                        print(line(tag, key, values, box), file=out)
                if total:
                    stats[tag + " points"] += total
        assert stats[tag + " points"] < 1 << 63
        print(stats, flush=True)
    return stats


def contains(box, point):
    if not box:
        return False
    rows = [r[2:] for r in box]
    D = det(*rows)
    for i, (l, h, *_) in enumerate(box):
        n = det(point, rows[i - 2], rows[i - 1])
        if n % D or not l <= n // D <= h:
            return False
    return True


def is_allowed(a, b, c, x, y, z):
    # At odd widths both summands have opposite valuation parities.
    for p in (2, 5):
        v = 1
        for _ in range(c):
            if z * z % (v * p):
                break
            v *= p
        if (a % 2 and x * x % v) or (b % 2 and y * y % v):
            return False
    return True


def check_boxes():
    prefix_count = suffix_count = 0
    # Directly truncate the longest square and recover both shorter squares.
    for c in range(3, 9):
        for b in range(2, c):
            for a in range(1, b):
                p = prefix_box(c - b, b - a, a)
                s = list(suffix_boxes(a, b, c))
                for z in range(lo(c), hi(c) + 1):
                    j = z * z // 10 ** (c - b)
                    i = z * z // 10 ** (c - a)
                    if j % 10 ** (b - a) >= 10 ** (b - a - 1) and z * z % 10 ** (c - b) >= 10 ** (
                        c - b - 1
                    ):
                        y, x = isqrt(j), isqrt(i)
                        if x * x == i and y * y == j:
                            assert contains(p, (x, y, z)), (a, b, c, x, y, z)
                            prefix_count += 1
                    if z % 10 == 0:
                        continue
                    j = z * z % 10**b
                    i = z * z % 10**a
                    x, y = isqrt(i), isqrt(j)
                    if i < 10 ** (a - 1) or j < 10 ** (b - 1) or x * x != i or y * y != j:
                        continue
                    if is_allowed(a, b, c, x, y, z):
                        assert any(contains(box, (x, y, z)) for box in s), (a, b, c, x, y, z)
                        suffix_count += 1
    print(
        "Direct enumeration through eight digits:",
        prefix_count,
        "prefix triples and",
        suffix_count,
        "suffix triples covered.",
    )


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable Python assertions for verification.")
    check_boxes()
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    parser.add_argument("--start", type=int, default=37)
    parser.add_argument("--end", type=int, default=CAP)
    parser.add_argument("--outer", type=int, default=8)
    parser.add_argument("--bias", type=float, default=0.05)
    args = parser.parse_args()
    args.directory.mkdir(exist_ok=True, parents=True)
    generate(args.start, args.end, args.outer, args.bias, args.directory)
