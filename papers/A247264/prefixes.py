"""A247264 in compact form using certified integer enclosures."""

from dataclasses import dataclass
from math import isqrt


class PrecisionError(ArithmeticError):
    """Increase the common fixed-point scale before comparing the intervals."""


@dataclass(frozen=True)
class Interval:
    lo: int
    hi: int

    def __add__(self, other):
        return Interval(self.lo + other.lo, self.hi + other.hi)

    def __sub__(self, other):
        return Interval(self.lo - other.hi, self.hi - other.lo)

    def times(self, n):
        assert n >= 0
        return Interval(self.lo * n, self.hi * n)

    def __lt__(self, other):
        if self.hi < other.lo:
            return True
        if self.lo > other.hi:
            return False
        raise PrecisionError("overlapping intervals")

    def ratio_floor(self, other):
        if self.lo < 0 or other.lo <= 0:
            raise PrecisionError("unresolved sign")
        q = self.lo // other.hi
        if q != self.hi // other.lo:
            raise PrecisionError("unresolved floor")
        return q


def scaled_log(b, scale):
    """Enclose scale*log((b+1)/(b-1)), for b >= 3."""
    value = 0
    den = 1
    u = 2 * scale // b
    while u >= den:
        value += u // den
        den += 2
        u //= b*b
    return Interval(value, value + den//2 + 2)


def scaled_cut(n, scale):
    """Enclose 2*scale*asinh(10^(-n/2)) by a rounded series, n >= 1."""
    assert n >= 1
    factor = 10**n
    term = isqrt(4 * scale**2 // factor)
    value, j = 0, 0
    while term:
        value += (-1)**j * term
        term = term * (2*j+1)**2 // (factor * (2*j+2) * (2*j+3))
        j += 1
    error = 2*(j+1)
    return Interval(value - error, value + error)


def solve(max_n, precision):
    """Use a common scale 10^precision. Each row gives n, s, j."""
    scale = 10**precision
    ln2 = scaled_log(3, scale)
    ln54 = scaled_log(9, scale)
    log10 = ln2.times(3) + ln54
    log25 = ln2.times(4) + ln54.times(2)
    P, Q, p, q = 1, 0, 0, 1
    prev, err = log25, log10
    rows = [(0, 1, 1)]
    upper = scaled_cut(1, scale)
    for n in range(1, max_n+1):
        lower = scaled_cut(n+1, scale)
        assert lower.times(2) < upper
        while upper < err:
            a = prev.ratio_floor(err)
            P, Q, p, q = p, q, P+a*p, Q+a*q
            prev, err = err, prev-err.times(a)
        assert err < upper < prev and abs(P*q-p*Q) == 1
        # Equality at a cutoff would make the odd multiple of 5 a power of 10.
        m = lower.ratio_floor(err) + 1
        h = (prev-upper).ratio_floor(err) + 1
        if h < m:
            s, j = h*q + Q, h*p + P
        else:
            s, j = m*q, m*p
        assert 1 <= j <= s and s+2-n >= 2
        delta = log10.times(s) - log25.times(j)
        if delta.hi < 0:
            delta = Interval(-delta.hi, -delta.lo)
        assert lower < delta < upper
        rows.append((n, s, j))
        upper = lower
    return rows


def indices(max_n):
    precision = max_n + 48
    while True:
        try:
            return solve(max_n, precision)
        except PrecisionError:
            precision *= 2


def root(s, j):
    """Expand a compact answer when its digit length permits."""
    return abs(5**(j+1) - (2**s)*5**(s+1-j))


def direct(max_s):
    """Test the neighbors of the real zero of the factor difference by integers."""
    A, j, power = 1, 0, 1
    left, right = 5, 5
    for s in range(1, max_s+1):
        A *= 10
        right *= 10
        if 25*power <= A:
            power *= 25
            j += 1
            left *= 5
            right //= 5
        assert power <= A < 25*power
        product = 25*A
        candidates = []
        for i, u, w in ((j, left, right), (j+1, 5*left, right//5)):
            v = abs(u-w)
            square = v*v
            if square >= 100*A:
                continue
            assert u*w == product and v % 10 == 5
            assert (u+w)**2 == 100*A + square
            n, limit = 0, 10*A
            while square < limit:
                n += 1
                limit //= 10
            candidates.append((v, i, n))
        for v, i, n in sorted(candidates):
            yield n, s, i, v
