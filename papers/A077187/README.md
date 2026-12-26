# A077187 · Prime divisors of mountain concatenations

[Manuscript](main.pdf) · [LaTeX](main.tex) · [OEIS A077187](https://oeis.org/A077187)

Write the integers from 1 up to `k` and back to 1 in a fixed base `b`. For a prime `p` coprime to `b`, let `W(p)` consist of the heights `k` where the resulting integer is divisible by `p`.

For every fixed `J`, the primes satisfying both `(p−1)/ord_p(b) ≤ J` and `lower density of W(p) = 0` have density zero among all primes. Two local valuation conditions produce independent splitting fields for the quadratics associated with different digit lengths. Chebotarev's theorem then bounds the exceptional density.

Section 5 removes the index restriction using Wagstaff's near-primitive-root densities under the extended Riemann hypothesis for Dedekind zeta functions. With this input, the nonzero entries of A077187 have density one.

In base 10 write `ord_p(10) = uv` with `u` supported on 2 and 5 and `gcd(v,10) = 1`. Sections 6–8 prove positive lower density for every prime with `u | 20` or `v ≤ 99`. The second range allows both exponents in `u` to grow arbitrarily. For each `v` in the infinite families of Theorem 1.2(3), a nonvanishing theorem for cyclotomic resultants reduces the possible exceptions to an explicit finite set. For example, this applies to every `v = 3^a w^d q^e` with primes `7 ≤ w < q`, `q > 103`, `a ≥ 0` and `d,e ≥ 1`. The proof compares two local periods, interchanges the primes and uses the duplication identity for Gauss sums in the final case.

The pointwise question asks whether every prime other than 2 and 5 divides a decimal mountain.

## Arithmetic checks

Run `python3 check_layers.py` to compare the recurrence with 1,000 direct concatenations per base for bases 2 through 16 and to reproduce the two valuations in Remark 3.3. The proof works with arbitrarily large auxiliary primes and digit lengths.

Run `python3 verify_periods.py` with [python-flint](https://pypi.org/project/python-flint/) to check the polynomial identities, exceptional poles and three integer polynomials in Lemma 7.4.

Run `python3 verify_drift.py 1 99` with python-flint and [gmpy2](https://pypi.org/project/gmpy2/) for the finite part of Theorem 1.2. The script computes 597 cyclotomic norms and checks the surviving orders by modular exponentiation and gcds. Each output row gives `v`, the number of triples, the maximum and total binary lengths of the norms, and their sum modulo `1000000007`. The two integer arguments give an inclusive range, so individual rows can be checked separately.
