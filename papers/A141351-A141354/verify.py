"""Exact checks for A141351 through A141354. Run with Python 3 and SymPy."""

from math import comb

from sympy import Matrix, Poly, Rational, symbols


def moment(k, base):
    return comb(2*k, k) // (k+1) + (base**k if k else 0)


def direct(n, base):
    entries = [moment(k, base) for k in range(2*n+1)]
    return Matrix(n+1, n+1, lambda i, j: entries[i+j]).det(method="domain-ge")


def check_recurrences():
    n, t, x0, x1, x2, x3 = symbols("n t x0 x1 x2 x3")
    b = [(n+1-i)*x + (2-4*(n-i))*y
         for i, (x, y) in enumerate(zip((x0, x1, x2), (x1, x2, x3)))]
    lhs = ((n+1)*x0 + (2-4*n-2*n*t)*x1 + ((8*n-12)*t+(n-1)*t**2)*x2
           + (10-4*n)*t**2*x3)
    assert (lhs - b[0] + 2*t*b[1] - t**2*b[2]).expand() == 0
    f = lambda k: (t-4)*k + t+2
    assert (f(n)-2*f(n-1)+f(n-2)).expand() == 0
    assert (t**2 * (2*t - f(1)) - 2*t**2).expand() == 0
    for base in (1, 2):
        a = [moment(k, base) for k in range(1001)]
        for k in range(3, len(a)):
            if base == 1:  # A141351, Mathar 2014
                r = (2*(-3*k+1), 9*k-13, 2*(-2*k+5))
            else:  # A141353, Mathar 2012
                r = (2*(-4*k+1), 4*(5*k-7), 8*(-2*k+5))
            residual = (k+1)*a[k] + sum(r[j-1]*a[k-j] for j in (1, 2, 3))
            assert residual == (2*base**2 if k == 3 else 0)
    print("Exact factorization, boundary residuals at n = 3 and recurrences for 4 <= n <= 1000 passed.")


def check_transforms():
    # Numerators and expanded denominators of the two OEIS generating functions.
    for base, num, den in (
        (1, [1, -2, -5, -7, 0, 0, 1], [1, -1, 0, -2, 2, 0, 1, -1]),
        (2, [1, -5, -1, 1], [1, -2, 0, 2, -1]),
    ):
        values = []
        for n in range(51):
            value = num[n] if n < len(num) else 0
            value -= sum(den[j]*values[n-j] for j in range(1, min(n+1, len(den))))
            assert value == direct(n, base), (n, base)
            values.append(value)
    print("Both generating functions match direct determinants for 0 <= n <= 50.")


def check_polynomials():
    t = symbols("t")
    q = [1, 1-t]
    for k in range(2, 17):
        q.append(((2-t)*q[-1]-q[-2]).expand())
    previous = None
    for n in range(len(q)):
        p = Poly(direct(n, t), t)
        v = q[:n+1]
        assert p == Poly(sum(v)**2-n*(1+sum(x*x for x in v)), t)
        if n < 2:
            assert p == Poly([1, 1-2*t][n], t)
            continue
        assert p.degree() == 2*n and p.LC() == 1-n
        roots = p.intervals(eps=Rational(1, 10**10))
        ((a, b), left), ((c, d), right) = roots
        assert left == right == 1 and b < 0 < c
        if previous:
            assert previous[0] < a and d < previous[1]
        previous = b, c
    print("Polynomial identities passed through n = 16. Both simple roots nest for 2 <= n <= 16.")


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run with assertions enabled.")
    check_recurrences()
    check_transforms()
    check_polynomials()
