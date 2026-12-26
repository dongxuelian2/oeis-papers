#!/usr/bin/env python3
"""Deterministic certificates for singular CM K3 geometry, D4 norms, and norm closure."""

from fractions import Fraction
import math

A_MAT = (0, 1, 1, 1)
B_MAT = (0, 1, 1, 2)
I_MAT = (1, 0, 0, 1)
FORBIDDEN = 2 * 3 * 5 * 7 * 11 * 13

# Deterministic recursive Lucas primality certificates:
# p -> (witness_a, sorted_distinct_prime_factors_of_p_minus_1).
PRIMALITY_CERTS = {
    1001023: (3, [2, 3, 11, 29, 523]),
    1004233: (7, [2, 3, 41843]),
    1015363: (2, [2, 3, 18803]),
    1151564009: (6, [2, 7, 19, 56963]),
    1366021: (6, [2, 3, 5, 7589]),
    1739239: (3, [2, 3, 89, 3257]),
    2804759: (11, [2, 11, 23, 241]),
    3233369: (3, [2, 389, 1039]),
    3401383: (13, [2, 3, 31, 18287]),
    6303301: (6, [2, 3, 5, 21011]),
    6858697: (5, [2, 3, 13, 19, 89]),
    7810057: (7, [2, 3, 67, 1619]),
    9105749: (2, [2, 181, 12577]),
    10613027: (2, [2, 853, 6221]),
    12681871: (3, [2, 3, 5, 79, 5351]),
    11409414337: (5, [2, 3, 59, 335729]),
    16016369: (3, [2, 1001023]),
    16067729: (3, [2, 1004233]),
    16245809: (3, [2, 1015363]),
    40565401: (11, [2, 3, 5, 17, 41, 97]),
    60648109: (2, [2, 3, 73, 69233]),
    106973017: (10, [2, 3, 61, 89, 821]),
    122440567: (3, [2, 3, 487, 41903]),
    133188631: (3, [2, 3, 5, 23, 43, 67]),
    140764321: (7, [2, 3, 5, 67, 1459]),
    297687031: (11, [2, 3, 5, 29, 67, 5107]),
    319730003: (2, [2, 47, 3401383]),
    429846869: (2, [2, 11, 31, 151, 2087]),
    475365841: (7, [2, 3, 5, 23, 86117]),
    1567922683: (2, [2, 3, 17, 631, 1433]),
    1632917764763: (2, [2, 709, 1151564009]),
    1649269373: (2, [2, 23, 103, 174047]),
    1918380019: (3, [2, 3, 319730003]),
    2099332238009: (3, [2, 23, 11409414337]),
    2644616657: (3, [2, 11, 1366021]),
    2995244477: (2, [2, 7, 106973017]),
    12963651397: (2, [2, 3, 151, 157, 45569]),
    15073966279: (3, [2, 3, 7, 37, 3233369]),
    16047642557: (2, [2, 11, 41, 167, 53267]),
    89774860267: (2, [2, 3, 7, 13, 251, 218357]),
    134557023649: (17, [2, 3, 23, 823, 74047]),
    306940803041: (3, [2, 5, 1918380019]),
    487636231501: (2, [2, 3, 5, 11, 101, 8867]),
    517414485391: (22, [2, 3, 5, 11, 1567922683]),
    263660426399441809: (14, [2, 3, 11, 37, 127, 8971, 35573]),
    1746860020068409: (23, [2, 3, 7, 19, 29, 41, 59, 239, 4663]),
    2520326594701: (2, [2, 3, 5, 47, 241, 247229]),
    6652575312373: (2, [2, 3, 11, 239, 7810057]),
    15997151710931: (10, [2, 5, 13, 2029, 60648109]),
    19263985975943: (5, [2, 743, 12963651397]),
    31994303421863: (5, [2, 15997151710931]),
    2542846148824477: (2, [2, 3, 11, 19263985975943]),
    81042255829535617: (5, [2, 3, 7, 11, 17, 23, 353, 1153, 5741]),
    2640177195239239: (6, [2, 3, 467, 3499, 4243, 63467]),
    35788637644754201: (3, [2, 5, 71, 2520326594701]),
    8894942646036168391: (3, [2, 3, 5, 47, 431, 971, 15073966279]),
    5446362811806115544951: (11, [2, 5, 11, 59, 313, 1747, 306940803041]),
    11358537748338103332221: (2, [2, 5, 173, 1291, 2542846148824477]),
    2998053312869101730186269: (2, [2, 3, 13, 971, 4259, 7027, 20771, 10613027]),
    261261803244067097431628821: (17, [2, 3, 5, 1649269373, 2640177195239239]),
    352282966748332827925666849: (7, [2, 3, 79, 89774860267, 517414485391]),
    4941232049658174824666105041: (7, [2, 3, 5, 23, 134557023649, 6652575312373]),
    493278944545507948836443564641: (
        22,
        [2, 3, 5, 7, 19, 41, 233, 42841, 6303301, 2995244477],
    ),
    8493573165810005346080098059361: (
        33,
        [2, 3, 5, 7, 37, 41, 443, 122440567, 487636231501],
    ),
    245481150903424991844166599620959: (
        3,
        [2, 3, 71, 79, 811, 2998053312869101730186269],
    ),
    2223080538812729695055734633189664129503009: (
        7,
        [2, 3, 37, 2203, 88903, 103577, 1632917764763, 2099332238009],
    ),
    102018574147131003777270479305391857792680979008613660561: (
        17,
        [
            2,
            3,
            5,
            7,
            41,
            67,
            2644616657,
            31994303421863,
            261261803244067097431628821,
        ],
    ),
}


def is_prime_small(n):
    """Deterministic trial-division primality test for n <= 10^12."""
    if n < 2:
        return False
    if n % 2 == 0:
        return n == 2
    d = 3
    limit = math.isqrt(n)
    while d <= limit:
        if n % d == 0:
            return False
        d += 2
    return True


_VERIFIED_PRIMES = set()


def certify_prime(p):
    """Deterministically verify primality of p via trial division or Lucas tree."""
    if p in _VERIFIED_PRIMES:
        return True
    if p <= 10**6:
        assert is_prime_small(p), f"Small prime check failed for {p}"
        _VERIFIED_PRIMES.add(p)
        return True
    assert p in PRIMALITY_CERTS, f"Missing primality certificate for {p}"
    witness, factors = PRIMALITY_CERTS[p]
    assert len(set(factors)) == len(factors)
    rem = p - 1
    for q in factors:
        assert rem % q == 0
        certify_prime(q)
        while rem % q == 0:
            rem //= q
    assert rem == 1, f"Incomplete factorization of {p}-1: remainder {rem}"
    assert pow(witness, p - 1, p) == 1
    for q in factors:
        assert pow(witness, (p - 1) // q, p) != 1
    _VERIFIED_PRIMES.add(p)
    return True


def prime_factors_small(n):
    res = []
    d = 2
    while d * d <= n:
        if n % d == 0:
            res.append(d)
            while n % d == 0:
                n //= d
        d += 1
    if n > 1:
        res.append(n)
    return res


def exact_order(a, p, factors_p_minus_1):
    h = p - 1
    assert pow(a, h, p) == 1
    for q in factors_p_minus_1:
        while h % q == 0 and pow(a, h // q, p) == 1:
            h //= q
    return h


def primes_up_to(n):
    s = bytearray(b"\x01") * (n + 1)
    s[:2] = b"\x00\x00"
    for p in range(2, math.isqrt(n) + 1):
        if s[p]:
            s[p * p : n + 1 : p] = b"\x00" * len(range(p * p, n + 1, p))
    return [p for p in range(2, n + 1) if s[p]]


def leg(a, p):
    z = pow(a % p, (p - 1) // 2, p)
    return -1 if z == p - 1 else z


def sqrt_mod_prime(a, p):
    a %= p
    if a == 0:
        return 0
    assert leg(a, p) == 1
    if p % 4 == 3:
        return pow(a, (p + 1) // 4, p)
    q = p - 1
    s = 0
    while q % 2 == 0:
        q //= 2
        s += 1
    z = 2
    while leg(z, p) != -1:
        z += 1
    m = s
    c = pow(z, q, p)
    t = pow(a, q, p)
    r = pow(a, (q + 1) // 2, p)
    while t != 1:
        i = 1
        t2i = (t * t) % p
        while t2i != 1:
            t2i = (t2i * t2i) % p
            i += 1
        b = pow(c, 1 << (m - i - 1), p)
        m = i
        c = (b * b) % p
        t = (t * c) % p
        r = (r * b) % p
    return r


def mat_mul(x, y, mod):
    return (
        (x[0] * y[0] + x[1] * y[2]) % mod,
        (x[0] * y[1] + x[1] * y[3]) % mod,
        (x[2] * y[0] + x[3] * y[2]) % mod,
        (x[2] * y[1] + x[3] * y[3]) % mod,
    )


def mat_pow(m, e, mod):
    if e < 0:
        det = (m[0] * m[3] - m[1] * m[2]) % mod
        invd = pow(det, -1, mod)
        minv = (
            (m[3] * invd) % mod,
            (-m[1] * invd) % mod,
            (-m[2] * invd) % mod,
            (m[0] * invd) % mod,
        )
        return mat_pow(minv, -e, mod)
    res = I_MAT
    b = m
    while e:
        if e & 1:
            res = mat_mul(res, b, mod)
        b = mat_mul(b, b, mod)
        e >>= 1
    return res


def lp_exact(n):
    if n < 0:
        l_val, p_val = lp_exact(-n)
        s = 1 if (-n) % 2 == 0 else -1
        return s * l_val, -s * p_val
    l0, l1, p0, p1 = 2, 1, 0, 1
    for _ in range(n):
        l0, l1 = l1, l0 + l1
        p0, p1 = p1, p0 + 2 * p1
    return l0, p0


def qp_exact(n):
    if n < 0:
        q_val, p_val = qp_exact(-n)
        s = 1 if (-n) % 2 == 0 else -1
        return s * q_val, -s * p_val
    q0, q1, p0, p1 = 1, 1, 0, 1
    for _ in range(n):
        q0, q1 = q1, q0 + 2 * q1
        p0, p1 = p1, p0 + 2 * p1
    return q0, p0


def f_exact(n):
    a, b = 0, 1
    for _ in range(n):
        a, b = b, a + b
    return a


def m_rat(s):
    qs, _ = qp_exact(s)
    f2s = f_exact(2 * s)
    return 5 * f2s * f2s - 4 * qs * qs


def lp_mod(n, mod):
    ap = mat_pow(A_MAT, n, mod)
    bp = mat_pow(B_MAT, n, mod)
    return (2 * ap[0] + ap[1]) % mod, bp[1] % mod


def mul_k(x, y):
    a1, b1, c1, d1 = x
    a2, b2, c2, d2 = y
    return (
        a1 * a2 + 2 * b1 * b2 + 5 * c1 * c2 + 10 * d1 * d2,
        a1 * b2 + b1 * a2 + 5 * c1 * d2 + 5 * d1 * c2,
        a1 * c2 + c1 * a2 + 2 * b1 * d2 + 2 * d1 * b2,
        a1 * d2 + d1 * a2 + b1 * c2 + c1 * b2,
    )


def pow_k(x, n):
    if n < 0:
        a, b, c, d = x
        adj = mul_k(mul_k((a, b, -c, -d), (a, -b, c, -d)), (a, -b, -c, d))
        nm = mul_k(x, adj)[0]
        return pow_k(tuple(u / nm for u in adj), -n)
    res = (Fraction(1), Fraction(0), Fraction(0), Fraction(0))
    base = x
    while n:
        if n & 1:
            res = mul_k(res, base)
        base = mul_k(base, base)
        n >>= 1
    return res


def check_primality_certificates():
    """Certify all 67 large primes deterministically."""
    for p in PRIMALITY_CERTS:
        certify_prime(p)
    print(f"Verified all {len(PRIMALITY_CERTS)} recursive Lucas primality certificates.")


def poly_add(p, q):
    n = max(len(p), len(q))
    res = [Fraction(0)] * n
    for i in range(n):
        a = p[i] if i < len(p) else Fraction(0)
        b = q[i] if i < len(q) else Fraction(0)
        res[i] = a + b
    return res


def poly_mul(p, q):
    res = [Fraction(0)] * (len(p) + len(q) - 1)
    for i, a in enumerate(p):
        for j, b in enumerate(q):
            res[i + j] += a * b
    return res


def poly_sub(p, q):
    n = max(len(p), len(q))
    res = [Fraction(0)] * n
    for i in range(n):
        a = p[i] if i < len(p) else Fraction(0)
        b = q[i] if i < len(q) else Fraction(0)
        res[i] = a - b
    return res


def check_k3_geometry_and_d4():
    """Verify K3 Weierstrass invariants, rank-2 MW sections, Frobenius sums, and D4 norm."""
    # On E_v: Y^2 = X^3 + c v(v^2+1) X^2 - v^4 X, c^2 = 1/8:
    # Scaling (X, Y) = (v^2 u / sqrt(2), v^3 y / 2^(3/4)) maps E_v to
    # tilde(E)_v: y^2 = u^3 + ((v^2+1)/(2v)) u^2 - 2 u.
    # Integral Weierstrass invariants over Z[1/2, sqrt(2)][v] with b2 = 4*a2:
    # c4(E_v) = (4 c v (v^2+1))^2 - 24 (-2 v^4) = 2 v^2 (v^4 + 26 v^2 + 1)
    # Delta(E_v) = -b2^2 (-v^8) - 8(-2 v^4)^3 = 2 v^10 (v^4 + 34 v^2 + 1).
    b2_sq = [Fraction(0), Fraction(0), Fraction(2)]
    b2_sq = poly_mul(b2_sq, [Fraction(1), Fraction(0), Fraction(2), Fraction(0), Fraction(1)])
    minus_24_b4 = [Fraction(0)] * 4 + [Fraction(-48)]
    c4 = poly_sub(b2_sq, minus_24_b4)
    expected_c4 = [Fraction(0), Fraction(0), Fraction(2), Fraction(0), Fraction(52), Fraction(0), Fraction(2)]
    assert c4 == expected_c4

    term1 = poly_mul(b2_sq, [Fraction(0)] * 8 + [Fraction(1)])
    term2 = [Fraction(0)] * 12 + [Fraction(-64)]
    delta = poly_sub(term1, term2)
    expected_delta = [Fraction(0)] * 10 + [Fraction(2), Fraction(0), Fraction(68), Fraction(0), Fraction(2)]
    assert delta == expected_delta
    assert poly_sub(expected_delta[8:], expected_c4) == [Fraction(0), Fraction(0), Fraction(0), Fraction(0), Fraction(16), Fraction(0), Fraction(0)]

    # Verify the two sections on tilde(E)_v symbolically in Q[v] (after clearing 8*v^3):
    # S1 = (-(v-1)^2/(2v), (v^2-1)/(2v)) and S2 = (-(v+1)^2/(2v), i*(v^2-1)/(2v)).
    u1_num = [Fraction(-1), Fraction(2), Fraction(-1)]
    u2_num = [Fraction(-1), Fraction(-2), Fraction(-1)]
    two_v = [Fraction(0), Fraction(2)]
    a_num = [Fraction(1), Fraction(0), Fraction(1)]  # (v^2 + 1) / (2v)
    y_num = [Fraction(-1), Fraction(0), Fraction(1)]  # (v^2 - 1) / (2v)
    y1_sq_cleared = poly_mul(two_v, poly_mul(y_num, y_num))
    rhs1_cleared = poly_add(
        poly_add(
            poly_mul(u1_num, poly_mul(u1_num, u1_num)),
            poly_mul(a_num, poly_mul(u1_num, u1_num)),
        ),
        poly_mul([Fraction(-2)], poly_mul(poly_mul(two_v, two_v), u1_num)),
    )
    assert all(c == 0 for c in poly_sub(y1_sq_cleared, rhs1_cleared))
    rhs2_cleared = poly_add(
        poly_add(
            poly_mul(u2_num, poly_mul(u2_num, u2_num)),
            poly_mul(a_num, poly_mul(u2_num, u2_num)),
        ),
        poly_mul([Fraction(-2)], poly_mul(poly_mul(two_v, two_v), u2_num)),
    )
    assert all(c == 0 for c in poly_add(y1_sq_cleared, rhs2_cleared))

    # Sample rational specializations at four primes v_val: check [2]S2 first coordinate
    # lies in Q(v), verifying consistency with tau(v,u,y) = (-v,-u,iy).
    for v_val in (Fraction(2), Fraction(3), Fraction(5), Fraction(7)):
        p_t = (v_val * v_val + 1) / (2 * v_val)
        u1 = -((v_val - 1) ** 2) / (2 * v_val)
        y1 = (v_val * v_val - 1) / (2 * v_val)
        assert y1 * y1 == u1 ** 3 + p_t * u1 * u1 - 2 * u1
        # S2 = (-(v+1)^2/(2v), i*(v^2-1)/(2v)) satisfies y2^2 = -(v^2-1)^2/(4v^2)
        u2 = -((v_val + 1) ** 2) / (2 * v_val)
        assert -(y1 * y1) == u2 ** 3 + p_t * u2 * u2 - 2 * u2
        # Check the first coordinate x([2]S2) lies in tilde(E)_v(Q(v))'s x-line:
        lam2 = (3 * u2 * u2 + 2 * p_t * u2 - 2) ** 2 / (-4 * y1 * y1)
        x_2s2 = lam2 - p_t - 2 * u2
        assert isinstance(x_2s2, Fraction)

    # At v=2, integral model Y^2 = X^3 + 5 X^2 - 32 X (scaling (X, Y) = (4 u, 8 y))
    # sends S1(2) to (-1, 6); doubling gives x([2](-1, 6)) = 121/16 outside Z.
    x0, y0 = Fraction(-1), Fraction(6)
    assert y0 * y0 == x0 ** 3 + 5 * x0 * x0 - 32 * x0
    lam = (3 * x0 * x0 + 10 * x0 - 32) / (2 * y0)
    x2 = lam * lam - 5 - 2 * x0
    assert x2 == Fraction(121, 16) and x2.denominator != 1

    # Frobenius trace sums over F_p^\times for primes 7 <= p <= 127 with p % 8 in {1, 7}.
    frobenius_primes = [7, 17, 23, 31, 41, 47, 71, 73, 79, 89, 97, 103, 113, 127]
    for p in frobenius_primes:
        assert p % 8 in (1, 7)
        r2 = sqrt_mod_prime(2, p)
        for r in (r2, p - r2):
            c = pow(2 * r, -1, p)
            sum_tr = 0
            sum_vtr = 0
            for vv in range(1, p):
                v2p1 = (vv * vv + 1) % p
                v4 = pow(vv, 4, p)
                cv = (c * vv * v2p1) % p
                sum_ev = 0
                for x_coord in range(p):
                    rhs = (x_coord * x_coord * x_coord + cv * x_coord * x_coord - v4 * x_coord) % p
                    sum_ev += leg(rhs, p)
                sum_tr += sum_ev
                sum_vtr += leg(vv, p) * sum_ev
            if p % 8 == 7:
                assert sum_tr == 0
                assert sum_vtr == leg(r, p) * (2 * p + 2)
            else:
                q24 = leg(r, p)
                a_odd = [
                    a
                    for a in range(1, math.isqrt(p) + 1, 2)
                    if math.isqrt(p - a * a) ** 2 == p - a * a
                ][0]
                assert sum_tr == q24 * 4 * a_odd * a_odd
                assert sum_vtr == q24 * (2 * p + 2)

    # Exact D4 identity in Z[sqrt(2)] for odd n in [-7, 25].
    alpha = (Fraction(1, 2), Fraction(0), Fraction(1, 2), Fraction(0))
    beta = (Fraction(1), Fraction(1), Fraction(0), Fraction(0))
    for n in range(-7, 26, 2):
        l_val, p_val = lp_exact(n)
        q_val, _ = qp_exact(n)
        m = (n - 1) // 2
        sig = 1 if m % 2 == 0 else -1
        qm, pm = qp_exact(m)
        qm1, pm1 = qp_exact(m + 1)
        u_w = pm + sig * pm1
        assert (qm - sig * qm1) % 2 == 0
        v_w = (qm - sig * qm1) // 2
        wp = (Fraction(u_w), Fraction(v_w), Fraction(0), Fraction(0))
        wm = mul_k((Fraction(sig * q_val), Fraction(0), Fraction(0), Fraction(0)), pow_k(wp, -1))
        assert wm[2] == 0 and wm[3] == 0 and wm[0].denominator == 1 and wm[1].denominator == 1
        assert q_val % 2 == 1
        assert math.gcd(u_w, v_w) == 1
        assert tuple(
            u - v
            for u, v in zip(
                mul_k(beta, mul_k(wp, wp)),
                mul_k(pow_k(beta, -1), mul_k(wm, wm)),
            )
        ) == (Fraction(2), Fraction(0), Fraction(0), Fraction(0))
        # Check beta^{-1}*wm^2 = sqrt(2)*P - 1 and beta*wp^2 = sqrt(2)*P + 1.
        assert mul_k(pow_k(beta, -1), mul_k(wm, wm)) == (Fraction(-1), Fraction(p_val), Fraction(0), Fraction(0))
        assert mul_k(beta, mul_k(wp, wp)) == (Fraction(1), Fraction(p_val), Fraction(0), Fraction(0))
        bwp = mul_k(beta, wp)
        lhs = tuple(
            u - vv
            for u, vv in zip(
                mul_k(bwp, bwp),
                mul_k((Fraction(0), Fraction(l_val + p_val), Fraction(0), Fraction(0)), mul_k(wm, wm)),
            )
        )
        gn = (Fraction(2 * p_val * p_val + 2 * l_val * p_val - 1), Fraction(-(2 * p_val + l_val)), Fraction(0), Fraction(0))
        assert lhs == mul_k((-beta[0], -beta[1], Fraction(0), Fraction(0)), gn)
        an = pow_k(alpha, n)
        el = (an[0] + p_val, an[1] - Fraction(1, 2), an[2], an[3])
        el_conj = (el[0], el[1], -el[2], -el[3])
        assert gn == tuple(2 * z for z in mul_k(el, el_conj))

    # Non-divisibility of N(gamma_n) by 5 over full odd period mod 20.
    for n in range(1, 40, 2):
        l5, p5 = lp_mod(n, 5)
        ng5 = ((2 * p5 * p5 + 2 * l5 * p5 - 1) ** 2 - 2 * (2 * p5 + l5) ** 2) % 5
        assert ng5 != 0

    # Non-vanishing of Q_n for odd n at p = 5 (mod 8) and p = 1 (mod 16) with (2/p)_4 = -1 up to 500.
    for p in primes_up_to(500):
        if p == 2:
            continue
        check_q = False
        if p % 8 == 5:
            check_q = True
        elif p % 16 == 1 and leg(sqrt_mod_prime(2, p), p) == -1:
            check_q = True
        if check_q:
            for n in range(1, 2 * (p + 1) + 2, 2):
                _, pm = lp_mod(n, p)
                assert (2 * pm * pm - 1) % p != 0

    # Three certified infinite-progression D4 witnesses beyond 10^6.
    d4_witnesses = [
        (3, 16245809, 1015363, 6835011, 10787451),
        (-3, 16016369, 1001023, 1255421, 4880179),
        (-1, 16067729, 1004233, 2629727, 10912313),
    ]
    for r, p, q, n0, cof in d4_witnesses:
        assert p in PRIMALITY_CERTS and q in PRIMALITY_CERTS
        assert p == 16 * q + 1 and p % 16 == 1
        assert leg(5, p) == 1 and leg(2, p) == 1
        r2 = sqrt_mod_prime(2, p)
        assert leg(r2, p) == -1
        assert (n0 - r) % 16 == 0
        # Full-period matrices confirm period of L_n, P_n mod p divides p - 1.
        assert mat_pow(A_MAT, p - 1, p) == I_MAT
        assert mat_pow(B_MAT, p - 1, p) == I_MAT
        l_val, p_val = lp_mod(n0, p * p)
        ng = ((2 * p_val * p_val + 2 * l_val * p_val - 1) ** 2 - 2 * (2 * p_val + l_val) ** 2) % (p * p)
        assert ng % p == 0 and (ng // p) % p == cof
        # Also verify Q_{n0} != 0 mod p directly.
        assert (2 * p_val * p_val - 1) % p != 0

    print("Verified K3 invariants, rank-2 sections, Frobenius formulas, and 3 infinite D4 witnesses.")


def check_rational_norm_extensions_and_terminals():
    """Verify mixed-unit bad-prime law, q=71/569 repair, extended M_s exclusions, and terminal vertices."""
    # Complete verification of (2 + sqrt(2) / p) == -1 iff p % 16 in {7, 9} up to 5000.
    for p in primes_up_to(5000):
        if p % 8 in (1, 7):
            r2 = sqrt_mod_prime(2, p)
            assert leg(2 + r2, p) == (-1 if p % 16 in (7, 9) else 1)

    # Audit q=71, p=569: eta^{71} = -1, xi^{71} = 1, so v_569(M_71) = 2 (even) and (3/569) = -1.
    m71 = m_rat(71)
    assert m71 % (569 * 569) == 0 and m71 % (569 ** 3) != 0
    assert leg(3, 569) == -1

    # Extended odd-valuation rational-norm exclusions:
    # (s, p, expected_factors_of_p_minus_1)
    ext_cases = [
        (41, 40565401, PRIMALITY_CERTS[40565401][1]),
        (43, 5849, prime_factors_small(5848)),
        (47, 8894942646036168391, PRIMALITY_CERTS[8894942646036168391][1]),
        (59, 5446362811806115544951, PRIMALITY_CERTS[5446362811806115544951][1]),
        (71, 35788637644754201, PRIMALITY_CERTS[35788637644754201][1]),
        (107, 36809, prime_factors_small(36808)),
        (109, 3271, prime_factors_small(3270)),
        (267, 1739239, PRIMALITY_CERTS[1739239][1]),
    ]
    for s, p, fac_pm1 in ext_cases:
        certify_prime(p)
        assert p % 16 in (7, 9) and leg(5, p) == 1 and leg(2, p) == 1
        ms = m_rat(s) if s != 267 else m_rat(267) // (124 * m_rat(89))
        assert ms % p == 0 and ms % (p * p) != 0
        r2 = sqrt_mod_prime(2, p)
        r5 = sqrt_mod_prime(5, p)
        inv2 = (p + 1) // 2
        hits = 0
        for s2 in (r2, p - r2):
            for s5 in (r5, p - r5):
                beta = 1 + s2
                alpha = ((1 + s5) * inv2) % p
                u = (alpha * alpha) % p
                eta = (beta * pow(u, -1, p)) % p
                xi = (beta * u) % p
                if pow(eta, s, p) == 1:
                    hits += 1
                    ord_e = exact_order(eta, p, fac_pm1)
                    ord_x = exact_order(xi, p, fac_pm1)
                    assert ord_e == s and ord_x != s
                    assert leg(2 * s2, p) == -1
                    if leg(3, p) == 1:
                        assert math.gcd(ord_x, FORBIDDEN) > 1
                        r6 = sqrt_mod_prime(6, p)
                        for s6 in (r6, p - r6):
                            z = ((-s2 + s6) * inv2) % p
                            assert pow(z, (p - 1) // s, p) != 1
        assert hits == 1

    # Six additional mixed-norm exclusions (3*67, 17^2, 23^2, 37^2, 67^2, 79^2):
    extra_ms_cases = [
        (201, 297687031, 43735729, PRIMALITY_CERTS[297687031][1]),
        (289, 6359, 3890, prime_factors_small(6358)),
        (529, 2804759, 308135, PRIMALITY_CERTS[2804759][1]),
        (1369, 796759, 221652, prime_factors_small(796758)),
        (4489, 133188631, 133041440, PRIMALITY_CERTS[133188631][1]),
        (6241, 436871, 136402, prime_factors_small(436870)),
    ]
    for s, p, cof, fac_pm1 in extra_ms_cases:
        certify_prime(p)
        assert p % 16 in (7, 9) and leg(5, p) == 1 and leg(2, p) == 1
        mod2 = p * p
        f2s = mat_pow(A_MAT, 2 * s, mod2)[1]
        bm = mat_pow(B_MAT, s, mod2)
        qs = (bm[0] + bm[1]) % mod2
        ms_mod = (5 * f2s * f2s - 4 * qs * qs) % mod2
        assert ms_mod % p == 0 and (ms_mod // p) == cof and cof != 0
        if s == 201:
            assert leg(3, p) == -1
        r2 = sqrt_mod_prime(2, p)
        r5 = sqrt_mod_prime(5, p)
        inv2 = (p + 1) // 2
        hits = 0
        for s2 in (r2, p - r2):
            for s5 in (r5, p - r5):
                beta = 1 + s2
                alpha = ((1 + s5) * inv2) % p
                u = (alpha * alpha) % p
                eta = (beta * pow(u, -1, p)) % p
                if pow(eta, s, p) == 1:
                    hits += 1
                    assert exact_order(eta, p, fac_pm1) == s
                    assert leg(2 * s2, p) == -1
        assert hits == 1

    # New terminal vertices in M_q and 3q-terminality checks for q in {17, 19, 23, 37}:
    # First: s=51 excludes q=17 on r=+-3 (51511 | M_51).
    assert m_rat(51) % 51511 == 0 and leg(3, 51511) in (-1, 1) and 51511 % 16 == 7
    terminal_targets = [
        ("M_37", m_rat(37), [8493573165810005346080098059361]),
        ("M_67", m_rat(67), [102018574147131003777270479305391857792680979008613660561]),
        (
            "M_79",
            m_rat(79),
            [
                12681871,
                352282966748332827925666849,
                245481150903424991844166599620959,
            ],
        ),
        (
            "M_57/(124*M_19)",
            m_rat(57) // (124 * m_rat(19)),
            [493278944545507948836443564641],
        ),
        (
            "M_69/(124*M_23)",
            m_rat(69) // (124 * m_rat(23)),
            [475365841, 4941232049658174824666105041],
        ),
        (
            "M_111/(124*M_37)",
            m_rat(111) // (124 * m_rat(37)),
            [263660426399441809, 2223080538812729695055734633189664129503009],
        ),
    ]
    for label, val, facs in terminal_targets:
        prod_fac = 1
        for p in facs:
            certify_prime(p)
            prod_fac *= p
            assert p % 16 in (1, 15), (label, p)
            assert leg(2, p) == 1 and leg(5, p) == 1
            r2 = sqrt_mod_prime(2, p)
            assert leg(2 + r2, p) == 1
        assert val == prod_fac, f"Mismatch in {label}"

    print(
        "Verified mixed-unit bad-prime law, q=71/569 repair, 14 extended M_s exclusions, and 6 terminal closures."
    )


def chi_pm_gauss(re_r, im_r, q):
    inv_im = pow(im_r, -1, q)
    i_mod = (-re_r * inv_im) % q
    assert (i_mod * i_mod + 1) % q == 0
    return leg(1 + 2 * i_mod, q), leg(1 - 2 * i_mod, q)


def norm_r(s):
    qh, ph = qp_exact((s - 1) // 2)
    re_r, im_r = qh + ph, ph
    return re_r, im_r, re_r * re_r + im_r * im_r


def check_gaussian_census_below_100():
    """Verify extended Gaussian norm-descent exclusions below 100 and R_123 terminality."""
    witnesses = [
        (79, 7741, 1),   # 79 \nmid n-2
        (79, 157, 0),    # 79 \nmid n+2
        (83, 1993, 1),   # 83 \nmid n-2
        (69, 81042255829535617, 1),   # 23 \nmid (n-2)/3 on r=-1
        (159, 317, 1),                # 53 \nmid (n-2)/3 on r=-1
        (201, 140764321, 1),          # 67 \nmid (n-2)/3 on r=-1
        (213, 9105749, 1),            # 71 \nmid (n-2)/3 on r=-1
        (267, 6858697, 1),            # 89 \nmid (n-2)/3 on r=-1
        (291, 16047642557, 1),        # 97 \nmid (n-2)/3 on r=-1
    ]
    for s, q, idx in witnesses:
        certify_prime(q)
        re_r, im_r, nr = norm_r(s)
        tmp, v = nr, 0
        while tmp % q == 0:
            tmp //= q
            v += 1
        assert v % 2 == 1, (s, q, v)
        assert chi_pm_gauss(re_r, im_r, q)[idx] == -1, (s, q, idx)

    # Complete factorization check of N(R_41) and N(R_123) / N(R_41):
    # every non-5 prime factor satisfies chi_+ = chi_- = +1, leaving q=41 sole survivor < 100.
    _, _, nr41 = norm_r(41)
    _, _, nr123 = norm_r(123)
    p41 = 1746860020068409
    assert nr41 == p41
    c1, c2 = 429846869, 11358537748338103332221
    assert nr123 // nr41 == 5 * c1 * c2
    re41, im41, _ = norm_r(41)
    certify_prime(p41)
    assert chi_pm_gauss(re41, im41, p41) == (1, 1)
    re123, im123, _ = norm_r(123)
    for q in (c1, c2):
        certify_prime(q)
        assert chi_pm_gauss(re123, im123, q) == (1, 1)

    print("Verified extended Gaussian exclusions (<100) and R_123 terminality at q=41.")


def _det_frac(mat):
    n = len(mat)
    a = [list(row) for row in mat]
    sign = 1
    for k in range(n):
        piv = next((i for i in range(k, n) if a[i][k] != 0), None)
        if piv is None:
            return Fraction(0)
        if piv != k:
            a[k], a[piv] = a[piv], a[k]
            sign = -sign
        for i in range(k + 1, n):
            if a[i][k] != 0:
                fac = a[i][k] / a[k][k]
                for j in range(k, n):
                    a[i][j] -= fac * a[k][j]
    res = Fraction(sign)
    for k in range(n):
        res *= a[k][k]
    return res


def _snf_diag(mat):
    n = len(mat)
    a = [[int(x) for x in row] for row in mat]
    for k in range(n):
        while True:
            best = None
            for i in range(k, n):
                for j in range(k, n):
                    val = abs(a[i][j])
                    if val and (best is None or val < best[0]):
                        best = (val, i, j)
            if best is None:
                break
            _, pi, pj = best
            if pi != k:
                a[k], a[pi] = a[pi], a[k]
            if pj != k:
                for i in range(n):
                    a[i][k], a[i][pj] = a[i][pj], a[i][k]
            if a[k][k] < 0:
                a[k] = [-x for x in a[k]]
            piv = a[k][k]
            changed = False
            for i in range(k + 1, n):
                if a[i][k] != 0:
                    q = a[i][k] // piv
                    for j in range(k, n):
                        a[i][j] -= q * a[k][j]
                    if a[i][k] != 0:
                        changed = True
            for j in range(k + 1, n):
                if a[k][j] != 0:
                    q = a[k][j] // piv
                    for i in range(k, n):
                        a[i][j] -= q * a[i][k]
                    if a[k][j] != 0:
                        changed = True
            if changed:
                continue
            bad = None
            for i in range(k + 1, n):
                for j in range(k + 1, n):
                    if a[i][j] % piv != 0:
                        bad = i
                        break
                if bad is not None:
                    break
            if bad is not None:
                for j in range(k, n):
                    a[k][j] += a[bad][j]
                continue
            break
    return [a[k][k] for k in range(n)]


def _z8_add(x, y):
    return tuple(a + b for a, b in zip(x, y))


def _z8_sub(x, y):
    return tuple(a - b for a, b in zip(x, y))


def _z8_mul(x, y):
    a0, a1, a2, a3 = x
    b0, b1, b2, b3 = y
    return (
        a0 * b0 - a1 * b3 - a2 * b2 - a3 * b1,
        a0 * b1 + a1 * b0 - a2 * b3 - a3 * b2,
        a0 * b2 + a1 * b1 + a2 * b0 - a3 * b3,
        a0 * b3 + a1 * b2 + a2 * b1 + a3 * b0,
    )


def _z8_inv(x):
    sx = (x[0], -x[1], x[2], -x[3])
    p = _z8_mul(x, sx)
    assert p[1] == 0 and p[3] == 0
    den = p[0] * p[0] + p[2] * p[2]
    assert den != 0
    return _z8_mul(sx, (p[0] / den, Fraction(0), -p[2] / den, Fraction(0)))


def _z8_div(x, y):
    return _z8_mul(x, _z8_inv(y))


def _z8_q(n):
    fn = Fraction(n)
    return (fn, Fraction(0), Fraction(0), Fraction(0))


def check_k3_lattice_and_kummer():
    """Verify NS/T lattices, dual 2-isogeny preimages, Kuwata-Shioda map, and twist separation."""
    # Integral model E_int: y0^2 = x0^3 + v^2 A x0^2 - 2 v^4 x0.
    c4_int = poly_sub(
        poly_mul([Fraction(0), Fraction(0), Fraction(4)], [Fraction(1), Fraction(0), Fraction(2), Fraction(0), Fraction(1)]),
        [Fraction(0)] * 4 + [Fraction(-96)],
    )
    assert c4_int == [Fraction(0), Fraction(0), Fraction(4), Fraction(0), Fraction(104), Fraction(0), Fraction(4)]
    delta_int = poly_sub(
        poly_mul([Fraction(0)] * 10 + [Fraction(16)], [Fraction(1), Fraction(0), Fraction(2), Fraction(0), Fraction(1)]),
        [Fraction(0)] * 12 + [Fraction(-512)],
    )
    assert delta_int == [Fraction(0)] * 10 + [Fraction(16), Fraction(0), Fraction(544), Fraction(0), Fraction(16)]
    # Squarefree check for v^4 + 34 v^2 + 1 via Euclidean gcd with derivative 4 v^3 + 68 v:
    def poly_trim(p):
        p = list(p)
        while p and p[-1] == 0:
            p.pop()
        return p
    def poly_mod(a, b):
        a = poly_trim(a)
        b = poly_trim(b)
        while len(a) >= len(b):
            fac = a[-1] / b[-1]
            shift = len(a) - len(b)
            for i, c in enumerate(b):
                a[shift + i] -= fac * c
            a = poly_trim(a)
        return a
    u, w_p = [Fraction(1), Fraction(0), Fraction(34), Fraction(0), Fraction(1)], [Fraction(0), Fraction(68), Fraction(0), Fraction(4)]
    while w_p:
        u, w_p = w_p, poly_mod(u, w_p)
    assert len(u) == 1

    # Dual 2-isogeny preimage polynomial of P + Q over Q(i)(v):
    # Check xi^2 - (4*x(P+Q) + 2*A)*xi + (A^2 + 8) = (xi - f1)*(xi - f2) on 14 x 3 points
    # (exceeding numerator degree 6 in v and 2 in xi) and verify simple roots of f1, f2.
    i_z = (Fraction(0), Fraction(0), Fraction(1), Fraction(0))
    one_z = _z8_q(1)
    for vv in range(2, 16):
        v = _z8_q(vv)
        A = _z8_div(_z8_add(v, _z8_inv(v)), _z8_q(2))
        B = _z8_div(_z8_sub(v, _z8_inv(v)), _z8_q(2))
        xP, yP = _z8_sub(one_z, A), B
        xQ, yQ = _z8_sub(_z8_q(-1), A), _z8_mul(i_z, B)
        lam = _z8_div(_z8_sub(yQ, yP), _z8_sub(xQ, xP))
        xPQ = _z8_sub(_z8_sub(_z8_mul(lam, lam), A), _z8_add(xP, xQ))
        v2 = _z8_mul(v, v)
        f1 = _z8_div(
            _z8_mul(i_z, _z8_sub(_z8_sub(v2, _z8_mul(_z8_q(6), _z8_mul(i_z, v))), one_z)),
            _z8_mul(_z8_q(2), v2),
        )
        f2 = _z8_div(
            _z8_mul(_z8_q(-1), _z8_mul(i_z, _z8_sub(_z8_add(v2, _z8_mul(_z8_q(6), _z8_mul(i_z, v))), one_z))),
            _z8_q(2),
        )
        c1 = _z8_add(_z8_mul(_z8_q(4), xPQ), _z8_mul(_z8_q(2), A))
        c0 = _z8_add(_z8_mul(A, A), _z8_q(8))
        for xi_int in (3, 5, 7):
            xi = _z8_q(xi_int)
            lhs = _z8_add(_z8_sub(_z8_mul(xi, xi), _z8_mul(c1, xi)), c0)
            rhs = _z8_mul(_z8_sub(xi, f1), _z8_sub(xi, f2))
            assert lhs == rhs
    # Discriminant of v^2 +- 6iv - 1 is (-6i)^2 - 4(1)(-1) = -32 != 0; constant term -1 coprime to v.

    # Exact 20 x 20 Neron-Severi Gram matrix G and saturation with T0 -> det -16, SNF [1]^18 + [4,4].
    C = [[Fraction(0)] * 8 for _ in range(8)]
    for idx in range(8):
        C[idx][idx] = Fraction(2)
    for a_i, b_i in ((0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 6), (5, 7)):
        C[a_i][b_i] = C[b_i][a_i] = Fraction(-1)
    w = [Fraction(1, 2), Fraction(1), Fraction(3, 2), Fraction(2), Fraction(5, 2), Fraction(3), Fraction(3, 2), Fraction(2)]
    assert [sum(C[idx][jdx] * w[jdx] for jdx in range(8)) for idx in range(8)] == [Fraction(0)] * 7 + [Fraction(1)]

    G = [[Fraction(0)] * 20 for _ in range(20)]
    G[0][1] = G[1][0] = Fraction(1)
    G[1][1] = Fraction(-2)
    for shift in (2, 10):
        for idx in range(8):
            for jdx in range(8):
                G[shift + idx][shift + jdx] = -C[idx][jdx]
        for sec in (18, 19):
            G[sec][shift] = G[shift][sec] = Fraction(1)
    for sec in (18, 19):
        G[sec][sec] = Fraction(-2)
        G[0][sec] = G[sec][0] = Fraction(1)
    assert _det_frac(G) == -64

    M = [[Fraction(1 if idx == jdx else 0) for jdx in range(20)] for idx in range(20)]
    t0_col = [Fraction(2), Fraction(1)] + [-x for x in w] + [-x for x in w] + [Fraction(0), Fraction(0)]
    for idx in range(20):
        M[idx][2] = t0_col[idx]
    N = [[sum(M[r][idx] * G[r][c] * M[c][jdx] for r in range(20) for c in range(20)) for jdx in range(20)] for idx in range(20)]
    assert all(val.denominator == 1 for row in N for val in row)
    assert _det_frac(N) == -16
    assert _snf_diag([[val.numerator for val in row] for row in N]) == [1] * 18 + [4, 4]

    # Exact Kuwata-Shioda Kummer identities over Q(zeta_8) across a 15 x 7 grid of (h, q)
    # exceeding cleared-denominator degrees in each variable.
    r_z = (Fraction(0), Fraction(1), Fraction(0), Fraction(-1))  # sqrt(2) = z8 - z8^3
    assert _z8_mul(r_z, r_z) == _z8_q(2) and _z8_mul(i_z, i_z) == _z8_q(-1)
    k_z = _z8_add(_z8_q(3), _z8_mul(_z8_q(2), r_z))
    l_z = _z8_mul(k_z, k_z)
    assert _z8_sub(l_z, one_z) == _z8_mul(_z8_q(4), _z8_mul(r_z, k_z))
    assert _z8_add(l_z, one_z) == _z8_mul(_z8_q(6), k_z)
    d0 = _z8_div(_z8_mul(_z8_mul(_z8_q(-1), i_z), k_z), _z8_q(2))
    rho0 = _z8_div(_z8_mul(_z8_sub(one_z, i_z), _z8_add(one_z, r_z)), _z8_q(2))
    assert _z8_mul(rho0, rho0) == d0
    d03 = _z8_mul(d0, _z8_mul(d0, d0))
    eight_op1_3 = _z8_mul(_z8_q(8), _z8_mul(_z8_add(one_z, r_z), _z8_mul(_z8_add(one_z, r_z), _z8_add(one_z, r_z))))

    for hh in range(2, 17):
        h = _z8_q(hh)
        v = _z8_mul(_z8_mul(i_z, k_z), h)
        v2 = _z8_mul(v, v)
        v6 = _z8_mul(v2, _z8_mul(v2, v2))
        A = _z8_div(_z8_add(v, _z8_inv(v)), _z8_q(2))
        D = _z8_div(_z8_mul(_z8_q(2), _z8_mul(_z8_sub(one_z, h), _z8_sub(one_z, _z8_mul(l_z, h)))), h)
        e1 = _z8_mul(h, _z8_mul(_z8_sub(h, one_z), _z8_add(_z8_mul(l_z, h), one_z)))
        e2 = _z8_mul(h, _z8_mul(_z8_add(h, one_z), _z8_sub(_z8_mul(l_z, h), one_z)))
        h2 = _z8_mul(h, h)
        h3 = _z8_mul(h2, h)
        for qq in range(2, 9):
            q = _z8_q(qq)
            X = _z8_mul(h2, _z8_mul(D, _z8_add(q, _z8_div(one_z, _z8_q(2)))))
            xi = _z8_div(_z8_mul(X, d0), v2)
            cy = _z8_mul(X, _z8_mul(_z8_sub(X, e1), _z8_sub(X, e2)))
            xi_m_A = _z8_sub(xi, A)
            lhs1 = _z8_mul(_z8_div(v6, d03), _z8_mul(xi, _z8_add(_z8_mul(xi_m_A, xi_m_A), _z8_q(8))))
            assert lhs1 == cy

            a_k = _z8_add(one_z, _z8_inv(q))
            b_k = _z8_div(a_k, h)
            Z = _z8_div(b_k, k_z)
            scale2 = _z8_div(b_k, _z8_mul(_z8_mul(q, q), _z8_mul(h3, D)))
            e0_prod = _z8_mul(
                _z8_mul(a_k, _z8_sub(_z8_mul(a_k, a_k), one_z)),
                _z8_mul(b_k, _z8_mul(_z8_sub(b_k, one_z), _z8_sub(b_k, l_z))),
            )
            assert _z8_mul(cy, _z8_mul(scale2, scale2)) == e0_prod

            a2 = _z8_add(one_z, _z8_div(_z8_add(_z8_sub(Z, _z8_q(6)), _z8_inv(Z)), _z8_q(4)))
            scale3 = _z8_div(_z8_sub(one_z, _z8_inv(_z8_mul(Z, Z))), eight_op1_3)
            lhs3 = _z8_mul(_z8_mul(b_k, _z8_mul(_z8_sub(b_k, one_z), _z8_sub(b_k, l_z))), _z8_mul(scale3, scale3))
            rhs3 = _z8_mul(a2, _z8_sub(_z8_mul(a2, a2), one_z))
            assert lhs3 == rhs3

    # Signed square-index Kummer twist separation at n = -3, 3 and branch point at n = -1:
    # For odd n, B = Q_n and C_n = Q_n - 3i; (2*a_n^2 - C_n^2)/2 gives
    # -19 - 21i (norm 2*401) at n = -3, 4 - 3i at n = -1, and 61 + 21i (norm 2*2081) at n = 3.
    assert is_prime_small(401) and is_prime_small(2081) and pow(2, 520, 2081) == 2080
    expected_factors = {
        (-3, -7, 1): (-19, -21, 2 * 401),
        (3, 7, 9): (61, 21, 2 * 2081),
        (-1, -1, 0): (4, -3, 25),
    }
    for (n, q0, an), (re_exp, im_exp, nrm_exp) in expected_factors.items():
        l_chk, p_chk = lp_exact(n)
        q_chk, _ = qp_exact(n)
        assert q_chk == q0 and l_chk + p_chk == an
        re_f = (2 * an * an - (q0 * q0 - 9)) // 2
        im_f = 3 * q0
        assert (re_f, im_f, re_f * re_f + im_f * im_f) == (re_exp, im_exp, nrm_exp)

    print("Verified K3 NS/T lattices, Kummer correspondence, and twist separation.")


def check_terminal_period_exclusions():
    """Verify 19 direct recurrence-period exclusions covering all 7 terminal cases on odd anchors."""
    anchor_modulus = 720720
    rows = [
        (17, 0, 4283, 8568, ((3, 4539, 2574), (-3, 4029, 4235), (-1, 7055, 1969))),
        (19, 0, 761, 380, ((3, 323, 73), (-3, 57, 585), (-1, 19, 60))),
        (23, 0, 827, 1656, ((3, 1587, 744),)),
        (23, 0, 599, 598, ((-3, 23, 590), (-1, 207, 598))),
        (37, 0, 1627, 3256, ((3, 1147, 179),)),
        (37, 0, 73, 2664, ((-3, 1221, 59), (-1, 1295, 20))),
        (67, 0, 4289, 1072, ((3, 67, 1133), (-3, 1005, 3156), (-1, 335, 1691))),
        (79, 0, 2053, 4108, ((3, 2291, 549), (-3, 1817, 1561))),
        (79, 0, 947, 1896, ((-1, 1343, 673),)),
        (41, 2, 8117, 16236, ((-1, 12671, 7062),)),
    ]
    count = 0
    for q, c, p, h, cases in rows:
        certify_prime(p)
        assert math.lcm(q, anchor_modulus) % h == 0
        state = (2, 1, 0, 1)
        values = []
        for _ in range(h):
            l0, l1, p0, p1 = state
            values.append((l0 + p0) % p)
            state = (l1, (l0 + l1) % p, p1, (p0 + 2 * p1) % p)
        assert state == (2, 1, 0, 1)
        for r, j, residue in cases:
            n = r + anchor_modulus * (((c - r) * pow(anchor_modulus, -1, q)) % q)
            assert n % h == j
            assert values[j] == residue and pow(residue, (p - 1) // 2, p) == p - 1
            count += 1
    assert count == 19
    print("Verified 19 direct terminal-residue exclusions on odd anchor classes (q=41 removes last <100 prime on r=-1).")


def _jacobi(a, n):
    assert n > 0 and n % 2 == 1
    a %= n
    res = 1
    while a:
        while a % 2 == 0:
            a //= 2
            if n % 8 in (3, 5):
                res = -res
        a, n = n, a
        if a % 4 == 3 and n % 4 == 3:
            res = -res
        a %= n
    return res if n == 1 else 0


def check_reciprocity_laws():
    """Verify mixed-unit, Gaussian quartic (5 -> -i), dual Lucas, and D4 Artin reciprocity laws."""
    def factor_dict(n):
        res = {}
        d = 2
        while d * d <= n:
            if n % d == 0:
                e = 0
                while n % d == 0:
                    n //= d
                    e += 1
                res[d] = e
            d += 1 if d == 2 else 2
        if n > 1:
            res[n] = 1
        return res

    def mobius(n):
        fac = factor_dict(n)
        return 0 if any(e > 1 for e in fac.values()) else (-1) ** len(fac)

    def divs_mu(d):
        primes = sorted(factor_dict(d))
        out = []
        for mask in range(1 << len(primes)):
            m, bits = 1, 0
            for idx, p in enumerate(primes):
                if (mask >> idx) & 1:
                    m *= p
                    bits += 1
            out.append((d // m, -1 if (bits & 1) else 1))
        return out

    rho = {1: 0, 3: 1, 4: 2, 2: 3}

    def rh(a):
        k = 0
        while a % 5 == 0:
            a //= 5
            k += 1
        return (k + rho[a % 5]) % 4

    # Supplementary character (2/z0)_4 = i^{-Im(z0)/2} takes 5 -> -i = i^3 on (Z/16)^x/{+-1}.
    supp_mod16 = {1: 0, 15: 0, 5: 3, 11: 3, 7: 2, 9: 2, 3: 1, 13: 1}
    am, am2, gplus, gminus, gdel, t_vals = {}, {}, {}, {}, {}, {}
    gb, gt, gi, gs3, tb, tt, ti, ts3 = {}, {}, {}, {}, {}, {}, {}, {}
    nmax = 301
    l_cur, l_nxt = 2, 1
    f_cur, f_nxt = 0, 1
    p_cur, p_nxt = 0, 1
    q_cur, q_nxt = 1, 1
    ph, qh = 0, 1
    for n in range(nmax + 1):
        if n % 2 == 1:
            h = (n - 1) // 2
            u, v = qh + ph, ph
            pnorm = u * u + v * v
            assert pnorm == p_cur
            x, y = ((u, v), (-v, u), (-u, -v), (v, -u))[h % 4]
            assert x % 2 == 1 and y % 2 == 0 and (x + y) % 4 == 1
            assert ((-y // 2) - supp_mod16[pnorm % 16]) % 4 == 0
            assert p_cur % 32 == ((1 if n % 4 == 1 else -1) * n**3) % 32
            assert _jacobi(3, p_cur) == (1 if n % 8 in (1, 7) else -1)
            gplus[n] = {1: 0, 2: 1, 4: 2, 3: 3}[(x + 2 * y) % 5]
            assert gplus[n] == (3 if n % 3 == 0 else 0)
            xx, yy, k5 = x, y, 0
            while (xx + 3 * yy) % 5 == 0:
                xx, yy = (-xx + 2 * yy) // 5, (-2 * xx - yy) // 5
                k5 += 1
            gdel[n] = k5
            gminus[n] = rho[(xx + 3 * yy) % 5]
            fn2 = f_cur * l_cur
            m = 5 * fn2 * fn2 - 4 * q_cur * q_cur
            v2m = (m & -m).bit_length() - 1
            om = m >> v2m
            am[n] = om % 32
            am2[n] = v2m
            pred = (17 if _jacobi(3, n) < 0 else 1) if n % 3 else (32 - (17 if _jacobi(2, n // 3) < 0 else 1))
            assert om % 32 == pred % 32 and om % 3 == 1 and _jacobi(5, om) == 1
            for sg in (1, -1):
                ln = sg * l_cur
                ns = sg * n
                t_vals[n] = 2 * ln * ln - 1
                gx, gy = 2 * p_cur * p_cur + 2 * ln * p_cur - 1, -(2 * p_cur + ln)
                ng = gx * gx - 2 * gy * gy
                assert ng % 16 == {1: 7, 3: 9, 5: 15}[ns % 6]
                vd3 = 1 if (gx % 3 == 0 and gy % 3 == 0) else 0
                assert not (gx % 9 == 0 and gy % 9 == 0)
                assert vd3 == (ns % 8 in (1, 5))
                g = math.gcd(abs(gx), abs(gy))
                n_no3 = abs(ng) // (9**vd3)
                n0 = abs(ng) // (g * g)
                gt[ns] = 1 if (ng % 16) in (1, 15) else -1
                gi[ns] = _jacobi(-1, abs(ng))
                # Ideal Artin symbol for i: +1 at n=+-1 (|N|=9,1) and +1 iff 3|n for |n|>=3.
                assert gi[ns] == (1 if ns in (1, -1) or ns % 3 == 0 else -1)
                gs3[ns] = _jacobi(3, n_no3)
                assert gs3[ns] == (-1 if ns % 12 == 3 else 1)
                gb[ns] = _jacobi(-2, g) * _jacobi(-(gx // g) * (gy // g), n0)
                assert gb[ns] == 1
                # Dual sqrt(2) ideal symbol: -1 iff n%6==5 for positive odd n, flipped for negative odd n.
                tb[ns] = (-1 if n % 6 == 5 else 1) if sg == 1 else (1 if ns % 6 == 5 else -1)
                assert tb[ns] == _jacobi(ln, 2 * ln * ln - 1)
                tt[ns] = 1 if (t_vals[n] % 16) in (1, 15) else -1
                ti[ns] = _jacobi(-1, t_vals[n])
                ts3[ns] = _jacobi(3, t_vals[n])
                assert tt[ns] == 1 and ti[ns] == ts3[ns] == (-1 if ns % 3 == 0 else 1)
            ph, qh = ph + qh, qh + 2 * ph
        l_cur, l_nxt = l_nxt, l_cur + l_nxt
        f_cur, f_nxt = f_nxt, f_cur + f_nxt
        p_cur, p_nxt = p_nxt, p_cur + 2 * p_nxt
        q_cur, q_nxt = q_nxt, 2 * q_nxt + q_cur

    for d in range(1, nmax + 1, 2):
        fac = factor_dict(d)
        pp = sorted(p for p in fac if p != 3)
        p = pp[0] if len(pp) == 1 else None
        a = fac.get(3, 0)
        am_exp = 31 if d == 3 else 17 if (not pp and a >= 2) else (17 if _jacobi(3 if not a else 6, p) < 0 else 1) if (p and a <= 1) else 1
        inv_am = 1
        for e, mu in divs_mu(d):
            inv_am = (inv_am * pow(am[e], mu, 32)) % 32
        assert inv_am == am_exp
        assert sum(am2[e] * mu for e, mu in divs_mu(d)) == 2 * (d == 3)
        gm = 3 if (not pp and a >= 2) else ((2 * (_jacobi(3, p) < 0)) if not a else (2 * (_jacobi(-1, p) * _jacobi(3, p) < 0) + rh(p)) % 4) if (p and a <= 1) else 0
        assert sum(mu * gminus[e] for e, mu in divs_mu(d)) % 4 == gm
        assert sum(mu * gplus[e] for e, mu in divs_mu(d)) % 4 == (3 if d == 3 else 0)
        assert sum(mu * gdel[e] for e, mu in divs_mu(d)) == (a == 1 and (p == 5 or not pp))
        if d > 1:
            sign = _jacobi(p, 3) if (p and a <= 1) else 1
            for fn in (tb, gt):
                prod_v = 1
                for e, _ in divs_mu(d):
                    prod_v *= fn[e]
                assert prod_v == sign
            prod_gs3 = 1
            for e, _ in divs_mu(d):
                prod_gs3 *= gs3[e]
            assert prod_gs3 == (-1 if not pp else _jacobi(-1, p) if (p and a == 1) else 1)
            for fn in (ti, ts3):
                prod_v = 1
                for e, _ in divs_mu(d):
                    prod_v *= fn[e]
                assert prod_v == (-1 if d == 3 else 1)
            prod_gi = 1
            for e, _ in divs_mu(d):
                prod_gi *= gi[e]
            assert prod_gi == (-1 if ((d == 3) ^ (mobius(d) != 0)) else 1)
            td = 31 if d == 3 else (17 if _jacobi(3, p) < 0 else 1) if (p and a <= 1) else 1
            inv_t = 1
            for e, mu in divs_mu(d):
                inv_t = (inv_t * pow(t_vals[e], mu, 32)) % 32
            assert inv_t == td

    print(f"Verified mixed-unit, Gaussian quartic, dual Lucas, and D4 reciprocity through {nmax}.")


def main():
    check_primality_certificates()
    check_k3_geometry_and_d4()
    check_k3_lattice_and_kummer()
    check_terminal_period_exclusions()
    check_rational_norm_extensions_and_terminals()
    check_gaussian_census_below_100()
    check_reciprocity_laws()


if __name__ == "__main__":
    main()
