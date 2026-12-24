"""Cross-check the last endpoint m=10^6 for p=2,3,5,7.

Together with ../low.cpp this gives an independent calculation of the
entire small-prime range. Stream the rotations by moving the first
block to the end.
"""
from math import isqrt
from functools import lru_cache

M=10**6
def check(ok):
    if not ok:
        raise ArithmeticError('last endpoint check failed')

def literal_word():
    word=''.join(str(j) for j in range(1,M+1))
    check(len(word)==5888896)
    block=600
    return [(int(word[i:i+block]),min(block,len(word)-i)) for i in range(0,len(word),block)]

@lru_cache(None)
def wordmod(q):
    z=0
    for a,d in chunks:
        z=(z*pow(10,d,q)+a)%q
    return z

def test(p,q,live):
    allowed=bytearray(q)
    for a in range(q): allowed[pow(a,p,q)]=1
    init=wordmod(q)
    z=init
    shift=1-pow(10,5888896,q)
    j=1
    for d in range(1,8):
        b=pow(10,d,q)
        for k in range(j,min(M+1,10**d)):
            # Before this step the first block is k.
            live[k-1]&=allowed[z]
            z=(z*b+shift*k)%q
        j=10**d
    check(z==init)
    return live.count(1)

def main():
    for p in (2,3,5,7):
        live=bytearray(b'\x01')*M
        count=0
        for q in range(1+p,15000,p):
            if not all(q%d for d in range(2,isqrt(q)+1)): continue
            count+=1
            r=test(p,q,live)
            if not r:break
            check(count<120)
        check(not any(live))
        print(f'PASS endpoint={M} p={p} fields={count} last={q} survivors=0',flush=True)

if __name__=='__main__':
    chunks=literal_word()
    main()
