#!/usr/bin/env python3
"""Check the exceptional five-cut congruence for 10 <= a+d <= 400000.

For each rectangle a single rational approximation can exclude all lattice
points. Every such exclusion is checked by an exact determinant inequality.
The remaining individual cells are small enough for direct enumeration.
"""

from collections import Counter
from functools import lru_cache
from math import isqrt

from cypari2 import Pari
import gmpy2 as g
from gmpy2 import mpz

CAP = 400_000
stats = Counter()
pari = Pari()
pari.allocatemem(100_000_000, 500_000_000, silent=True)


@lru_cache(maxsize=64)
def root(d):
    """Return M=5^d and the unique root of -1 that is 2 modulo 5."""
    if d == 1:
        return mpz(5), mpz(2)
    _, z = root((d+1)//2)
    M = mpz(5)**d
    t = z*(z*z+3) % M
    r = (t+(t%2)*M)//2
    assert r % 5 == 2 and (r*r+1) % M == 0
    return M, r


def excluded(A, D, Y, H):
    """Certify absence of 0 < x <= Y, 0 < h <= H with h = +/- R*x mod M."""
    M, z = root(D)
    if Y*H >= M//4:
        return False
    R = z*g.powmod(2, -A, M) % M
    assert 0 <= R < M and ((R << A)-z) % M == 0
    Q = g.isqrt(M*Y//H)
    approx = (pari(int(R))/int(M)).bestappr(int(Q))
    p, q = int(approx.numerator()), int(approx.denominator())
    r = abs(q*R-p*M)
    return (q > 0 and g.gcd(p, q) == 1 and (q > Y or r > H)
            and r*Y+q*H < M)


def valuation5(x):
    e = 0
    while x % 5 == 0:
        x //= 5
        e += 1
    return e


def possible(m, R, Nmax):
    """Try all remaining widths and all values of half the truncated valuation."""
    width = len(str(Nmax))-1
    for f in range(valuation5(R)//2+1, m//2+1):
        first = 2**(m-1)*5**f
        second = 5**(m-f)
        combined = 2**(m-1)*second
        for k in range(m+2, width+1):
            z = isqrt(min(10**k-1, Nmax-10**k))
            if z*z < 10**(k-1):
                continue
            for j in range(m+1, k):
                y = isqrt(10**j-1)
                if y+isqrt(10**m-1) < max(first, second):
                    continue
                if y+z < max(combined, 2**(j-1)*5**f):
                    continue
                if 2*f < m and y+z < 5**(j-f):
                    continue
                yield j, k, f


def check_pair(a, d, x, h):
    stats['pairs'] += 1
    J = a+d
    m = 2*J
    R = (10**a*h)**2+(5**a*x)**2
    slope = 2*10**(J+a)*h
    B = (10**m-1-R)//slope
    Nmax = 10**m*(B*B+1)-1
    if B < 1 or Nmax <= 10**36:
        return
    survivors = list(possible(m, R, Nmax))
    if survivors:
        stats['width choices'] += len(survivors)
        stats['prefix roots'] += B
        print('Final test', (a, d, x, h), 'widths and exponents', survivors, 'B <=', B)
        for b in range(1, B+1):
            square = slope*b+R
            assert square < 10**(m-1) or isqrt(square)**2 != square


def single(a, d):
    # The strict inequalities are 2^100 h^200 < 10^(105+126d-74a)
    # and 2 h^2 < 10^(2a+4d-36).
    e = 105+126*d-74*a
    if e <= 0 or 2*a+4*d <= 36:
        return
    H = g.iroot((mpz(10)**e-1) >> 100, 200)[0]
    H = min(H, g.isqrt((mpz(10)**(2*a+4*d-36)-1)//2))
    if not H:
        return
    Y = (mpz(1) << a)-1
    if excluded(a, d, Y, H):
        stats['determinants'] += 1
        return
    stats['direct cells'] += 1
    M, z = root(d)
    assert 2*H < M
    R = int(z*g.powmod(2, -a, M) % M)
    M = int(M)
    for x in range(isqrt(4**a//10)+1, 2**a):
        if x % 2:
            h = R*x % M
            h = min(h, M-h)
            if 0 < h <= H:
                check_pair(a, d, x, h)


def rectangle(A, B, D, E):
    """Inclusive ranges A..B and D..E. Larger rectangles are split exactly."""
    if A+D > CAP or B+E < 10:
        return
    if A == B and D == E:
        single(A, D)
        return
    exponent = (63*E-37*A+99)//100
    if exponent < 0:
        return
    # This size heuristic chooses when to try a determinant. On failure split.
    if 69_898*D > 30_104*B + 100_000*(exponent+1):
        Y = (mpz(1) << B)-1
        H = 3*mpz(10)**exponent
        if excluded(A, D, Y, H):
            stats['determinants'] += 1
            return
    if (B-A)*4 > (E-D)*5:
        mid = (A+B)//2
        rectangle(A, mid, D, E)
        rectangle(mid+1, B, D, E)
    else:
        mid = (D+E)//2
        rectangle(A, B, D, mid)
        rectangle(A, B, mid+1, E)


if __name__ == '__main__':
    if not __debug__:
        raise RuntimeError('Enable Python assertions for verification.')
    rectangle(1, CAP, 1, CAP)
    print('Checked 10 <= a+d <=', CAP, dict(stats))
