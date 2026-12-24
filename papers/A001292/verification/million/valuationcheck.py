"""Independent check of 2-, 3- and 5-adic valuation bounds.

Build the word literally. Only k=2,6 need more than the fixed suffix
for p=2. For 3, use a reverse traversal with a dictionary for each
reduced modulus. The position constraint k<=m is built into traversal.
"""
from array import array
from collections import defaultdict
from math import gcd

N=10**6
def check(ok):
    if not ok:
        raise ArithmeticError('valuation check failed')

def literal():
    positions=array('I',[0])
    text=bytearray()
    for m in range(1,N+1):
        text.extend(str(m).encode("ascii"))
        positions.append(len(text))
    check(len(text)==5888896)
    return text,positions

def decimal(word,D,p,a):
    mod=p**a
    further=[]
    for k in range(1,N+1):
        d=min(D[k],a)
        suffix=int(word[D[k]-d:D[k]])
        if suffix%(p**d)==0:
            further.append(k)
    check(further==([2,6] if p==2 else []))
    for k in further:
        for m in range(max(k,2),N+1):
            last=word[max(D[k],D[m]-(a-D[k])):D[m]]+word[:D[k]]
            check(int(last)%mod!=0)
    print(f'PASS p={p} a={a} extra={len(further)} m={N}',flush=True)

def prime_three(word,D):
    Q=3**28
    W=array('Q',[0])
    T=array('Q',[1])
    u=0
    for m in range(1,N+1):
        for pos in range(D[m-1],D[m]):
            u=(u*10+word[pos]-48)%Q
        W.append(u)
        T.append((T[-1]*10**(D[m]-D[m-1]))%Q)
    table=defaultdict(set)
    inserted=tests=0
    for k in range(N,0,-1):
        if k>=2:
            g=gcd(T[k]-1,Q)
            if W[k]%g==0:
                b=Q//g
                target=W[k]//g*pow((T[k]-1)//g,-1,b)%b
                check(((T[k]-1)*target-W[k])%Q==0)
                table[b].add(target)
                inserted+=1
        point=(W[k]*pow(T[k],-1,Q))%Q
        for b,targets in table.items():
            check(point%b not in targets)
            tests+=1
    print(f'PASS p=3 a=28 moduli={len(table)} inserted={inserted} tests={tests} m={N}')

if __name__=='__main__':
    data,lengths=literal()
    decimal(data,lengths,2,28)
    decimal(data,lengths,5,27)
    prime_three(data,lengths)
