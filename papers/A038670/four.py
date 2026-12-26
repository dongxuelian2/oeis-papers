#!/usr/bin/env python3
"""Rule out four square cuts in a primitive integer of 49 to 100 digits."""

from collections import Counter
from functools import lru_cache
from itertools import product
from math import isqrt
from multiprocessing import get_context
import argparse

from boxes import branches, coefficient_box, frame, hi, lo, mul, signs

MIN, MAX = 49, 100
Q = 10**120


def points(rows, images, lower, upper, stats):
    """Clip the last coordinate interval to all the original inequalities."""
    stats["boxes"] += 1
    dim = len(rows)
    rows, images, directions = coefficient_box(rows, images, lower, upper)
    if not directions:
        return
    stats["nonempty coefficient boxes"] += 1
    l, r, j = directions[-1]
    ranges = [range(x, y + 1) for x, y, _ in directions[:-1]]
    for vals in product(*ranges):
        L, R = l, r
        for m, h in enumerate(images[j]):
            offset = sum(v * images[i][m] for v, (_, _, i) in zip(vals, directions))
            a, b = lower[m] - offset, upper[m] - offset
            if h < 0:
                h, a, b = -h, -b, -a
            if h:
                L = max(L, -(-a // h))
                R = min(R, b // h)
            elif a > 0 or b < 0:
                R = L - 1
            if L > R:
                break
        if L > R:
            continue
        base = [sum(v * rows[i][m] for v, (_, _, i) in zip(vals, directions)) for m in range(dim)]
        for t in range(L, R + 1):
            stats["points"] += 1
            yield tuple(w + t * u for w, u in zip(base, rows[j]))


def is_square(n):
    return isqrt(n) ** 2 == n


def cut(n, a):
    x, y = divmod(n, 10**a)
    return x > 0 and y >= 10 ** (a - 1) and is_square(x) and is_square(y)


def more(n, l, h):
    return any(cut(n, m) for m in range(l, h + 1))


def filter4(n, a, b, c, stats):
    if n % 10 and cut(n, a) and cut(n, b) and cut(n, c):
        stats["three cuts"] += 1
        assert not more(n, c + 1, len(str(n)) - 1), (n, a, b, c)


@lru_cache(None)
def unit5(e):
    if e == 1:
        return 2
    z = unit5((e + 1) // 2)
    M = 5**e
    r = z * (3 + z * z) * pow(2, -1, M) % M
    assert (r * r + 1) % M == 0
    return r


@lru_cache(None)
def log5floor(n):
    q = 0
    while 5 ** (q + 1) <= n:
        q += 1
    return q


def prefix_candidates(a, g, h, t, stats):
    ims, lower, upper = frame(g, h, t, Q)
    rows = [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
    if g <= t:
        yield from points(rows, ims, lower, upper, stats)
        return

    # The large valuation case, with the first width a even.
    b = a + g
    v = log5floor(10 ** (b - t + 1)) + 1
    if v > b:
        return
    m = 2 ** (a // 2)
    e = v - a - log5floor(m - 1)
    assert e >= 1
    P = 5**e
    z = (unit5(e) * m) % P
    F = [r + [0] for r in ims] + [[0, 0, 0, 1]]
    for sign in (-1, 1):
        R = [[1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 1, sign * z], [0, 0, 0, P]]
        yield from points(R, mul(R, F), lower + [isqrt(m * m // 10) + 1], upper + [m - 1], stats)


def early_case(job):
    g, h = job
    stats = Counter()
    for t in range(2, min(h if h % 2 == 0 else g + h, MAX - g - h - 1) + 1):
        first = max(1, MIN - t - g - h)
        last = MAX - t - g - h
        for a in ([0] if g <= t else range(first + first % 2, last + 1, 2)):
            stats["groups"] += 1
            for A, B, C, *xs in prefix_candidates(a, g, h, t, stats):
                M = B * B - 10**h * A * A
                L = C * C - 10**g * B * B
                if not (10 ** (h - 1) <= M < 10**h and 10 ** (g - 1) <= L < 10**g):
                    continue
                stats["prefix triples"] += 1
                if not any(is_square(A * A // 10**m) for m in range(1, t)):
                    continue
                if xs:
                    (x,) = xs
                    assert a > 0
                    n = 10**a * C * C + 5**a * x * x
                    filter4(n, a, a + g, a + g + h, stats)
                else:
                    for u in range(first, last + 1):
                        b, c = u + g, u + g + h
                        D = 10**u
                        base = D * (C * C - 10 ** (g + h) * A * A)
                        start = isqrt(base + D // 10 - 1) + 1
                        upper = isqrt(base + D - 1)
                        if start > upper:
                            continue
                        for p in (2, 5):
                            div = 1
                            while 2 * div * (hi(b) + hi(c)) < D:
                                div *= p
                            for z in range(-(-start // div) * div, upper + 1, div):
                                filter4(C * C * D + z * z - base, u, b, c, stats)
                            if div == 1:
                                break
    return job, stats


def all_early():
    # The equal-parity exclusion through a million digits gives g odd.
    for g in range(1, MAX - 2, 2):
        for h in range(1, MAX - g - 2):
            yield (g, h)


def truncated_square(v, e):
    # x^2 = v (mod 10^e) is necessary for the corresponding prefix.
    for p in (2, 5):
        f = 0
        u = v
        while f < e and u % p == 0:
            f += 1
            u //= p
        if f < e:
            if f % 2:
                return False
            if p == 5 and u % 5 not in (1, 4):
                return False
            if p == 2 and u % min(8, 1 << (e - f)) != 1:
                return False
    return True


def root_classes(v, e, p):
    # Disjoint classes modulo a possibly smaller prime power.
    common = 1
    while e >= 2 and v % (p * p) == 0:
        v //= p * p
        common *= p
        e -= 2
    if not e:
        return common, [0]
    if v % p == 0:
        return (common * p, [0]) if e == 1 else (1, [])
    roots = [0]
    mod = 1
    for _ in range(e):
        roots = [
            y for x in roots for y in range(x, x + p * mod, mod) if (y * y - v) % (p * mod) == 0
        ]
        mod *= p
    return common * mod, [common * x for x in roots]


def suffix_finish(widths, roots, tmin, tmax, stats):
    a, b, c, k = widths
    z = roots[-1] ** 2
    # The root of the prefix at a is below 10^(k-a), since b-a>t.
    # Any other admissible width may give fewer modular roots.
    options = []
    for m, x in zip(widths, roots):
        e = k - m
        if e < c + tmax - k:
            continue
        v = (z - x * x) // 10**m
        U, r = root_classes(v, e, 2)
        V, s = root_classes(v, e, 5)
        limit = hi(c + tmax - m)
        cost = (limit // (U * V) + 1) * len(r) * len(s)
        options.append((cost, m, x, U, r, V, s, limit))
    cost, m, x, U, r, V, s, limit = min(options)
    stats["root bounds"] += cost
    for i, j in product(r, s):
        start = i + U * ((j - i) * pow(U, -1, V) % V)
        for u in range(start, limit + 1, U * V):
            n = 10**m * u * u + x * x
            if not 10 ** (c + tmin - 1) <= n < 10 ** (c + tmax):
                continue
            stats["root checks"] += 1
            assert not all(cut(n, w) for w in widths), n


def late_case(job):
    b, c = job
    h = c - b
    amin = 1 + b % 2
    # The remaining width k is larger than c. The shortest width
    # a satisfies g=b-a>t, where t is the prefix length at c.
    upper = min(MAX - c, b - amin - 1, h if h % 2 == 0 else MAX)
    stats = Counter()
    for k in range(c + 1, c + upper):
        tmin = max(MIN - c, k - c + 1)
        tmax = min(upper, 2 * k - c - (c if (k - c) % 2 == 0 else b))
        if tmin > tmax:
            continue
        lower = list(map(lo, (b, c, k)))
        high = list(map(hi, (b, c, k)))
        for A, R, B, S, G in branches(b, c, k):
            p = 5 if G % 5 == 0 else 2
            if min(p**b, G * G) > 10 ** (b + c - k):
                continue
            if (p == 2 or amin == 1) and G > 2 * hi(b - tmin - 1):
                continue
            for v in signs(B, S, G):
                for u in signs(A, R, v):
                    rows = [[A * R, 0, 0], [0, B * S, 0], [u, v, G]]
                    for x, y, z in points(rows, rows, lower, high, stats):
                        if x % 10 == 0:
                            continue
                        L = (y * y - x * x) // 10**b
                        M = (z * z - y * y) // 10**c
                        if L < 10 ** (h - 1) or M < 10 ** (k - c - 1):
                            continue
                        stats["suffix triples"] += 1
                        if not (truncated_square(L, h) and truncated_square(M, k - c)):
                            continue
                        stats["residue survivors"] += 1
                        for a in range(amin, b - tmin, 2):
                            F = x * x % 10**a
                            if F < 10 ** (a - 1) or not is_square(F):
                                continue
                            if not truncated_square(x * x // 10**a, b - a):
                                continue
                            stats["suffix quadruples"] += 1
                            suffix_finish(
                                (a, b, c, k), (isqrt(F), x, y, z), tmin, min(tmax, b - a - 1), stats
                            )
    return job, stats


def all_late():
    for b in range(2, MAX - 2):
        for c in range(b + 1, MAX - 1):
            yield b, c


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("-j", type=int, default=1)
    args = parser.parse_args()
    if not __debug__:
        parser.error("Enable Python assertions for verification.")
    with get_context("spawn").Pool(args.j) as pool:
        for search, jobs in ((early_case, all_early()), (late_case, all_late())):
            stats = Counter()
            todo = set(jobs)
            for job, s in pool.imap_unordered(search, sorted(todo)):
                todo.remove(job)
                stats.update(s)
            assert not todo
            print(search.__name__, stats, flush=True)


if __name__ == "__main__":
    main()
