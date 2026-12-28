"""Verify printed cyclotomic factors with FLINT's proven primality predicate."""
from pathlib import Path
from math import prod
from flint import fmpz
rows={1:[3,3]}
for line in Path(__file__).with_name('periods.txt').read_text(encoding='ascii').splitlines():
    j,*row=map(int,line.split())
    assert j>1 and j not in rows
    rows[j]=row
known=set()
for d,p in rows.items():
    if d==1:continue
    assert all(p.count(q)==1 or q in (487,56598313) for q in p)
    assert all(j in rows for j in range(1,d+1) if d%j==0)
    assert prod(q for j in rows if d%j==0 for q in rows[j])==10**d-1
    for q in p:
        if q not in known:assert fmpz(q).is_prime()==1
        known.add(q)
assert set(range(1,377)) <= rows.keys() and 486 in rows
print("periods",len(rows),"maximum",max(rows),"distinct primes",len(known))
