# A077187 · Prime divisors of mountain concatenations

[Manuscript](main.pdf) · [LaTeX](main.tex) · [OEIS A077187](https://oeis.org/A077187)

Write the integers from 1 up to `k` and back to 1 in a fixed base `b`. For a prime `p` coprime to `b`, let `W(p)` consist of the heights `k` where the resulting integer is divisible by `p`.

For every fixed `J`, the primes satisfying both `(p−1)/ord_p(b) ≤ J` and `lower density of W(p) = 0` have density zero among all primes. Two local valuation conditions produce independent splitting fields for the quadratics associated with different digit lengths. Chebotarev's theorem then bounds the exceptional density.

Section 5 removes the index restriction using Wagstaff's near-primitive-root densities under the extended Riemann hypothesis for Dedekind zeta functions. With this input, the nonzero entries of A077187 have density one.

In base 10 write `ord_p(10) = uv` with `u` supported on 2 and 5 and `gcd(v,10) = 1`. Sections 6–8 prove positive lower density for every prime with `u | 20` or `v ≤ 149`. The second range allows both exponents in `u` to grow arbitrarily. For each `v` in the infinite families of Theorem 1.2(3), a nonvanishing theorem for cyclotomic resultants reduces the possible exceptions to an explicit finite set. For example, this applies to every `v = 3^a w^d q^e` with primes `7 ≤ w < q`, `q > 103`, `a ≥ 0` and `d,e ≥ 1`. The proof compares two local periods, interchanges the primes and uses the duplication identity for Gauss sums in the final case.

The [supplement](drift.pdf) ([LaTeX](drift.tex)) gives local nonvanishing criteria in Theorems 1.1 and 6.1. Theorem 9.1 works directly modulo the target prime. Put `r = ord_p(10)` and `t = v/gcd(v,9)`. When `t=q` is prime, `ord_q(10)=q-1` and `gcd(r/q,q-1)=1`, the number of primes up to `X` with zero lower density of divisible mountains is `O(X^(1/3)/(log X)^(2/3))`.

[Theorem 10.1](drift.pdf#page=14) bounds the number of primes through `X` with zero lower density of witnesses by `O(X log log X / log^2 X)` across all decimal orders. [The proof](layer-count.tex) uses bounded-degree number field `abc` and the Dedekind zeta zero theorem at the cited revision. [Proposition 11.1](drift.pdf#page=16) gives a [trace test and a single-sign test](period-trace.tex) for the characteristic-zero resultant, including a case where every embedding loses one of the two period sums.

The pointwise question asks whether every prime other than 2 and 5 divides a decimal mountain.

## Arithmetic checks

Run `python3 check_layers.py` to compare the recurrence with 1,000 direct concatenations per base for bases 2 through 16 and to reproduce the two valuations in Remark 3.3. The proof works with arbitrarily large auxiliary primes and digit lengths.

Run `python3 verify_periods.py` with [python-flint](https://pypi.org/project/python-flint/) to check the polynomial identities, exceptional poles and three integer polynomials in Lemma 7.4.

Run `python3 verify_drift.py 1 149` with python-flint and [gmpy2](https://pypi.org/project/gmpy2/) for the finite part of Theorem 1.2. The script computes 1,494 cyclotomic norms and checks the surviving orders by modular exponentiation and gcds. Each output row gives `v`, the number of triples, the maximum and total binary lengths of the norms, and their sum modulo `1000000007`. The two integer arguments give an inclusive range, so individual rows can be checked separately. The [20 rows for 101 through 149](records/drift101-149.txt) give 897 additional norms beyond the original range. Run `python3 verify_drift.py 101 149` to reproduce them.

For the supplement, `python3 checks/mountain_local.py` uses SymPy for the low-degree polynomial checks. Run `python3 checks/mountain_full.py` with standard Python to compare the full-period formulas with the layer transformations. The [recorded sample](records/mountain_full.txt) covers 14 parameter sets and 1,934,700 layers.
