"""Exact cyclotomic certificates for the decimal drift. Requires python-flint and gmpy2."""
from math import gcd, lcm
from sys import argv

from flint import fmpz_poly as F
import gmpy2 as mp

if not __debug__:
    raise RuntimeError('Run the certificate with assertions enabled.')


def order(t):
    h = 1
    while pow(10, h, t) != 1 % t:
        h += 1
    return h


def exponent(n, p):
    j = 0
    while n % p == 0:
        n //= p
        j += 1
    return j


def phases(t, ell, rho, g):
    P, h = [0], 1
    for j in range(1, ell + 1):
        P.append((P[-1] + rho*(g//t)*j*h) % g)
        h = h*10 % t
    assert P[ell] == 0
    return P


def coefficients(t, ell, g, rho):
    """Integer polynomials for 200*g times the six coefficients."""
    # Coefficients of U and V in descending order. D is the conjugate of A.
    A, B, C, E, G = [[0]*g for _ in range(5)]
    P = phases(t, ell, rho, g)
    # The Fourier sums in Section 8 group m phases per residue class.
    step = lcm(order(t), 3**exponent(t, 3))
    m = ell//step
    h = g//m
    inv = pow(step//h, -1, m)

    def slope(i):
        diff = (P[(i+step) % ell]-P[i]) % g
        assert diff % h == 0
        return diff//h * inv % m

    for j in range(1, step+1):
        sa, sb = slope(j-1), slope(j)
        a, b = (P[j-1]-j*sa) % g, (P[j]-j*sb) % g
        na, nb = (-P[j-1]-j*((-sa) % m)) % g, (-P[j]-j*((-sb) % m)) % g
        z = j*m % g
        if z == 0:
            assert a == b
            B[-a] -= 90*g*(m-2*((-sa) % m))
            C[-a] += 99*g
            E[a] += 10*g*(10*(m-2*sb)-(m-2*sa))
            G[a] -= 81*g
            A[-a] += 100*g*(sa*(m-sa)-sb*(m-sb))
            continue
        v = gcd(g, z)
        d = g//v
        # T(c) = sum i*c^(i+1)/d,  S(c) = sum i*(d-i)*c^i/(2*d).
        for i in range(1, d):
            k, f = i*z, v*i*m
            A[(k+na) % g] += 100*f*m*(d-i)
            A[(k+nb) % g] -= 100*f*m*(d-i)
            A[(k+z+na) % g] += 200*f*((-sa) % m)
            A[(k+z+nb) % g] -= 200*f*((-sb) % m)
            B[(k+z+na) % g] -= 180*f
            E[(k+z+b) % g] += 200*f
            E[(k+z+a) % g] -= 20*f
    D = A[:1]+A[:0:-1]
    phi = F.cyclotomic(g)
    return tuple(F(y) % phi for y in (A, B, C, D, E, G))


def norm(g, coeff):
    """Eliminate M, then take the absolute norm in the g-th cyclotomic field."""
    a, b, c, d, e, f = coeff
    phi = F.cyclotomic(g)
    if a:
        R = ((a*f-c*d)**2-(a*e-b*d)*(b*f-c*e)) % phi
    else:
        assert not d
        R = (b*f-c*e) % phi
    N = abs(int(R.resultant(phi)))
    assert N > 0
    return mp.mpz(N)


def strip(n, bad):
    while True:
        d = mp.gcd(n, bad)
        if d == 1:
            return n
        n //= d
        bad = d


def prime_divisors(n):
    for q in range(2, n+1):
        if n % q == 0:
            yield q
            while n % q == 0:
                n //= q
        if n == 1:
            return


def order_filter(n, v):
    # For any candidate p, ord_p(10) = v*2^a*5^c < p <= n.
    n = strip(n, 10*v)
    if n == 1:
        return 1
    length = n.bit_length()
    s = (mp.mpz(1) << length)*mp.mpz(5)**((length+1)//2)
    z = mp.powmod(10, s, n)
    d = mp.gcd(n, mp.powmod(z, v, n)-1)
    for q in prime_divisors(v):
        if d == 1:
            break
        d = strip(d, mp.powmod(z, v//q, d)-1)
    return d


def options(t, ell, p):
    """Possible gcd contributions and inverse powers for p = 2 or 5."""
    cap = exponent(ell, p)
    h = 0
    while True:
        yield p**min(h, cap), pow(p, -h, t)
        h += 1
        if h > cap and pow(p, h-cap, t) == 1:
            break


def cases(v):
    delta = gcd(v, 9)
    t = v//delta
    ell = lcm(t, order(t))
    for d, x in options(t, ell, 2):
        for e, y in options(t, ell, 5):
            g = gcd(v, ell)*d*e
            rho = (9//delta*x*y) % t
            yield t, ell, g, min(rho*pow(10, i*g, t) % t for i in range(ell//g))


def discharge(d, v, coeff, ell, g):
    """Compare both drift coordinates directly at every surviving order."""
    if d == 1:
        return
    # The order filter has already forced the prime-to-10 part to be v.
    B = d.bit_length()
    for a in range(B):
        u = 2**a
        while v*u < d:
            r = v*u
            w = mp.gcd(d, mp.powmod(10, r, d)-1)
            for p in (2, 5):
                if r % p:
                    continue
                if w == 1:
                    break
                w = strip(w, mp.powmod(10, r//p, w)-1)
            if w > 1 and gcd(r, ell) == g:
                m = r//g
                z = mp.powmod(10, m, w)

                def val(f):
                    s = mp.mpz(0)
                    for j in reversed(f.coeffs()):
                        s = (s*z+int(j)) % w
                    return s

                A, B1, C, D, E, G = (val(x) for x in coeff)
                assert mp.gcd(w, (A*m+B1)*m+C, (D*m+E)*m+G) == 1
            u *= 5


def run(v):
    count, largest, total, residue = 0, 0, 0, 0
    for t, ell, g, rho in sorted(set(cases(v))):
        coeff = coefficients(t, ell, g, rho)
        N = norm(g, coeff)
        d = order_filter(N, v)
        discharge(d, v, coeff, ell, g)
        count += 1
        largest = max(largest, N.bit_length())
        total += N.bit_length()
        residue = (residue + int(N % 1000000007)) % 1000000007
    print(v, count, largest, total, residue, flush=True)


if __name__ == "__main__":
    if len(argv) != 3 or not 1 <= int(argv[1]) <= int(argv[2]):
        raise SystemExit("usage: python3 verify_drift.py FIRST_V LAST_V")
    for v in range(int(argv[1]), int(argv[2])+1):
        if gcd(v, 10) == 1 and 9 % v:
            run(v)
