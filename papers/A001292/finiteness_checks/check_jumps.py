from fractions import Fraction as F
import sys, math
sys.set_int_max_str_digits(0)
def f(w,u):
    c=10**w-1
    return F(u*c+1,c*c)
def D(w):return sum(9*i*10**(i-1) for i in range(1,w+1))
def audit(m,k):
    s=len(''.join(map(str,range(1,k+1))))
    literal=''.join(map(str,range(k+1,m+1)))+''.join(map(str,range(1,k+1)))
    H=len(literal)
    d=len(str(m))
    A={0:-f(len(str(k or m)),(k or m)+1),H:f(len(str(k+1)),k+1)}
    if k: A[s]=f(1,1)-f(d,m+1)
    for w in range(1,d):
        t=(s-D(w))%H
        if t:
            assert t not in A
            A[t]=f(w+1,10**w)-f(w,10**w)
            assert A[t]<0
    assert sum(a*10**t for t,a in A.items())==int(literal)
    for t in A:
        if t>0:
            B=sum(a*10**(u-t) for u,a in A.items() if u>=t)
            assert B.denominator>1 and math.gcd(B.denominator,10)==1
        if t<H:
            C=sum(a*10**u for u,a in A.items() if u<=t)
            assert C.denominator>1 and math.gcd(C.denominator,10)==1
    return len(A)
count=cases=0
for m in list(range(2,150))+[199,999,1000,1001,1100,9999,10000,10001]:
    ks=range(m) if m<150 else sorted({i for i in [0,1,8,9,10,11,98,99,100,101,998,999,1000,1001,9998,9999,10000, m//2,m-1] if i<m})
    for k in ks:
        count+=audit(m,k)
        cases+=1
print("Passed",cases,"literal words,",count,"coefficients,",2*(count-cases),"partial sums")
