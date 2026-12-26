# A077187 · Prime divisors of mountain concatenations

[Manuscript](main.pdf) · [LaTeX](main.tex) · [OEIS A077187](https://oeis.org/A077187)

Write the integers from 1 up to `k` and back to 1 in a fixed base `b`. For a prime `p` coprime to `b`, let `W(p)` consist of the heights `k` where the resulting integer is divisible by `p`.

For every fixed `J`, the primes satisfying both `(p−1)/ord_p(b) ≤ J` and `lower density of W(p) = 0` have density zero among all primes. Two local valuation conditions produce independent splitting fields for the quadratics associated with different digit lengths. Chebotarev's theorem then bounds the exceptional density.

Section 5 removes the index restriction using Wagstaff's near-primitive-root densities under the extended Riemann hypothesis for Dedekind zeta functions. With this input, the nonzero entries of A077187 have density one. The pointwise question asks whether every prime other than 2 and 5 occurs as a divisor in base 10.

Run `python3 check_layers.py` to compare the recurrence with 1,000 direct concatenations per base for bases 2 through 16 and to reproduce the two valuations in Remark 3.3. The proof works with arbitrarily large auxiliary primes and digit lengths.
