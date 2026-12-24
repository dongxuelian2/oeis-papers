"""Enclose the decimal logarithm of each eligible small base."""
from pathlib import Path
from math import gcd
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent.parent))
from loginterval import check,lower,upper

for y in range(3,1000):
    if gcd(y,10)>1:continue
    a=(2**38)*lower(y)/upper(10)
    b=(2**38)*upper(y)/lower(10)
    t=int(a)
    check(t<a<=b<t+1 and 0<t and t+1<3*2**38)
    print(y,t)
