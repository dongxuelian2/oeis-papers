"""Regenerate the spectral table with SageMath real intervals."""
from sage.all import ZZ, QQ, RealIntervalField, euler_gamma, pi, prime_range
from math import gcd
from functools import lru_cache
from pathlib import Path

R = RealIntervalField(128)
GAMMA = R(euler_gamma) + (2*R(pi)).log()

def log(z):
    return R(z).log()

def entropy(x):
    return R(0) if x == 0 else x*log(x)

def J(l,h,L,H):
    assert l <= h <= L <= H
    return entropy(H-l)+entropy(L-h)-entropy(H-h)-entropy(L-l)

def head(B):
    # The head uses the same mark on every piece.
    C = R(0)
    D = R(0)
    for i,(l,h,a) in enumerate(B):
        C += a*a*(entropy(h)-entropy(l)-entropy(h-l)-GAMMA*(h-l))/2
        for L,H,b in B[:i]:
            C -= a*b*J(l,h,L,H)/2
        for L,H,b in B:
            D += a*b*J(-h,-l,L,H)/4
    return C+D

@lru_cache(None)
def psi(N):
    if N > 150000:
        return log(N)+2
    t = R(0)
    for p in prime_range(N+1):
        q = p
        while q <= N:
            t += log(p)/q
            q *= p
    return t

def bound(n,jmax,eta):
    assert n % 2 == 0 and jmax >= 3 and jmax % 2 == 1
    assert ZZ(n).prime_divisors() != [2]
    assert 0 < eta < 1-QQ(2)/n
    X = 2*eta/(1-eta**2)
    b1 = 1-QQ(2)/n
    s = (b1-eta)/4-log(1-eta**2)/(4*X)
    m = (jmax-1)//2
    div = sum(log(p)/(p-1) for p in ZZ(n).prime_divisors())
    disc = log(n)-div
    p_sum = psi((jmax+1)*n//2)+psi(ZZ(((1+eta)*n/2).floor()))
    # Use 2S <= beta_1 X/2.
    V = log(n)*b1*X/2
    for k in range(1,n//2):
        if gcd(k,n)>1:
            continue
        beta = 1-QQ(2*k)/n
        s -= beta**2/(8*(jmax+1)*X)
        hi = 1/(1-beta)
        lo = 1/(1+beta)
        if k==1:
            B = [(1/(1-eta),hi,1),(1/(1+eta),1/(1-eta),2),(lo,1/(1+eta),1)]
        else:
            B = [(lo,hi,1)]
        rt = beta/2
        rt_l = beta*log(m+1)/2
        r1 = sum((h-l)*a for l,h,a in B)+rt
        r2 = sum((h-l)*a*a for l,h,a in B)+rt
        Rb = rt_l + r1*QQ(k)/n
        K = r1*log(2)/2 + rt_l*(log(4*n)+div)
        Q = disc*r2/2+p_sum*r1/2
        tail = rt*(1+log(QQ(m)/beta))
        cross = (1+log(2*hi))/2
        cd = head(B)+tail+2*cross+log(2)/4
        V += (log(n)+3*log(2))*Rb+K+Q+cd/2
    return s,V/X

# n, last odd index, eta in millionths
rows = [
 (12,9,520000),(12,15,420000),(12,29,330000),(12,51,260000),
 (12,99,200000),(12,199,130000),(12,399,80000),
 (30,13,440000),(30,29,350000),(30,59,280000),(30,99,220000),
 (30,199,180000),(30,399,145000),(30,799,110000),(30,1499,80000),
 (30,2999,56000),(30,5999,37000),(30,9999,23000),
 (42,999,100000),(42,1999,70000),(42,4999,43000),(42,9999,28000),
 (60,4999,47000),(60,11999,31000),(60,29999,19000),
 (90,9999,40000),(90,19999,26000),(90,49999,16000),
 (210,39999,29000),(210,99999,19000),(210,249999,12000),
 (210,499999,7800),(420,399999,14000),(420,999999,8800),
 (420,2499999,5600),(840,3999999,6700),(840,9999999,4000),
 (1260,9999999,5100),(1260,29999999,2900),
 (2310,49999999,3000),(2310,149999999,1700),
 (4620,249999999,2000),(4620,749999999,1000),
]
def generate():
    result = []
    for n,j,z in rows:
        s,v = bound(n,j,QQ(z)/1000000)
        # Downward rounding of the slope and upward rounding of the cost.
        a = ZZ((s*10**9).lower().floor())
        c = ZZ(v.upper().ceil())
        assert s > QQ(a)/10**9 and v < c
        result.append(f'{n} {j} {z} {a} {c}')
    return '\n'.join(result)+'\n'

if __name__ == '__main__':
    table = generate()
    print(table,end='')
    path = Path('profiles.txt')
    if path.exists():
        assert path.read_text(encoding='ascii') == table
    else:
        path.write_text(table,encoding='ascii')
