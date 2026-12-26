"""First missing square prefixes and the correction parameter of A272678."""

from functools import cache
from itertools import count
from math import isqrt


def hit(m, D):
    """Does [mD,(m+1)D) contain a square?"""
    return isqrt((m+1)*D-1)**2 >= m*D


def first_square(m):
    D = 1
    for d in count():
        root = 0 if m == 0 else isqrt(m*D-1) + 1
        if root*root < (m+1)*D:
            return d, root
        D *= 10


def exact(n):
    if n < 3:
        return (0, 2, 5)[n], 0
    H = 10**(n-1)
    for k in range(1, H//4+1):
        m = H//4 + isqrt(k*H-1) + k
        if not hit(m, H//10):
            assert not hit(m, H) and hit(m, 10*H)
            return m, k
    raise ArithmeticError("all gaps were covered")


def parameters(limit):
    """Scan all k_n for n=3..limit, reusing exact square-root digit strings."""
    import gmpy2
    P = 18
    S = 10**P
    gamma = isqrt(S*S//10)
    power = gmpy2.mpz(10)**(2*(limit+P))

    @cache
    def stream(a, b=1):
        # Strip the integer part. The remaining positions are exact decimal digits.
        digits = gmpy2.isqrt(a*power//b).digits(10)
        return digits.zfill(limit+P)[-(limit+P):]

    base = stream(5, 2)
    for n in range(3, limit+1):
        h = n-1
        if h < 50:
            yield n, exact(n)[1]
            continue
        a, odd = divmod(h, 2)
        first = int(base[h-1:h-1+P])
        for k in count(1):
            if k > 100:
                yield n, exact(n)[1]
                break
            c = 10*k if odd else k
            if isqrt(c)**2 == c:
                gap = 0
            else:
                gap = S-1-int(stream(c)[a:a+P])
            second = (int(stream(k)[a:a+P]) if odd else
                      int(stream(10*k)[a-1:a-1+P]))
            z = (first + second + gap*gamma//S) % S
            if 32 <= z <= gamma-32:
                continue
            if gamma+32 <= z <= S-32:
                yield n, k
                break
            # The enclosure meets a boundary. Use the original integer test.
            yield n, exact(n)[1]
            break
