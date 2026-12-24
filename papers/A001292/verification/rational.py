"""Check profiles.txt independently with integers and fractions only.

SageMath is unnecessary for this check. All assignments called 'upper'
or 'lower' are one-sided bounds, also when the logarithm is negative.
"""
from fractions import Fraction as F
from math import gcd
from pathlib import Path
from functools import lru_cache
from loginterval import D, check, ceiling, lower, upper

def atan(m,h):
    return sum(F((-1)**j,(2*j+1)*m**(2*j+1)) for j in range(h))
# Machin's formula and the alternating series criterion.
pi0=16*atan(5,20)-4*atan(239,9)
# The trapezoid rule for 1/x gives gamma > H_n - log n - 1/(2n).
n0=100000
gamma0=F(sum(D//j for j in range(1,n0+1)),D)-upper(n0)-F(1,2*n0)
G=gamma0+lower(2*pi0)
check(G>F(2415092731,10**9))

sieve=bytearray(150001)
primes=[]
for i in range(2,len(sieve)):
    if sieve[i]:continue
    primes.append(i)
    for j in range(i*i,len(sieve),i):sieve[j]=1

@lru_cache(None)
def psi(t):
    if t>150000:return upper(t)+2
    ans=0
    for p in primes:
        if p>t:break
        q=p
        while q<=t:
            ans+=ceiling(D*upper(p)/q)
            q*=p
    return F(ans,D)

def F0(x,up):
    if x==0:return F(0)
    check(x>0)
    return x*(upper(x) if up else lower(x))

def pair(l,h,L,H,up):
    check(l<=h<=L<=H)
    return F0(H-l,up)+F0(L-h,up)-F0(H-h,not up)-F0(L-l,not up)

def head(bands):
    # Bands are here ordered by increasing reciprocal frequency.
    v=F(0)
    for j,(l,h,a) in enumerate(bands):
        v+=F(a*a,2)*(F0(h,True)-F0(l,False)-F0(h-l,False)-G*(h-l))
        for L,H,b in bands[j+1:]:
            v-=F(a*b,2)*pair(l,h,L,H,False)
        for L,H,b in bands:
            v+=F(a*b,4)*pair(-h,-l,L,H,True)
    return v

def verify(n,J,z,s0,v0):
    eta=F(z,10**6)
    X=2*eta/(1-eta**2)
    m=(J-1)//2
    divs=[p for p in primes if p<=n and n%p==0]
    check(12<=n<=5000 and n%2==0 and len(divs)>1)
    beta1=F(n-2,n)
    check(0<eta<beta1 and J>=3 and J%2==1)
    s=(beta1-eta)/4-upper(1-eta**2)/(4*X)
    ln=upper(n)
    disc=ln-sum(lower(p)/(p-1) for p in divs)
    kp=upper(4*n)+sum(upper(p)/(p-1) for p in divs)
    ps=psi((J+1)*n//2)+psi(((1+eta)*n)//2)
    Vunits=ceiling(D*ln*beta1*X/2)
    for k in range(1,n//2):
        if gcd(k,n)!=1:continue
        beta=F(n-2*k,n)
        s-=beta*beta/(8*(J+1)*X)
        L=1/(1+beta)
        H=1/(1-beta)
        if k==1:
            l=1/(1+eta)
            h=1/(1-eta)
            bands=[(L,l,1),(l,h,2),(h,H,1)]
            r1=H-L+X+beta/2
            r2=H-L+3*X+beta/2
        else:
            bands=[(L,H,1)]
            r1=r2=H-L+beta/2
        T=beta*upper(m+1)/2
        Q=(disc*r2+ps*r1)/2
        fee=head(bands)+beta*(1+upper(m/beta))/2+1+upper(2*H)+upper(2)/4
        K=upper(2)*r1/2+T*kp
        B=T+r1*F(k,n)
        Vunits+=ceiling(D*(Q+fee/2+K+B*upper(n*8)))
    v=F(Vunits,D)/X
    check(s>F(s0,10**9) and v<v0 and s0>0)
    print(n,J,z,'verified')
    return s*10**9-s0,v0-v

def main():
    rows=[list(map(int,r.split())) for r in Path("profiles.txt").read_text().splitlines()]
    check(len(rows)==43 and all(len(r)==5 for r in rows))
    margins=[verify(*row) for row in rows]
    check(any(r[:3]==[840,9999999,4000] and r[3]>248800000 and r[4]<2700000 for r in rows))
    print("PASS rational",len(rows),min(int(a*10**8) for a,b in margins),
          min(int(b*10**8) for a,b in margins))
if __name__=="__main__":main()
