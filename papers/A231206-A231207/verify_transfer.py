from bisect import bisect_right
from collections import Counter
from fractions import Fraction
from itertools import accumulate
from math import gcd, sqrt, tau
from cmath import exp


def audit(a):
    R = len(a)
    S = [0, *accumulate(a)]
    D = [s-i*(i+1)//2 for i,s in enumerate(S)]
    C = [S[i]-x*(x+1)//2 for i,x in enumerate(a,1)]
    ends = [s for s in S[1:] if s <= R]
    A = [0, *accumulate(max(0,a[s-1]-s) for s in ends)]
    B = 1 + sum(y != x+1 for x,y in zip(a,a[1:]))
    used, mex = set(), 1
    for n,x in enumerate(a,1):
        used.add(x)
        while mex in used:
            mex += 1
        if n >= 2:
            d = n-mex+1
            assert D[n] <= A[bisect_right(ends,n)] + d*(d-1)//2
    for n in [*range(2,min(R,500)+1),R]:
        for delta in map(Fraction,('1','1/2','1/4','1/16')):
            r, bound = Fraction(n), 0
            while r >= 1:
                bound += D[int(r)]
                r /= 1+delta
            e = bisect_right(ends,n)
            assert A[e] <= bound + delta*n*e
    for m in (3,4,5,6,8,9,10,12,15,21,25,27,32,45,63,81,101):
        period = m if m%2 else 2*m
        tri = Counter((x*(x+1)//2)%m for x in range(period))
        sc, cc = Counter(s%m for s in S[1:]), Counter(c%m for c in C)
        for t in range(m):
            predicted = sum(cc[u]*tri[(t-u)%m] for u in range(m))
            assert abs(period*sc[t]-predicted) <= period*B
        if m%2:
            for h in range(m):
                G = sum(exp(1j*tau*h*x/m)*n for x,n in tri.items())/m
                assert abs(abs(G)-sqrt(gcd(h,m)/m)) < 1e-10
    print(f'{R} terms, {B} runs: amortized inequalities and residue-transfer checks passed')


def bounded_prefix(n, C):
    a, used = [2], {2}
    mex, remaining, j = 1, 1, 0
    while len(a) < n:
        x = mex
        if remaining == 1:
            x = len(a)+1+(j % (C+1))
            while x in used:
                x -= 1
            assert x >= mex and x not in used
        a.append(x)
        used.add(x)
        while mex in used:
            mex += 1
        remaining -= 1
        if remaining == 0:
            j += 1
            remaining = a[j]
    return a


def audit_recovery(a,C):
    S = [0,*accumulate(a)]
    T = lambda n:n*(n+1)//2
    ends = [s for s in S[1:] if s <= len(a)]
    excluded = {i for s in ends for i in range(s,s+C+1)}
    assert all(a[s-1]-s <= C for s in ends)
    for i in range(2,len(a)+1):
        if i not in excluded:
            assert S[i] == T(i)
    checks = 0
    for j in range(3,len(ends)+1):
        if j <= C+2 or any(t in excluded for t in (j,j-1,j-2)):
            continue
        n,m = S[j],S[j-1]
        d,e = a[n-1]-n,a[m-1]-m
        assert 0 <= d <= C and 0 <= e <= C
        assert S[n]-S[m] == j*(j*j+1)//2+d-e
        assert min(a[m:n]) >= m and max(a[m:n]) <= n+C
        block = [x for x in range(m, n) if x != m+e] + [n+d]
        assert a[m:n] == block
        checks += 1
    print(f'C={C}: {checks} exact block-sum identities checked')


def audit_congruences():
    # Compare the polynomial at the true exponent with positional evaluation.
    checks = singular = 0
    for p in (3, 5, 7, 11, 13, 17, 19, 23, 29, 31):
        for base in (2, 3, 5, 7, 10, 16):
            for width in (2, 5, 29):
                q = pow(base, width, p)
                if q == 0:
                    continue
                delta = q - 1
                for length in range(1, 2*p+1):
                    z = pow(q, length, p)
                    for shift in (0, 1, p+5):
                        m = length*(length-1)//2 + shift
                        for e in range(min(length, 7)):
                            acc = 0
                            for x in range(m, m+length):
                                if x != m+e:
                                    acc = (acc*q + x) % p
                            a = 1 + delta*(shift + pow(q, -e, p))
                            for f in range(7):
                                value = (acc*q + m+length+f) % p
                                if q == 1:
                                    u = length*m + length*(length+1)//2 - e + f
                                    assert (value - u) % p == 0
                                    singular += 1
                                    continue
                                b = q + delta*shift - delta**2*f
                                poly = (delta*(z-1)*length**2
                                        - delta*(z+1)*length + 2*(a*z-b))
                                assert (2*delta**2*value - poly) % p == 0
                                checks += 1
    print(f'{checks} block polynomial identities and {singular} q=1 sums checked')


if __name__ == '__main__':
    from verify import EXPECTED
    from verify_modular import synthetic
    audit_congruences()
    audit(EXPECTED)
    audit(synthetic(25000))
    audit([2,1,*range(3,25001)])
    for C in (1,2,5,10):
        audit_recovery(bounded_prefix(25000,C),C)
