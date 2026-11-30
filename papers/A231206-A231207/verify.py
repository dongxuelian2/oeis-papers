from math import isqrt
from sympy import isprime

EXPECTED = [2, 3, 1, 4, 9, 5, 6, 7, 8, 19, 10, 11, 12, 13, 14, 15, 16, 17, 139, 18, 20, 21, 22, 59, 23, 24, 25, 26, 27, 63, 28, 29, 30, 31, 32, 33, 71, 34, 35, 36, 37, 38, 39, 40, 57, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 58, 60, 109, 61, 62, 64, 65, 66, 67, 68, 69, 70, 189, 72, 73]


def generate(count):
    a, used, ends = [2], {2}, []
    mex, prefix, remaining, block = 1, 2, 1, 0
    deterministic_endpoints = 0
    while len(a) < count:
        n = len(a) + 1
        candidate = mex
        if remaining == 1:
            while True:
                if candidate not in used:
                    value = int(str(prefix or '') + str(candidate))
                    if isprime(value):
                        break
                candidate += 1
            deterministic_endpoints += value < 2**64
            ends.append(n)
        else:
            value = int(str(prefix or '') + str(candidate))
        assert n - 1 - sum(e < n for e in ends) <= candidate
        if remaining > 1:
            assert candidate <= n
        a.append(candidate)
        used.add(candidate)
        while mex in used:
            mex += 1
        remaining -= 1
        prefix = value
        if remaining == 0:
            block += 1
            remaining = a[block]
            prefix = 0
        assert len(ends) <= (isqrt(8*n + 1) - 1)//2
    return a, ends, deterministic_endpoints


if __name__ == '__main__':
    a, ends, exact = generate(len(EXPECTED))
    assert a == EXPECTED
    assert len(set(a)) == len(a)
    assert ends == [sum(a[:i]) for i in range(1, len(ends)+1)]
    print(f'Matched {len(a)} terms; {len(ends)} completed blocks; {exact} endpoint searches below 2^64.')
    print('Endpoints:', ends)
    print('SymPy isprime uses probable-prime testing for larger inputs.')
