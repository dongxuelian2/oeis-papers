from collections import Counter
from itertools import accumulate
from verify import EXPECTED


def triangular(x):
    return x * (x + 1) // 2


def synthetic(n):
    a, used = [2], {2}
    mex, remaining, j = 1, 1, 0
    while len(a) < n:
        x = mex
        if remaining == 1:
            x += (j*j*7919 + 17) % 10007
            while x in used:
                x += 1
        a.append(x)
        used.add(x)
        while mex in used:
            mex += 1
        remaining -= 1
        if remaining == 0:
            j += 1
            remaining = a[j]
    return a


def audit(a, prime_prefix=False):
    R = len(a)
    S = list(accumulate(a))
    endpoints = {s for s in S if s <= R}
    C = [s-triangular(x) for s, x in zip(S, a)]
    B = 1
    exceptional = {2}
    for i, (s, x, c) in enumerate(zip(S, a, C), 1):
        if i > 1 and x == a[i-2]+1:
            assert c == C[i-2]
        elif i > 1:
            B += 1
        if i in endpoints:
            exceptional.add(x)
        elif i > 1:
            pending = {q for q in exceptional if q > x}
            d = len(pending)
            assert i == x+d and c == sum(pending)
            assert s-triangular(i) == sum(q-x for q in pending)-triangular(d)
            if prime_prefix and all(q % 2 for q in pending):
                assert (s-i-triangular(x-1)) % 2 == 0
    assert B <= 3*len(endpoints)+3
    for m in (2, 3, 5, 7, 11, 16, 31, 64, 101, 1024):
        count = Counter(x % m for x in a)
        assert all(abs(m*count[t]-R) <= m*B for t in range(m))
    for k in range(1, 11):
        m = 2**k
        joint = Counter((s % m, x % 2) for s, x in zip(S, a))
        for t in range(m):
            for e in (0, 1):
                assert abs(2*m*joint[t,e]-R) <= 2*m*B
            assert abs(m*(joint[t,0]+joint[t,1])-R) <= 2*m*B
    for p in (3, 5, 7, 11, 13, 17, 31, 101):
        count = Counter(s % p for s in S)
        shifts = Counter(c % p for c in C)
        roots = {x*x % p for x in range(1,p)}
        for t in range(p):
            predicted = 0
            for c, n in shifts.items():
                u = (8*(t-c)+1) % p
                predicted += n*(1 if u == 0 else 2 if u in roots else 0)
            assert abs(p*count[t]-predicted) <= 2*p*B
    print(f'{R} terms: {B} increasing runs; {len(endpoints)} endpoints; all modular and pending-value checks passed.')


if __name__ == '__main__':
    audit(EXPECTED, prime_prefix=True)
    audit(synthetic(25000))
