"""A077187.  Verify the two expressions for the drift when t is prime.
The loops compare exact identities on a finite sample using standard Python 3.
"""
from math import gcd, isqrt

def small_primes(n):
    a=bytearray([1])*(n+1)
    for p in range(2,isqrt(n)+1):
        if a[p]:
            a[p*p::p]=bytes((n-p*p)//p+1)
    return [p for p in range(2,n+1) if a[p]]

def primitive(q):
    z=1
    for j in range(1,q):
        z=z*10%q
        if z==1:
            return j==q-1
    return False

def order_is(p,m,q):
    r=m*q
    return (p-1)%r==0 and pow(10,r,p)==1 and all(
        pow(10,r//l,p)!=1 for l in (3,5,q) if r%l==0)

def full_layers(p,m,q):
    # Stable layers d=T+1,...,2T.  The initial state here is zero.
    r=m*q
    T=r*(q-1)
    x=y=0
    L=1
    D=pow(10,T,r)
    for _ in range(T):
        b=L*10%p
        N=L*9%p
        A=pow(b,D*9%r,p)
        if b==1:
            G=N
            H=N*(N-1)//2
        else:
            inv=pow(b-1,-1,p)
            G=(A-1)*inv%p
            H=(N*A-b*G)*inv%p
        x=(A*x+(b-1)*G-H)%p
        y=(y+L*G+H)*pow(A,-1,p)%p
        L=b
        D=10*D%r
    return (x,y)

def short_form(p,m,q):
    zeta=pow(10,m,p)
    c=pow(zeta,pow(9*m,-1,q),p)
    y=pow(zeta,-pow(9,-1,q),p)
    x=pow(y,10,p)
    assert pow(y,9,p)*zeta%p==1
    def d(t):
        return (t+1)*pow(t-1,-1,p)%p
    A,H=d(x),d(y)
    r=m*q
    U=(-99+90*r*A+50*m*r*(A*A-H*H))*pow(200*c,-1,p)%p
    V=c*(81+10*r*(A-10*H)+50*m*r*(A*A-H*H))*pow(200,-1,p)%p
    assert (200*(c*U-pow(c,-1,p)*V)-20*(r*(4*A+5*H)-9))%p==0
    return U,V

def main():
    primes=small_primes(600000)
    examples=[]
    for q in small_primes(97):
        if q<7 or not primitive(q):
            continue
        for m in (25,75,125,225,375,625):
            if gcd(m,q-1)>1 or m*q*(q-1)>500000:
                continue
            p=next((p for p in primes if order_is(p,m,q)),None)
            if p:
                examples.append((m,q,p))
    for m,q,p in examples:
        assert order_is(p,m,q)
        U,V=short_form(p,m,q)
        assert (U,V)==full_layers(p,m,q)
        print(m,q,p,U,V)
    assert examples
    print("agreements",len(examples),"layers",sum(m*q*(q-1) for m,q,p in examples))

if __name__=="__main__":
    main()
