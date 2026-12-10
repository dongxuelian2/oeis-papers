from pathlib import Path
from math import gcd, prod, isqrt

EXPECTED = [2, 3, 1, 4, 9, 5, 6, 7, 8, 19, 10, 11, 12, 13, 14, 15, 16, 17, 139, 18, 20, 21, 22, 59, 23, 24, 25, 26, 27, 63, 28, 29, 30, 31, 32, 33, 71, 34, 35, 36, 37, 38, 39, 40, 57, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 58, 60, 109, 61, 62, 64, 65, 66, 67, 68, 69, 70, 189, 72, 73]
EXPECTED_PRIMES = [23,149,5,67819,1011121314151617139,1820212259,232425262763,28293031323371,3435363738394057,414243444546474849505152535455565860109,616264656667686970189]


def certify_primes(path):
    certified = {2}
    for line in path.read_text().splitlines():
        p, g, *terms = line.split()
        p, g = int(p), int(g)
        factors = [tuple(map(int, term.split(':'))) for term in terms]
        assert p > 2 and p not in certified and 1 < g < p
        assert all(q in certified and e > 0 for q, e in factors)
        assert len({q for q, e in factors}) == len(factors)
        assert prod(q**e for q, e in factors) == p-1
        assert pow(g, p-1, p) == 1
        assert all(gcd(pow(g, (p-1)//q, p)-1, p) == 1 for q,e in factors)
        certified.add(p)
    return certified


def composite_witness(n):
    if n < 2:
        return True
    if n % 2 == 0:
        return n > 2
    d, s = n-1, 0
    while d % 2 == 0:
        d //= 2
        s += 1
    for a in range(2, min(n, 1000)):
        if gcd(a, n) > 1:
            return True
        x = pow(a, d, n)
        if x in (1, n-1):
            continue
        for _ in range(s-1):
            x = x*x % n
            if x == n-1:
                break
        else:
            return True
    return False


def verify(certified):
    a, used, ends, primes = [2], {2}, [], []
    mex, prefix, remaining, block = 1, '2', 1, 0
    rejected = 0
    for n, expected in enumerate(EXPECTED[1:], 2):
        candidate = mex
        if remaining == 1:
            while candidate < expected:
                if candidate not in used:
                    assert composite_witness(int(prefix + str(candidate)))
                    rejected += 1
                candidate += 1
            assert candidate == expected and candidate not in used
            value = int(prefix + str(candidate))
            assert value in certified
            ends.append(n)
            primes.append(value)
        else:
            assert candidate == expected
            assert candidate <= n
        assert candidate >= n-1-sum(e < n for e in ends)
        a.append(candidate)
        used.add(candidate)
        while mex in used:
            mex += 1
        remaining -= 1
        prefix += str(candidate)
        if remaining == 0:
            block += 1
            remaining = a[block]
            prefix = ''
        e = len(ends)
        assert e <= (isqrt(8*n+1)-1)//2
        v = sum(a[i-1] for i in ends)
        error = sum(a)-n*(n+1)//2-v+sum(ends)
        assert 1-n*(1+e) <= error <= 1
        missing = set(range(1, n+1)) - used
        d = n-mex+1
        deficit = sum(n-t for t in missing)
        excess = sum(max(0, a[i-1]-n) for i in ends)
        assert 0 <= d <= 1+e
        assert 0 <= deficit <= d*(d-1)//2
        assert sum(a)-n*(n+1)//2 == excess+deficit
    assert a == EXPECTED and primes == EXPECTED_PRIMES
    assert ends == [sum(a[:i]) for i in range(1,len(ends)+1)]
    print(f'Certified {len(a)} terms, {len(primes)} prime blocks, {rejected} rejected unused candidates, {len(certified)} primality certificates (including 2).')


if __name__ == '__main__':
    verify(certify_primes(Path(__file__).with_name('prime_runs_certs.txt')))
