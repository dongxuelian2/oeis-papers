from itertools import accumulate
from math import isqrt


def partitions(n, cap=None):
    if n == 0:
        yield ()
        return
    for a in range(min(n, cap if cap is not None else n), 0, -1):
        for tail in partitions(n-a, a):
            yield (a,) + tail


def ranks(p):
    return tuple(a - sum(b >= i for b in p)
                 for i, a in enumerate(p, 1) if a >= i)


def graphical(p):
    return sum(p) % 2 == 0 and all(
        sum(p[:k]) <= k*(k-1) + sum(min(k, a) for a in p[k:])
        for k in range(1, len(p)+1))


def vectors(d, m):
    if d == 0:
        if m == 0:
            yield ()
        return
    for x in range(-(m//d), m//d+1):
        for prefix in vectors(d-1, m-d*abs(x)):
            yield prefix + (x,)


def counts(n):
    b = g = 0
    for d in range(isqrt(n)+1):
        for x in vectors(d, n-d*d):
            r = tuple(reversed(tuple(accumulate(reversed(x)))))
            b += 1
            g += n % 2 == 0 and all(s <= -k for k, s in enumerate(accumulate(r), 1))
    return b, g


def main():
    minima = {}
    for n in range(31):
        pset = list(partitions(n))
        for p in pset:
            r = ranks(p)
            minima.setdefault(r, n)
        basis = [p for p in pset if minima[ranks(p)] == n]
        expected = len(basis), sum(graphical(p) for p in basis)
        actual = counts(n)
        assert actual == expected, (n, actual, expected)
        if n % 2 == 0:
            print(n, *actual)
    print('Verified against independent partition enumeration through size 30.')


if __name__ == '__main__':
    main()
