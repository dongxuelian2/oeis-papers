# A060405 · Squares in the Lucas–Pell sum

[Paper](main.pdf) · [LaTeX](main.tex) · [OEIS A060405](https://oeis.org/A060405) · [Original research](https://github.com/dongxuelian2/oeis-papers/pull/33)

For `L_0=2, L_1=1, P_0=0, P_1=1`, let `a_n=L_n+P_n` and let `Delta_n` be the distance from `a_n` to the nearest integer square.

- An elementary valuation argument excludes every nonnegative even index. Removing the power of three from one auxiliary index supplies an inert prime whose valuation stays odd under triplication.
- Theorem 1.1 uses the [prime-power sieve](verify_lifts.cpp) and [two additional segments](checks/lift_extend.cpp). With `D=lcm(1,...,3200000)`, every nonnegative square index is congruent to `3`, `-3` or `-1` modulo `D`. The unique square index through `10^1380000` is `n=3`, where `a_3=9`.
- Theorem 1.2 uses the [effective Subspace Theorem's box inequality](https://github.com/lsernau/abc-lean/blob/6b1a33c1a32933e35fb9584b09ac00f74f4eea16/src/New/Corollaries/Subspace/BoxInequality.lean#L762-L789). It gives `Delta_n > exp(n/10)` for `n >= 2^(10^36)` and an effective limit `log(Delta_n)/n -> log(1+sqrt(2))/2`.

Together the results of the main paper reduce the problem to these three classes in `D-3 <= n < 2^(10^36)`.

## Proposed proof for all indices

The [Witt vector argument](square-index.pdf) ([LaTeX](square-index.tex)) proposes the upper bound `n < 2^3280000` for odd square indices. The sieve in [revision cdc2e15](https://github.com/dongxuelian2/oeis-papers/blob/cdc2e15768ce9a2ab99e75709275bf254fd2c722/papers/A060405/main.tex) already gives `n = 3` or `n >= lcm(1,...,2310000) - 3 > 2^3280000`. This uses the original sieve range alone.

The new upper bound awaits independent review. Section 5 gives the two degree comparisons in terms of Proposition 5.1. Sections 6–9 supply the proposed arithmetic argument. Two points to check are the sum of norms and the joint defect estimate on a pencil in Section 7, and the common choice of a corner in the local duality argument of Section 8.

Run `python3 checks/lucas.py` to check the rational and integer bounds on the last page and the two sieve moduli. The option `--logs` checks the recorded counts as well. The numerical checks cover the constants used in the argument. The [index](../../README.md) retains the independent results of the main paper.

[The sieve comparison](square-index.pdf#page=20) accounts for the two extra tests in the scalar count. The segmented implementation uses an additional order test at primes above 65,536. The runs through 2,310,000 give 3,830,795 filtered tests and 3,830,797 scalar tests, with identical surviving classes. To reproduce the filtered rows, run `checks/lift_extend.cpp` as compiled below with the successive argument pairs `0 65536`, `65536 1524829` and `1524829 2310000`.

## Reproducing Theorem 1.1

Use a C++17 compiler with unsigned 128-bit integers. OpenMP distributes independent prime-power tests across threads. Omitting `-fopenmp` gives a serial run.

```sh
g++ -O3 -std=c++17 -Wall -Wextra -fopenmp verify_lifts.cpp -o /tmp/verify_lifts
/tmp/verify_lifts 65536
OMP_NUM_THREADS=4 /tmp/verify_lifts
```

The short run reaches 6,625 lifts and 113,633 period tests. The default run through 2,310,000 reaches 170,513 lifts and 3,830,797 tests. Both use a maximum multiplier of 6,160. The full calculation takes several CPU hours. Each test checks the two recurrence periods by matrix powers and excludes lifts by negative Jacobi symbol. This works for composite moduli as well.

The following commands extend that calculation. The [records](records/) include the bootstrap and both additional segments. The latter add 60,049 lifts and 1,459,850 period tests, for cumulative counts of 230,562 and 5,290,647.

```sh
work=$(mktemp -d)
g++ -O3 -std=c++17 -march=native -fopenmp checks/lift_extend.cpp -o "$work/extend"
"$work/extend" 0 65536
OMP_NUM_THREADS=3 "$work/extend" 2310000 2311000
OMP_NUM_THREADS=3 "$work/extend" 2311000 3200000
python3 checks/lucas.py --logs
```

On machines with AVX-512 IFMA, `-DAUDIT` compares every vector decision with the scalar Jacobi test. Use `-DSCALAR` for scalar execution. The MinGW build used `-mprefer-vector-width=128 -mstackrealign -mincoming-stack-boundary=4`. The first extension segment agrees in audit mode. The Python check recomputes the least common multiples and compares the segment counts with the recorded output.

The following independent Python check constructs the final least common multiple by multiplying maximal prime powers.

```python
from math import isqrt
B = 3200000
prime = bytearray([1]) * (B + 1)
for p in range(2, isqrt(B) + 1):
    if prime[p]:
        prime[p*p::p] = bytes((B - p*p) // p + 1)
powers = []
for p in range(2, B + 1):
    if prime[p]:
        h = p
        while h <= B // p:
            h *= p
        powers.append(h)
assert len(powers) == 230209
while len(powers) > 1:
    powers = [x*y for x, y in zip(powers[::2], powers[1::2])] + (powers[-1:] if len(powers) % 2 else [])
D, = powers
assert D.bit_length() == 4616975 and D % 1000000007 == 51161728
assert D > 10**1380000 + 3
```
