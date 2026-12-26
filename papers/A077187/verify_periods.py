"""Integer elimination for coincident periods in A077187. Requires python-flint."""
from math import gcd, isqrt

from flint import fmpz_poly as Z, nmod_poly

if not __debug__:
    raise RuntimeError("Run the certificate with assertions enabled.")


class Rat:
    """A fraction of integer polynomials in r, reduced including content."""

    def __init__(self, n, d=1):
        n = Z([n]) if isinstance(n, int) else n
        d = Z([d]) if isinstance(d, int) else d
        assert d
        g = n.gcd(d)
        if d.leading_coefficient() < 0:
            g = -g
        self.n = n // g
        self.d = d // g

    def __mul__(self, other):
        if isinstance(other, int):
            return Rat(self.n * other, self.d)
        return Rat(self.n * other.n, self.d * other.d)

    __rmul__ = __mul__

    def __add__(self, other):
        if isinstance(other, int):
            return Rat(self.n + other * self.d, self.d)
        return Rat(self.n * other.d + self.d * other.n, self.d * other.d)

    __radd__ = __add__

    def __neg__(self):
        return Rat(-self.n, self.d)

    def __sub__(self, other):
        return self + (-other)

    def __rsub__(self, other):
        return -self + other

    def __truediv__(self, other):
        return Rat(self.n * other.d, self.d * other.n)

    def diff(self):
        return Rat(self.n.derivative() * self.d - self.n * self.d.derivative(),
                   self.d * self.d)


r = Z([0, 1])
h = 297*r**4 - 22*r**3 + 850*r**2 - 22*r + 297
A = Rat(11 + 9*r*r, 2 - 22*r)
B = Rat(9 + 11*r*r, 22 - 2*r)
C = -1 + Rat(2, 11)*A - A*A
E = Rat(9, 11) - 2*B - B*B
D = A*B.diff() - B*A.diff()
P = (C*B.diff() - E*A.diff()) / D
Q = (A*E - B*C) / D
R = [Rat(1), A, -1 + Rat(2, 11)*A]
S = [Rat(1), B, Rat(9, 11) - 2*B]
for j in range(2, 8):
    R.append((A + j*P)*R[j] + Q*R[j].diff())
    S.append((B + j*P)*S[j] + Q*S[j].diff())


def check_poles():
    assert D.n*(r-11)**2*(11*r-1)**2 == -10*h*D.d
    p, q = (Rat(110*h)*f for f in (P, Q))
    assert p.d == q.d == Z([1])
    assert p.n.degree() == 6 and q.n.degree() == 7
    assert abs(h.resultant(h.derivative())) == 2**11 * 3**4 * 5**2 * 7 * 11**3 * 31 * 67**2 * 103**2
    assert abs(h.resultant(q.n)) == 2**16 * 3**5 * 5**16 * 11**6 * 31 * 67**6
    J = -Rat(605*(11*r-1)*h) * R[3]
    assert J.d == Z([1])
    assert abs(h.resultant(J.n)) == 2**14 * 3**6 * 5**14 * 11**7 * 31 * 67**8 * 39301**2

    def mod(f):
        return nmod_poly([int(c) % 39301 for c in f], 39301)

    common = mod(h).gcd(mod(J.n))
    assert common == mod(r*r - 3693*r + 1)
    u, v = mod(R[4].n), mod(R[4].d)
    assert (v // v.gcd(u)) % common == mod(Z([0]))


# Pairs represent a + b*tau with tau^2 = -2.
def product(t, u):
    a, b = t
    c, d = u
    return a*c - 2*b*d, a*d + b*c


def residual_norm(j):
    u, v = U[j], V[j]
    for _ in range(j):
        u = product(u, V[1])
        v = product(v, U[1])
    a, b = u[0] - v[0], u[1] - v[1]
    return a*a + 2*b*b


def strip(n, base):
    while True:
        d = n.gcd(base)
        if d == Z([1]):
            return n
        n = n // d


def check_duplication():
    base = (11*r-1)*(r-11)*h
    N = {}
    for j in (2, 3, 4):
        f = residual_norm(j)
        assert strip(f.d, 110*base) == Z([1])
        N[j] = strip(f.n, 2*base)
        assert N[j].content() == 1 and N[j].degree() == 48*j - 36
    g = gcd(N[2].resultant(N[3]), N[2].resultant(N[4]))
    assert g > 0
    # Divide out small factors and every listed larger prime, to exhaustion.
    for i in range(2, 104):
        while g % i == 0:
            g //= i
    candidates = [349, 353, 1931, 3499, 9403, 12071, 39301]
    for q in candidates:
        assert all(q % d for d in range(2, isqrt(q)+1)) and g % q == 0
        while g % q == 0:
            g //= q
    assert g == 1
    assert [(q+1)//2 for q in candidates if q % 8 == 5] == [5*35, 43*457]
    print("Degrees:", [N[j].degree() for j in (2, 3, 4)])
    print("Prime divisors above 103:", candidates)


if __name__ == "__main__":
    check_poles()
    U, V = {}, {}
    for j in range(1, 5):
        a, b = R[j]*R[j], S[j]*S[j]
        U[j] = a-b, -2*(a+b)
        c, d = R[2*j], S[2*j]
        V[j] = 2*(d-c), -2*(c+d)
    check_duplication()
