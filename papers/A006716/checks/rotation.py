"""Exact orbit certificate. The integer 10 is always coprime to the moduli."""
from math import isqrt, gcd
def factors(x):
    r=set()
    for i in range(2,isqrt(x)+1):
        if i*i>x:break
        while x%i==0:r.add(i);x//=i
    if x>1:r.add(x)
    return r
orders={3:1,7:6,11:2,13:6,23:22,31:15,127:42,487:486,599:299,56598313:56598312}
roots={3,487,56598313}
assert set(orders)==roots|set.union(*(factors(k)-{2,5} for k in orders.values()))
for p,k in orders.items():
    assert factors(p)=={p} and pow(10,k,p)==1
    assert all(pow(10,k//r,p)!=1 for r in factors(k))
    w=1+int(p in roots)
    assert pow(10,k,p**w)==1 and pow(10,k,p**(w+1))!=1
def goodgap(x,n):
    u=90*x
    return (8*n<u<10*n or 35*n<u<37*n or 53*n<u<55*n or 80*n<u<82*n)
def check(p,m,maxj):
    n=p**2*m
    seen=bytearray(n)
    total=worst=0
    for x in range(1,n):
        if seen[x] or gcd(x,n)!=1:continue
        cycle=[]
        u=x
        while not seen[u]:
            seen[u]=1
            cycle.append(goodgap(u,n))
            u=(10*u)%n
        assert u==x and any(cycle)
        total+=len(cycle)
        # The largest number of consecutive positions missing all gaps on a circle.
        j=0
        for flag in cycle+cycle:
            j=0 if flag else j+1
            if j>worst:worst=j
    assert total==(p-1)*p*(m-1 if m>1 else 1) and worst==maxj
    print(p,m,total,worst)
def paircounts(s):
    v=[1,1]
    for _ in range(17):
        w=[0,0]
        for a in [1,4,9]:
            for b in [1,4,9]:
                for t in [0,1]:
                    if (a+b+t)%10==s:w[t]+=v[(a+b+t)//10]
        v=w
    return sum(v)
if __name__=='__main__':
    for item in [(31,1,123),(127,1,90),(127,7,83),(599,1,147),(599,13,136),(487,1,147)]:
        check(*item)
    counts=[paircounts(s) for s in range(9)]
    assert counts==[0,131072,1,768,131072,131072,0,0,2]
    assert 9*56598313**2 < 10**17 and max(counts)<56598312
    print("17-digit transition counts",counts)
