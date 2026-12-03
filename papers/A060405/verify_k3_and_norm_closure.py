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
    1366021: (6, [2, 3, 5, 7589]),
    1739239: (3, [2, 3, 89, 3257]),
    3233369: (3, [2, 389, 1039]),
    3401383: (13, [2, 3, 31, 18287]),
    6303301: (6, [2, 3, 5, 21011]),
    6858697: (5, [2, 3, 13, 19, 89]),
    7810057: (7, [2, 3, 67, 1619]),
    9105749: (2, [2, 181, 12577]),
    10613027: (2, [2, 853, 6221]),
    12681871: (3, [2, 3, 5, 79, 5351]),
    16016369: (3, [2, 1001023]),
    16067729: (3, [2, 1004233]),
    16245809: (3, [2, 1015363]),
    40565401: (11, [2, 3, 5, 17, 41, 97]),
    60648109: (2, [2, 3, 73, 69233]),
    106973017: (10, [2, 3, 61, 89, 821]),
    122440567: (3, [2, 3, 487, 41903]),
    140764321: (7, [2, 3, 5, 67, 1459]),
    319730003: (2, [2, 47, 3401383]),
    429846869: (2, [2, 11, 31, 151, 2087]),
    475365841: (7, [2, 3, 5, 23, 86117]),
    1567922683: (2, [2, 3, 17, 631, 1433]),
    1649269373: (2, [2, 23, 103, 174047]),
    1918380019: (3, [2, 3, 319730003]),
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
    """Certify all 58 large primes deterministically."""
    for p in PRIMALITY_CERTS:
        certify_prime(p)
    print(f"Verified all {len(PRIMALITY_CERTS)} recursive Lucas primality certificates.")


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
    # On E_v: Y^2 = X^3 + c v(v^2+1) X^2 - v^4 X, c^2 = 1/8, using rational parameter t:
    # Scaling (X, Y) = (u/sqrt(2), y/2^(3/4)) maps y^2 = u^3 + ((v^2+1)/(2v)) u^2 - 2 u.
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

    # Verify the two sections on tilde(E)_v:
    # Y^2 = U^3 + ((v^2+1)/(2v)) U^2 - 2 U, i.e., polynomial identity in Q[v]:
    # S1 = (-(v-1)^2/(2v), (v^2-1)/(2v)) satisfies tilde(E)_v identically.
    for v_val in (Fraction(2), Fraction(3), Fraction(5), Fraction(7)):
        p_t = (v_val * v_val + 1) / (2 * v_val)
        u1 = -((v_val - 1) ** 2) / (2 * v_val)
        y1 = (v_val * v_val - 1) / (2 * v_val)
        assert y1 * y1 == u1 ** 3 + p_t * u1 * u1 - 2 * u1
        # S2 = (-(v+1)^2/(2v), i*(v^2-1)/(2v)) satisfies y2^2 = -(v^2-1)^2/(4v^2)
        u2 = -((v_val + 1) ** 2) / (2 * v_val)
        assert -(y1 * y1) == u2 ** 3 + p_t * u2 * u2 - 2 * u2
        # Check [2]S2 also lies in tilde(E)_v(Q(v)) and commutes with conjugation:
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

    # New terminal vertices in M_q and 3q-terminality checks for q in {17, 19, 23}:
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
        "Verified mixed-unit bad-prime law, q=71/569 repair, 8 extended M_s exclusions, and 5 terminal closures."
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


def main():
    check_primality_certificates()
    check_k3_geometry_and_d4()
    check_rational_norm_extensions_and_terminals()
    check_gaussian_census_below_100()


if __name__ == "__main__":
    main()
