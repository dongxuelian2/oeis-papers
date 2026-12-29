"""Exact lower envelopes for the decimal prime-run criterion.
No prime-distribution estimate is used here.
"""
from math import isqrt
N=500                  # horizontal mesh 1/N
W=100000               # round lower bounds down to multiples of 1/W
m=9*N
# At 1+i/N, F=max(9/10,i/N). The threshold is c=33/25.
pairs=[]
for i in range(m+1):
    v=[]
    for e in (0,1):
        k=e
        # s^2=10^e max(9/10,i/N)*25/33 ; normalize 1<=s<10.
        a=10**e * max(9*N//10,i)*25
        b=N*33
        while a<b:
            a*=100
            k+=2
        while a>=100*b:
            b*=100
            k-=2
        j=isqrt((a*N*N)//b)
        assert N<=j<10*N and k in (0,1,2)
        v.append((j-N,2*j*(W//N),4*W*10**k))
    pairs.append(v)
row=[0]*(1+m)
for k in range(1,221):
    row=[min(13*(i+N)*(W//N), *((b+row[j])**2//d for j,b,d in v)) for i,v in enumerate(pairs)]
    if k in (1,20,50,100,150,200,210,215,220):
        print(k,row[0], row[N], row[-1],sum(row),min(x-13*(i+N)*(W//N) for i,x in enumerate(row)))
assert all(x==13*(i+N)*(W//N) for i,x in enumerate(row))
print("220 iterations imply limsup < 1/12.")
