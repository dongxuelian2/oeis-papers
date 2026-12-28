"""Exact small polynomial identities used in the mixed-characteristic proof.
Dependencies: SymPy. No factorization of a mountain number is needed.
"""
import sympy as S
from math import gcd
r=S.Symbol("r")
A=(11+9*r**2)/(2-22*r)
B=(9+11*r**2)/(22-2*r)
C=-1+2*A/11-A**2
E=S.Rational(9,11)-2*B-B**2
D=S.cancel(A*B.diff(r)-B*A.diff(r))
P=S.cancel((C*B.diff(r)-E*A.diff(r))/D)
Q=S.cancel((A*E-B*C)/D)
h=297*r**4-22*r**3+850*r**2-22*r+297
assert S.cancel(D+10*h/(r-11)**2/(11*r-1)**2)==0
def zpoly(f):
    return S.Poly(S.cancel(f),r,domain=S.ZZ)
def num(f):
    return zpoly(S.fraction(S.cancel(f))[0])
def small(n):
    n=abs(int(n))
    assert n
    for p in list(S.primerange(2,104)):
        while n%p==0:n//=p
    assert n==1,n
def report(f,g):
    res=S.resultant(f,g,r)
    small(res)
    print("resultant",S.factorint(abs(res)))
report(h,S.diff(h,r))
report(h,zpoly(110*h*Q))
report(h,(r-11)*(11*r-1))
report(num(C),num(E))
report(11+9*r*r,2-22*r)
report(9+11*r*r,22-2*r)
R2=-1+2*A/11
R3=S.cancel((A+2*P)*R2+Q*R2.diff(r))
J=zpoly(605*(11*r-1)*h*R3)
rr=S.prem(J,zpoly(h))
print("R3 pseudo remainder content",S.factorint(int(rr.content())))
small(rr.content())
for f in [121*B-9*A,121*A-9*B]:
    print(S.factor(f))
    small(num(f).content())
assert S.cancel(110*h*P).as_poly(r).degree()<=6
assert S.cancel(110*h*Q).as_poly(r).degree()<=7
print("local checks passed")
# Extra tests at the poles in the short-period argument
pstar=zpoly(110*h*P).as_expr()
qstar=zpoly(110*h*Q).as_expr()
print("ODE numerators", pstar,qstar)
for t, expected in [(2,[17477,425473]),(3,[263,2549,2797]),(4,[127,3593,9403])]:
    y=pstar-t*S.diff(qstar,r)
    v=abs(int(S.resultant(qstar,y,r)))
    for q in list(S.primerange(2,104))+expected:
        assert S.isprime(q)
        if q>103:
            assert v%q==0
        while v%q==0:v//=q
    assert v==1
    for q in expected:
        if (q-1)%t:continue
        lam=(q-1)//t
        if q in [2797,425473]:
            assert S.n_order(10,q)=={2797:699,425473:141824}[q]<lam
        else:
            hq=S.gcd(S.Poly(qstar,r,modulus=q),S.Poly(y,r,modulus=q))
            assert hq.monic().as_expr()==r+1
            aa,bb=map(int,S.fraction(S.cancel(-A/P).subs(r,-1)))
            assert aa*pow(bb,-1,q)%q=={3593:2582,17477:4005}[q]
        print("exception",t,q,lam)
assert S.cancel(P+Q/r+r*P.subs(r,1/r))==0
assert A.subs(r,-1)==B.subs(r,-1)
assert S.cancel((r-11)*B).subs(r,11)==-670
assert A.subs(r,11)==S.Rational(-55,12)
print("extended local checks passed")
