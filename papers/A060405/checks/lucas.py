"""Exact integer/rational checks for the Lucas-Pell manuscript.

No external package needed.  With --logs check the bootstrap and both extensions of the original sieve.
"""
from fractions import Fraction as Z
from pathlib import Path
from math import gcd, isqrt, prod
import re
import sys

base = Path(__file__).resolve().parent.parent
segments = (0,65536,2310000,2311000,3200000)
def sieve(end):
    a = bytearray([1]) * (end+1)
    a[0:2] = b'\0\0'
    for p in range(2,isqrt(end)+1):
        if a[p]:
            a[p*p::p] = b'\0' * ((end-p*p)//p+1)
    return [i for i,t in enumerate(a) if t]

def lcm_table(ends, logs):
    primes=sieve(ends[-1])
    prev,npr,npo=0,0,0
    total = [0,0,0]
    for bound in ends[1:]:
        factors=[]
        count=0
        for p in primes:
            if p>bound:
                break
            h=p
            while True:
                count+=1
                if h>bound//p:
                    break
                h*=p
            factors.append(h)
        # Balanced product tree.
        size=len(factors)
        while len(factors)>1:
            factors=[a*b for a,b in zip(factors[::2],factors[1::2])]+factors[len(factors)//2*2:]
        D=factors[0]
        print('lcm',bound,size,count,'bits',D.bit_length(),'mod 1000000007',D%1000000007)
        if bound==2310000:
            assert D-3>2**3280000
            assert D.bit_length()==3333183 and D%1000000007==872023321
        if bound==ends[-1]:
            assert D-3>2**4600000 and D>10**1380000+3
        if logs and bound == 2310000:
            # Theorem 1.1 of the companion paper provides the base range.
            assert size == 170201 and count - 10 == 170513
        elif logs:
            f=base/'records'/('segment%d-%d.txt'%(prev,bound))
            rows=f.read_text(encoding='utf-8-sig').splitlines()
            ledger=[re.fullmatch(r'segment (\d+) to (\d+) primes=(\d+) powers=(\d+) tests=(\d+) max_k=(\d+) symbols=(\d+) checksum=(\d+)(?: seconds=[0-9.e+-]+)?',s) for s in rows if s.startswith('segment')]
            assert ledger and all(ledger)
            assert all(int(v[1])==prev for v in ledger)
            assert all(int(v[4])==512*j for j,v in enumerate(ledger[:-1],1))
            lo,hi,pr,po,tests,k,sym,ck=map(int,ledger[-1].groups())
            # Powers already dividing 720720 are marked before the bootstrap.
            pre=sum(720720%p**a==0 for p in (2,3,5,7,11,13) for a in range(1,6))
            assert hi==bound and pr==size-npr and po==count-npo-(0 if prev else pre)
            assert k<=65536 and tests>=po and sym>=tests
            print('segment',bound,pr,po,tests,k,sym,ck)
            total=[x+y for x,y in zip(total,[tests,sym,ck])]

        prev,npr,npo=bound,size,count
    if logs:
        assert total == [113633+1691+1458159,1213692676+970448258+990542602866,2427216875+1940935458+1981085622442]
        print('logged segments (tests, symbols, checksum)',*total)

def log_bounds(a,b,rad):
    q=10**90
    start=isqrt(q*q*rad)
    def logsum(x):
        z=(x-1)/(x+1)
        assert 0<z<Z(1,2)
        return sum(2*z**(2*k+1)/(2*k+1) for k in range(100))
    # Round outward before taking any linear combinations.
    def approx(w):
        x=Z(a*q+w,b*q)
        return Z(logsum(x)*10**52//1,10**52)
    return approx(start),approx(start+1)+Z(1,10**52)+Z(4,2**201)

def geom():
    a=7
    tau=Z(9,16)
    ans=0
    for j in range(67):
        r=132-2*j
        ans+=(j+1)*r*r*(4*a*a-9*(a+tau)**2+a*(Z(2*r,3)+j)
            +(Z(r*r,2)+Z(4*j*r,3)+j*j)/16-7*(Z(r*r,2)+j*j+2*j)/48)
    print('section dimension limit',ans)
    assert ans==Z(1862298031,96)
    assert 495**5*404 < 100*2**47 and 49000<495*99
    l,L=log_bounds(1,2,5)
    v,V=log_bounds(1,1,2)
    ap,Ap=v+l,V+L
    am,Am=v-L,V-l
    assert Z(136,100)<ap<=Ap<Z(137,100) and Z(40,100)<am<=Am<Z(41,100)
    m,q=238835765462182,70140880622349
    assert gcd(m,q)==1 and q<2**46 and m>2**47
    err=max(abs(q*ap-m*Am),abs(q*Ap-m*am))
    assert err<Z(2,10**15) and am-2**47*Z(2,10**15)>Z(1,10)>q*Z(1,2**50)
    print('continued fraction error <', (err*10**20//1+1),'times 10^-20')
    E=2**103
    a,b=l*E//1+2,2*(v*E//2)+4
    assert l*E//1==L*E//1 and v*E//2==V*E//2
    print('degrees',a,b,2*E-a-b)
    assert a<b<E and E//2<2*E-a-b<E
    dev=Z(10,E)+Z(1,2**16)
    assert (Ap+2*dev)/(am-2*dev)<Z(7,2)
    assert ap+am-4*dev>Z(17,10)
    assert (tau-Z(1,2))*Z(17,10)-490*4*dev>Z(1,32)
    assert E//2**50>44*2**47
    assert 3138+2940+278+2<6400
    return E

def powers(E):
    g=2*E
    d1,L0,c1,M,L2=2**18*E,2**21*E,E//32,2**39,2**51*E
    assert 38408*(E+2)<d1 and M*E//2**16>L0+d1+c1
    assert L2-L0-d1-M-2**12*E>2**50*E
    assert 490*2+2**49 <2**50
    assert 2**49-2*2**47>=2**48
    m0,m1,m2=2**13,2**40,2**42
    B1,B2=2**40,2*L2
    N=2**302
    L=(g+1)*L2*m2+g*(B1*m1+B2*m2)
    assert L<N-510
    assert m0>=4*1536
    d=L0+d1+c1
    # Worst case is Delta=1, except in the upper bounds using d*m1 and 2L2*m2.
    assert B1*m1>=M*m1+(d*m1+g-1)//g+m0
    assert B2*m2>=L2*m2+(2*L2*m2+g-1)//g+m0
    gap1=d*(m1-48-m0)-(L0+d1)*m1
    gap2=2*L2*(m2-48-m0-m1)-L2*m2
    assert min(gap1,gap2)>4096*g
    assert 101*(3*g*N)**3<100*2**1250 and 48*16+510<1536
    assert gap2>L2*m1 and d<1180000*g
    print('degree ratio',float(Z(L,N)), 'minimum spare degrees per unit',gap1//g,gap2//g)

def heights():
    # Measure all additive errors as fractions of the logarithmic height D.
    A=2**32
    D=A**102000
    r=A**1305
    assert 102000*32<3280000 and 2**32-2>33*102000
    assert 7*1310+18*5280-2655-102000==-445
    for logl,c,h in [(16,2655,2620),(1312,3937,1310)]:
        assert 5280-c>=h+3 and c-2*logl>=h+3
        assert 4*13*(2**27+1)<2**(32*3)
    assert 4*2610+2*1310==13060
    assert 2**10*A**(13060+3000+1)<D
    K=r*r
    assert 12*(2**12*D//r+K)*2*K*A*A<=D*A**1309
    assert 12*(D+r)*2*r<=D*A**1309
    assert 5*A**2+2*A*A**1309<=A**1312
    assert 2**10*r*hdiv(A,1310)/K+Z(2**12*(2**10*r)**2,2*r*K)+Z(K*K*A**4,D)+hdiv(A,3000)/K<hdiv(A,1303)
    assert A**3*hdiv(A,1310)+2*A*hdiv(A,1303)<hdiv(A,1301)
    assert hdiv(A,1301)+2*A**3*hdiv(A,1310)+Z(4*A**2*2*A*2**10*r,K)<hdiv(A,1299)
    assert A**4*2*2**12*2**10*hdiv(A,2620)<hdiv(A,2600)
    assert 2*hdiv(A,1299)+hdiv(A,1300)<hdiv(A,1298)
    assert hdiv(A,1298)+Z(A**6,r)<hdiv(A,1295)
    assert (2*hdiv(A,1310)+Z(2,r)+Z(9*r*r,D)+hdiv(A,3000)/r+6*hdiv(A,1310))/r<hdiv(A,2609)
    assert 2*hdiv(A,2609)+Z(8,r*r)<hdiv(A,2605)
    assert (48*12*2**60+97)*2**50<2**200
    assert 50+(56+50+2*362)*48==39890
    assert 332*480>39950 and 39950+3+332<40300
    assert 12+304+4+332-32*1285==-40468
    assert 4**96*(hdiv(A,1295)+2**26*hdiv(A,1300))<hdiv(A,1285)
    assert 2**12*(2**10010*hdiv(A,2620)+2**35*hdiv(A,1300))<hdiv(A,1285)
    print("height and cell constants checked")

def hdiv(A,k):
    return Z(1,A**k)

if __name__=="__main__":
    powers(geom())
    heights()
    lcm_table(segments, '--logs' in sys.argv)
