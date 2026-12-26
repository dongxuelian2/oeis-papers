# Self-describing prime runs

Qichao Wang (Hebei University of Technology) and Daoyu Dong (University of Electronic Science and Technology of China)

[Paper](main.pdf) · [LaTeX](main.tex) · [A231206](https://oeis.org/A231206) · [A231207](https://oeis.org/A231207) · [Original discussion](https://oeis.org/A231206/a231206.pdf)

The successive block lengths of the permutation are its own entries. The first decimal blocks are `(2,3)`, `(1,4,9)`, `(5)`, and `(6,7,8,19)`, giving primes 23, 149, 5 and 67819.

## Results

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
