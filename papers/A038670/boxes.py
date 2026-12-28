#!/usr/bin/env python3
"""Exact lattice bounds shared by the searches for three and four square cuts."""

from functools import lru_cache
from itertools import product
from math import isqrt

from fpylll import IntegerMatrix, LLL


@lru_cache(None)
def lo(m):
    return isqrt(10 ** (m - 1) - 1) + 1


@lru_cache(None)
def hi(m):
    return isqrt(10**m - 1)


def det(a, b, c):
    return sum(a[j] * (b[j - 2] * c[j - 1] - b[j - 1] * c[j - 2]) for j in range(3))


def mul(A, B):
    return [[sum(x * y for x, y in zip(row, col)) for col in zip(*B)] for row in A]


def determinant(rows):
    if len(rows) == 3:
        return det(*rows)
    return sum(
        (-1) ** i * v * det(*(r[:i] + r[i + 1 :] for r in rows[1:])) for i, v in enumerate(rows[0])
    )


def coefficient_box(rows, images, lower, upper):
    """Return transformed rows and inclusive coefficient limits.

    The rows are a lattice basis, and images are the rows in the frame
    of the box. Only the determinant-one change of basis is used from LLL.
    Both the cofactors and the resulting interval endpoints are exact.
    """
    dim = len(rows)
    length = [h - l + 1 for l, h in zip(lower, upper)]
    scale = [(max(length) << 4) // s for s in length]
    lattice = IntegerMatrix.from_matrix([[a * b for a, b in zip(row, scale)] for row in images])
    change = IntegerMatrix.identity(dim)
    LLL.reduction(lattice, change)
    U = [list(r) for r in change]
    assert abs(determinant(U)) == 1
    images = mul(U, images)
    D = determinant(images)
    assert D
    if D < 0:
        images[0] = [-x for x in images[0]]
        U[0] = [-x for x in U[0]]
        D = -D
    directions = []
    for i in range(dim):
        if dim == 3:
            b, c = images[i - 2], images[i - 1]
            co = [b[j - 2] * c[j - 1] - b[j - 1] * c[j - 2] for j in range(3)]
        else:
            rest = images[:i] + images[i + 1 :]
            co = [(-1) ** (i + j) * det(*(r[:j] + r[j + 1 :] for r in rest)) for j in range(dim)]
        L = sum(x * (l if x > 0 else h) for x, l, h in zip(co, lower, upper))
        R = sum(x * (h if x > 0 else l) for x, l, h in zip(co, lower, upper))
        l, r = -(-L // abs(D)), R // abs(D)
        if r < l:
            return [], [], []
        directions.append((l, r, i))
    directions.sort(key=lambda t: t[1] - t[0])
    rows = mul(U, rows)
    return rows, images, directions


@lru_cache(None)
def frame(g, h, t, Q):
    F = [[1, 0, 0]]
    lower, upper = [lo(t)], [hi(t)]
    for i, (gap, width) in enumerate(((h, t), (g, t + h))):
        r = isqrt(Q * Q * 10**gap)
        F.append(([0] * i + [-r, Q, 0])[:3])
        lower.append(Q * 10 ** (gap - 1) // (2 * hi(width + gap)))
        upper.append((r + 1) // (2 * lo(width)) + hi(width))
    return [list(v) for v in zip(*F)], lower, upper


def modulus(p, m, f):
    if m <= 2 * f:
        return p ** ((m + 1) // 2)
    return p ** max(f + 1, m - f - (p == 2))


@lru_cache(4096)
def signs(P, R, G):
    # Return the distinct signed images of G modulo P and R.
    M = P * R
    e = P * pow(P, -1, R) if R > 1 else 0
    return sorted({(i * G + e * (j - i) * G) % M for i, j in product((-1, 1), repeat=2)})


@lru_cache(65536)
def branches(a, b, c):
    """Factor the two consecutive differences of suffix squares."""
    ans = []
    for p, q in ((2, 5), (5, 2)):
        if any(modulus(q, m, 0) > hi(m) + hi(n) for m, n in ((a, b), (b, c))):
            continue
        # f is half the valuation of N when this is below c, and ceil(c/2)
        # when the valuation is at least c. An odd valuation below c
        # would contradict the last cut modulo 10^c.
        for f in range(0 if p == 2 else 1, (c + 1) // 2 + 1):
            G = p**f
            if G > hi(c):
                continue
            if any(p ** min(f, (m + 1) // 2) > hi(m) for m in (a, b)):
                continue
            if any(p**f > hi(m) for m in (a, b) if m % 2):
                continue
            A, B = modulus(p, a, f), modulus(p, b, f)
            R, S = modulus(q, a, 0), modulus(q, b, 0)
            if max(A, R * p ** min(f, (a + 1) // 2)) > hi(a) + hi(b):
                continue
            if max(B, S * p ** min(f, (b + 1) // 2)) > hi(b) + hi(c):
                continue
            if A * R > hi(b) + hi(c):
                continue
            assert B % A == 0 and S % R == 0
            ans.append((A, R, B, S, G))
    return ans
