"""Check the input grid and all area-criterion lines used by RECHECK.

Read the output of tables.cpp. For each line check the rational bounds
and enclose the logarithms in the unrounded analytic costs.
"""
from fractions import Fraction as F
from math import ceil, floor, lcm, prod
from pathlib import Path
import sys
from loginterval import lower, upper, check


def domain():
    for d in range(5,39):
        if d==5:
            yield d,(11,67)
        elif d==6:
            yield d,(11,)
        elif d<9:
            yield d,(0,7)
        elif d<12:
            yield d,(0,5)
        else:
            yield d,(0,)


def verify(filename):
    Q,S,cap,N=2**55,2**30,5*10**17,10**8-1
    rows=[list(map(int,r.split())) for r in Path('profiles.txt').read_text().splitlines()]
    check(len(rows)==43)
    moduli={5*n for n,*_ in rows}
    # Find the primes needed here by trial division, independently of C++.
    ps=[p for p in range(2,max(n for n,*_ in rows)+1)
        if any(m%p==0 for m in moduli) and all(p%j for j in range(2,p))]
    sets=lines=0
    data=iter(Path(filename).read_text(encoding='ascii').splitlines())
    def expect(*numbers):
        actual=next(data)
        expected=' '.join(map(str,numbers))
        if actual!=expected:
            raise ArithmeticError(f'bad grid data: {actual} vs {expected}')
    expect(Q,S,cap,N)
    Z=[0]
    for i in range(1,39):
        Z.append(Z[-1]+i*(10**i-10**(i-1)))
    for d,exponents in domain():
        t=Z[d-1]
        expect(d,t,min(t,cap),Q*t//Z[d],*(Q*z//t for z in Z[d-1::-1]))
        L=lcm(*((10**i-1)**2 for i in range(1,d+1)))
        h=len(str(L))
        C1=ceil(F(2,5)*(15*d+10))
        check(C1>F(2,5)*(15*d+8+upper(11)/lower(10)))
        for e in exponents:
            sets+=1
            out=[]
            for n,J,z,a,v in rows:
                slope=F(a,10**9)
                raw=min(F(2,5),2*slope-F(1,e)) if e else slope
                if raw<=0: continue
                b=F(floor(raw*10**9),10**9)
                primes=[p for p in ps if (5*n)%p==0]
                V=prod(2*p*n*n for p in primes)
                K=len(primes)
                C0=2*(h+3)+8+ceil(F(h,2))+1+8*K+len(str(V))+ceil(F(435*v,1000))
                # In natural logs the part of the criterion independent of 1/N
                # is bounded by 1/2 log(product) + v, monotone up to N=10^8-1.
                product=(4*(d+2)*L)**4*N*N*L*4*(V*N**K)**2
                check(2*C0*lower(10)>upper(product)+2*v)
                minlen=max(100*d,8*n+50)
                check(lower(10)*minlen>16*n+100 and 0<b<=raw<=F(2,5))
                out.append((floor(S*b),C0,minlen))
            expect(d,e,C1,len(out))
            for row in out:
                expect(*row)
            lines+=len(out)
    check(next(data,None) is None and (sets,lines)==(40,1720))
    print('PASS exact costs and grids:',sets,'domains,',lines,'lines')


if __name__=='__main__':
    verify(sys.argv[1])
