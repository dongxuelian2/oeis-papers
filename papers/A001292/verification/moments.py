"""Bound the finite slope sums directly by their moments.

Tail moments on odd integers are enclosed using triangular relations
from the binomial series, integrated at two adjacent even endpoints.
Every operation is over integers or fractions.
"""
from fractions import Fraction as F
from math import comb, gcd
from pathlib import Path
from functools import lru_cache
from loginterval import lower, upper, check, ceiling

K=31
R=7

@lru_cache(None)
def moments(J):
    # For j = K+2, K+4, ..., J enclose sum j^(-2r) for 1 <= r <= R.
    # diff_r(j)=sum_{s>=r} b(r,s) j^(-2s) with b(r,r)=1.
    # Its sum telescopes and higher moments are eliminated first.
    def diff(r,a,b):
        return (F(1,a**(2*r-1))-F(1,b**(2*r-1)))/(2*(2*r-1))
    def coeff(r,s):
        return F(comb(2*s-1,2*(s-r)+1),2*r-1)
    j0=K+2
    ans={}
    # Integral bound for sum (j0/j)^(2R+2) on this progression.
    mass=1+F(j0,4*R+2)
    for r in range(R,0,-1):
        check(coeff(r,r)==1)
        rem=diff(r,j0-1,j0+1)-sum(coeff(r,s)/j0**(2*s) for s in range(r,R+1))
        check(rem>0)
        total=diff(r,K+1,J+1)
        lo=total-sum(coeff(r,s)*ans[s][1] for s in range(r+1,R+1))-rem*mass
        hi=total-sum(coeff(r,s)*ans[s][0] for s in range(r+1,R+1))
        check(lo<=hi and hi>=0)
        ans[r]=(max(0,lo),hi)
    # Bound the omitted terms in -log(1-beta^2/j^2) by the geometric series.
    error=mass/((R+1)*j0**(2*R+2)*(1-F(1,j0*j0)))
    return ans,error

@lru_cache(None)
def beginning(n,jmax):
    members=[n-2*k for k in range(1,n//2) if gcd(n,k)==1]
    lo=hi=0
    for t in members:
        for j in range(1,jmax+1,2):
            z=1-F(t*t,n*n*j*j)
            lo-=upper(z)
            hi-=lower(z)
    weights=[F(sum(t**(2*r) for t in members),r*n**(2*r)) for r in range(1,R+1)]
    return lo,hi,len(members),weights

def enclose(n,J,z,record,cost):
    lo,hi,count,weights=beginning(n,min(K,J))
    if J>K:
        table,error=moments(J)
        for r,w in enumerate(weights,1):
            lo+=table[r][0]*w
            hi+=table[r][1]*w
        hi+=error*count
    eta=F(z,10**6)
    b=F(n-2,n)
    X=2*eta/(1-eta*eta)
    lo=(lo-count*upper(2)+(b-eta)*X-upper(1-eta*eta))/(4*X)
    hi=(hi-count*lower(2)+(b-eta)*X-lower(1-eta*eta))/(4*X)
    check(0<F(record,10**9)<lo<=hi<b/4)
    check(hi-lo<F(1,10**12))
    return int(lo*10**12),ceiling(hi*10**12)

def main():
    rows=Path(__file__).with_name('profiles.txt').read_text(encoding='ascii').splitlines()
    check(len(rows)==43)
    for i,row in enumerate(rows,1):
        bounds=enclose(*map(int,row.split()))
        print(i,*bounds)
    print('PASS finite slopes 43 scale 10^12')
if __name__=='__main__':main()
