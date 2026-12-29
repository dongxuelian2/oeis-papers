# Self-describing prime runs

Qichao Wang (Hebei University of Technology) and Daoyu Dong (University of Electronic Science and Technology of China)

[Paper](main.pdf) · [LaTeX](main.tex) · [A231206](https://oeis.org/A231206) · [A231207](https://oeis.org/A231207) · [Original discussion](https://oeis.org/A231206/a231206.pdf)

The successive block lengths of the permutation are its own entries. The first decimal blocks are `(2,3)`, `(1,4,9)`, `(5)`, and `(6,7,8,19)`, giving primes 23, 149, 5 and 67819.

## Conditional boundary criteria

The [supplement](boundaries.pdf) ([LaTeX](boundaries.tex)) uses `H(x) = log x / log log x` and writes `P(x,y)` for the number of primes in `[x,x+y)`. Theorem 1.2 reduces the quadratic law to finitely many orbits of `j -> S_j` under a lower bound for counts in longer intervals. Theorem 1.1 proves it in any base `b` assuming `P(x,c H(x)^2) -> infinity` for some positive `c < 2(b-1)/(2b-1)`.

Theorem 5.1 in base ten gives `a(n) = o(n^2)` and `S_n = O(n^2)` assuming one prime in each sufficiently late interval of length `33 H(x)^2/25`. The additional assumption `P(x,epsilon H(x)^3)/H(x) -> infinity` for every fixed positive `epsilon` gives `S_n ~ n^2/2`. The unconditional asymptotic remains open.

Run `python3 checks/mantissa.py` to reproduce the directed lower bounds in Section 5.4. All 4,501 grid points reach the cap by iteration 210, where the row sum is 32,182,150,000.

[Section 6](boundaries.pdf#page=7) gives an unconditional [ranked inequality](ranked.tex) in terms of gaps along the actual concatenation intervals. Theorem 6.2 gives limiting exponents on finitely many orbits under its two bounds. In base ten, Corollary 6.3 gives `S_N = N^2/2 + O(N^(2-delta))` for some `delta > 0` if each sufficiently late interval of length `33 H(x)^2/25` contains a prime and each of length `H(x)^(3-epsilon)` contains at least `H(x)` primes for some fixed `0 < epsilon < 1`.

## Results of the main paper

- In every integer base, the lexicographically least sequence exists and is a computable permutation with computable inverse. Both are asymptotic to the identity in natural density.
- Write `S_j = a(1) + ... + a(j)` and `v_j = a(S_j)`. Both the average of `max(v_j − S_j, 0)` over the first R blocks and its maximum through position R are at least a constant times `log R / log log R` for large R. We sieve a growing number of consecutive blocks using Ford’s divisor estimates for shifted primes, the large sieve and Weil’s bound for quadratic character sums.
- The boundaries are uniformly distributed modulo every power of two. For odd moduli their distribution is determined by that of `S_i - a(i)(a(i)+1)/2`.
- The quadratic law `S_N ~ N^2/2` holds exactly when the sum of endpoint values through position N is `o(N^2)`. Theorem 3.4 characterizes the smaller error `o(N^(3/2))` by mean absolute convergence of the endpoint ratios to one.
- A uniform prime-gap estimate `O((log x)^k)` with `1 <= k < 2` suffices for the quadratic law. Section 5 also treats the critical exponent. The unconditional quadratic law for primes remains open.

## Exact checks

Run from this directory with Python 3.8 or later and PARI/GP.

```sh
python verify.py
python verify_modular.py
python verify_transfer.py
gp -fq -s 256M prime_runs.gp > runs.txt
```

[verify.py](verify.py) checks the [Lucas certificates](prime_runs_certs.txt) for the 11 complete blocks in the first 76 entries and verifies 416 rejected choices. [verify_modular.py](verify_modular.py) and [verify_transfer.py](verify_transfer.py) test the identities on that prefix and on synthetic permutations, including 703,395 checks of the block polynomial in Section 4 and 41,013 sums for the case `q = 1` modulo the test prime.

[prime_runs.gp](prime_runs.gp) independently constructs the first 120 blocks with PARI's rigorous `isprime`. Each output row contains the block index, final position, block length, endpoint value and entire prime. The computation reaches position 7471 after rejecting 92,101 unused candidates. The longest prime has 756 digits at block 74. The last prime has 460 digits and ends in 7571.

The first 76 entries and first 51 block primes agree with the [A231206 table](https://oeis.org/A231206/b231206.txt) and [A231207 table](https://oeis.org/A231207/b231207.txt).
