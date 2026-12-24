"""Elementary outward bounds for real logarithms at rational arguments."""
from fractions import Fraction as F
from functools import lru_cache

D = 1 << 128

def check(b):
    if not b:
        raise ArithmeticError("certificate failure")

def ceiling(x):
    return -((-x.numerator)//x.denominator)

def log12(a,b):
    # For b <= a <= 2b, z=(a-b)/(a+b), 0<=z<=1/3.
    # Use the first 42 terms of 2 atanh(z), scaled by D.
    # Power rounding error <=9/8 units. Sum rounding and power
    # errors total <2*42*(1+9/8) units. Tail <1 unit.
    check(0 < b <= a <= 2*b)
    u,v=a-b,a+b
    t=D*u//v
    u,v=u*u,v*v
    s=0
    for j in range(1,84,2):
        s+=2*(t//j)
        t=t*u//v
    return s

L2=log12(2,1)
@lru_cache(None)
def logs(x):
    a,b=x.numerator,x.denominator
    check(a>0)
    k=a.bit_length()-b.bit_length()
    if k>=0:
        b<<=k
    else:
        a<<=-k
    if a<b:
        a*=2;k-=1
    y=log12(a,b)+k*L2
    return F(y+min(k,0)*200,D), F(y+(1+max(k,0))*200,D)

def lower(x):return logs(x)[0]
def upper(x):return logs(x)[1]
