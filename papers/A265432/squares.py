"""Common decimal suffixes for two squares. All operations use integers."""

from bisect import bisect_left, bisect_right
from functools import cache
from itertools import count
from math import isqrt


def is_square(x):
    return isqrt(x)**2 == x


def scale(k):
    return 10**len(str(k))


def eligible():
    """Yield (k, root) in the order of A272671."""
    B = 10
    while True:
        for v in range(isqrt(B + B//10 - 1) + 1, isqrt(2*B - 1) + 1):
            yield v*v - B, v
        B *= 10


def prime_parts(delta):
    """Write delta = 2^a 5^b H and list the divisors of H."""
    a = b = 0
    while delta % 2 == 0:
        delta //= 2
        a += 1
    while delta % 5 == 0:
        delta //= 5
        b += 1
    divs = [1]
    p = 3
    while p*p <= delta:
        unit = 1
        earlier = divs[:]
        while delta % p == 0:
            unit *= p
            delta //= p
            divs.extend(h*unit for h in earlier)
        p += 2
    if delta > 1:
        divs += [h*delta for h in divs]
    return a, b, sorted(divs)


def common(a, c, max_width=None):
    """All primitive common suffixes in increasing order, for 0 <= a < c."""
    if not 0 <= a < c:
        raise ValueError("expected two distinct prefixes in increasing order")
    delta = c - a
    twos, fives, divisors = prime_parts(delta)
    p2, p5 = [1], [1]
    B = 1
    for d in count(1):
        if max_width is not None and d > max_width:
            return
        B *= 10
        if d + twos < 2:
            continue
        product = delta * B // 4
        # Both factors are at most half the sum of the largest possible roots.
        hi = (isqrt((a+1)*B - 1) + isqrt((c+1)*B - 1)) // 2
        lo = (product + hi - 1) // hi
        hits = set()
        # One factor is odd or one factor is prime to 5.
        for p, powers, exponent in ((5, p5, d+fives), (2, p2, d+twos-2)):
            if p == 2 and p5[-1] > hi:
                continue
            while len(powers) <= exponent:
                powers.append(powers[-1]*p)
            for h in divisors:
                if h > hi:
                    break
                start = bisect_left(powers, (lo+h-1)//h)
                stop = bisect_right(powers, hi//h)
                for j in range(start, stop):
                    u = h*powers[j]
                    v = abs(product//u - u)
                    k = v*v - a*B
                    if B//10 <= k < B and k % 10:
                        hits.add(k)
        yield from sorted(hits)


@cache
def forward(m):
    """A265432(m)."""
    if m == 1:
        return 6
    return next(common(min(m, 1), max(m, 1)))


def roots(k):
    """All square roots of k modulo the scale of k."""
    rs, B = [0], 1
    while B <= k:
        rs = [x+B*i for x in rs for i in range(10)
              if ((x+B*i)**2 - k) % (10*B) == 0]
        B *= 10
    return sorted(rs)


def first(k):
    """Smallest m >= 0 with A265432(m) = k, or -1."""
    B = scale(k)
    if k % 10 == 0 or not is_square(B+k):
        return -1
    rs = roots(k)
    for t in count():
        for r in rs:
            w = r + t*B
            m = (w*w - k)//B
            if forward(m) == k:
                return m
        # The primitive witness w = v + tB occurs within 33 blocks.
        if t >= 33:
            raise ArithmeticError("first-occurrence bound exceeded")


def minimum_at(m, k):
    """Test leastness by checking square intervals for each possible width."""
    B = 10
    while B <= 10*k:
        bottom = m*B + B//10
        top = m*B + min(k, B-1)
        for z in range(isqrt(bottom-1)+1, isqrt(top)+1):
            j = z*z - m*B
            if is_square(B+j):
                return j == k
        B *= 10
    return False
