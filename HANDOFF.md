# Research handoff

The four source pull requests below each have an open mathematical question. Keep each one open until every conjecture in its scope has a proof. The five paper groups include supplements, finite calculations and references to external theorems. The [sequence index](README.md) records the proved ranges. The proposed classification of A060405 is listed separately for review.

Start from the branch `research/consolidated-paper-proofs` or its merged revision. Each numbered heading links to the source discussion and each snapshot points to the exact draft used here. Check subsequent changes on those discussions before continuing. Run the commands in each paper's README from its own directory. Rebuild changed sources twice with `pdflatex -halt-on-error`, inspect the PDFs, and update the corresponding result lines and data together.

## [16](https://github.com/dongxuelian2/oeis-papers/pull/16) · Decimal squares

[Source snapshot](https://github.com/dongxuelian2/oeis-papers/tree/30058a50933411e8fa2906b13f64b60d6c84ab9f/papers/A006716) · [Paper](papers/A006716/main.pdf) · [Checks](papers/A006716/README.md)

**Open question.** Are there only finitely many squares with digits in `{1,4,9}`? The [supplement](papers/A006716/weight.pdf) classifies all roots with at most 27 nonzero digits and all squares of up to 54 digits. Each of the six units classes gives exactly the corresponding roots in the 17-element list. Theorem 1.1 improves the weight bound by using the semicircle restriction on digit positions. Theorem 4.1 bounds the length linearly in the sum of the periods for a fixed number of pieces with admissible periods.

[Theorems 6.1 and 7.1](papers/A006716/weight.pdf#page=7) bound the unrestricted root count through `X` by `O_epsilon(X^((3/4) log_10 3 + epsilon))` and reduce the period check to pairwise gcds. The counting argument leaves the possibility of isolated roots in arbitrarily large digit lengths.

**Next steps.** To treat new periods, look for a prime outside `{3,487,56598313}` with `ord_p(10) | d` and `10^(p-1) = 1 (mod p^2)`. Theorem 3.1 forces such a prime in any rational square obstruction. Finiteness for words of unbounded weight and arbitrary digit patterns remains open.

**Search.** The [recorded branches](papers/A006716/records/) and [build instructions](papers/A006716/README.md) cover weights 24, 26 and 27. For a larger search, change the low cutoff to 19 with nine leading nonzero digits and five digits of overlap. Check all six units classes and compare the roots by direct squaring. The completed weight-27 search used 983,920 leading prefixes and 215,314,570 pairs.

### A087354 · Least squares formed from square blocks

[Paper](papers/A087354/minima.pdf) · [Checks](papers/A087354/README.md) · [Certified rows](papers/A087354/b087354.txt)

The length bound is `floor((5n+118)/4)` for all positive indices. The table ends at 46. The two-sided search with inclusive root bound `118803198376198481079479` gives the minimum at row 46, with block `36` starting at position 15. Section 4 constructs a common prefix for a finite family of square suffixes coprime to 10 and gives arbitrarily long arithmetic progressions of words split into square blocks.

From `papers/A087354` run

```sh
work=$(mktemp -d)
g++ -O3 -std=c++17 -Wall -Wextra verify_extra.cpp -o "$work/extra"
"$work/extra" --check 46 < b087354.txt
"$work/extra" --find 48
```

The last command tests length 48 for row 47. Length 47 is excluded by A006716. A zero result calls for a search with at least two extra digits. For lengths above 48 extend the arithmetic bounds in the verifier.

## [33](https://github.com/dongxuelian2/oeis-papers/pull/33) · Lucas–Pell square indices

[Source snapshot](https://github.com/dongxuelian2/oeis-papers/tree/55e5115bf808018ab1f8da0f121ac2c4c5312264/papers/A060405) · [Paper](papers/A060405/main.pdf) · [Checks](papers/A060405/README.md)

**Open question.** Is 3 the unique nonnegative index with `L_n + P_n` square? With `D=lcm(1,...,3200000)`, the remaining indices have `n = r + kD` for `r = 3, -3, -1`, `k >= 1` and `n < 2^(10^36)`. The lower exclusion uses Theorem 1.1. The upper exclusion uses the explicit box inequality specified in Proposition 4.1. The first place to audit the upper bound is the passage from the successive minima to a separated exterior power in Section 5.

**Proof proposal.** The [three-level Witt argument](papers/A060405/square-index.pdf) ([source](papers/A060405/square-index.tex)) proposes `n < 2^3280000`, which would overlap even the original sieve through 2,310,000. Section 5 reduces the upper bound to Proposition 5.1. Check the hypotheses of the interpolation and height estimates in Sections 6–7, the lower bound for a common corner in Section 8 and the two cuts in Section 9. The [arithmetic check](papers/A060405/checks/lucas.py) evaluates the constants. The full argument awaits independent review.

The expanded argument tracks the common powers through the two cuts, the denominator factors in Taylor translation, the cancellation in the pencil estimate and the grid for the simultaneous corner. The [last page](papers/A060405/square-index.pdf#page=20) reconciles the two sieve counts through 2,310,000.

The [variable-prime tests](https://github.com/dongxuelian2/oeis-papers/blob/55e5115bf808018ab1f8da0f121ac2c4c5312264/papers/A060405/variable-primes.md) and [limits of fixed local tests](https://github.com/dongxuelian2/oeis-papers/blob/55e5115bf808018ab1f8da0f121ac2c4c5312264/papers/A060405/shifted-dyadic-descent.md) describe a separate local approach. A finite list of periods leaves translates of the anchors.

## [12](https://github.com/dongxuelian2/oeis-papers/pull/12) · Mountain concatenations

[Source snapshot](https://github.com/dongxuelian2/oeis-papers/tree/7789c60436a2f3f8a22bdc0e64f0c4f3e8a1bb9b/papers/A077187) · [Earlier reductions](https://github.com/dongxuelian2/oeis-papers/blob/7789c60436a2f3f8a22bdc0e64f0c4f3e8a1bb9b/papers/A077187/research/HANDOFF.md) · [Paper](papers/A077187/main.pdf) · [Checks](papers/A077187/README.md)

**Open question.** Does every prime other than 2 and 5 divide a decimal mountain? Use Section 6 with `ord_p(10)=uv`, where `u` is supported on 2 and 5. The cases `u | 20` and `v <= 149` are settled for all exponents allowed there. The finite calculation for the latter used 1,494 cyclotomic norms. Theorem 1.2(3) bounds the exceptional primes for each fixed `v` in its families. The density argument in Section 5 invokes the extended Riemann hypothesis for Dedekind zeta functions.

[Theorem 10.1](papers/A077187/drift.pdf#page=14) gives `O(X log log X / log^2 X)` exceptional primes through `X` using the cited number field `abc` and Dedekind zeta theorems. [Proposition 11.1](papers/A077187/drift.pdf#page=16) gives two tests for nonvanishing in characteristic zero.

The hard case is simultaneous vanishing of `U(m)` and `V(m)` modulo the actual prime. First separate the characteristic-zero resultant in Section 7 from its reduction in Section 8. A nonzero integer norm gives a finite set of prime divisors for each fixed triple. Resolving the universal question requires controlling those surviving primes as the order varies, or finding a mountain directly from the layer quadratics when the translation vanishes. The [supplement](papers/A077187/drift.pdf) gives further families in Theorems 1.1 and 6.1. Section 9 replaces the norm by three nonzero integers in the complete-cycle case. A next step is to control the primes dividing all three which have the required order. The next finite row is `python3 verify_drift.py 151 151`.

## [35](https://github.com/dongxuelian2/oeis-papers/pull/35) · Self-describing prime runs

[Source snapshot](https://github.com/dongxuelian2/oeis-papers/tree/8c33eb2c50e23e244394049fa1484067fc179c1f/papers/A231206-A231207) · [Paper](papers/A231206-A231207/main.pdf) · [Checks](papers/A231206-A231207/README.md)

**Open question.** Prove `S_R ~ R^2/2` unconditionally for the greedy prime target. The permutation theorem, modular identities and lower bounds for positive jumps are unconditional. The first 120 decimal blocks reach position 7,471.

The [boundary supplement](papers/A231206-A231207/boundaries.pdf) uses `H(x)=log x/log log x`. Under Hypothesis W it reduces the law to finitely many orbits. In base ten a prime in every sufficiently late interval of length `33 H(x)^2/25` forces `a(n)=o(n^2)` and reduces the sum to the ends of blocks whose length comes from an ordinary position. A second count at width `epsilon H(x)^3` gives the asymptotic. Section 2 gives an unconditional truncated bound with an explicit sum over deficient intervals.

[Section 6](papers/A231206-A231207/boundaries.pdf#page=7) bounds the sorted tail using gaps on actual prefixes. Theorem 6.2 assigns a limiting exponent to each retained orbit. Corollary 6.3 gives a power saving under two uniform decimal prime counts.

**Next step.** Estimate the contribution of deficient intervals among the actual greedy prefixes. For the ordinary indices in Section 5.5 it suffices under the first count to prove the density-zero criterion (24) for every fixed positive threshold.
