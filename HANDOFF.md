# Research handoff

The four source pull requests below each have an open mathematical question. Keep each one open until every conjecture in its scope has a proof. The five PDF manuscripts here give paper proofs, including the stated finite calculations and named external theorems. The root [sequence index](README.md) records their proved ranges.

Start from the branch `research/consolidated-paper-proofs` or its merged revision. Each numbered heading links to the source discussion and each snapshot points to the exact draft used here. Check subsequent changes on those discussions before continuing. Run the commands in each paper's README from its own directory. Rebuild changed sources twice with `pdflatex -halt-on-error`, inspect the PDFs, and update the corresponding result lines and data together.

## [16](https://github.com/dongxuelian2/oeis-papers/pull/16) · Decimal squares

[Source snapshot](https://github.com/dongxuelian2/oeis-papers/tree/30058a50933411e8fa2906b13f64b60d6c84ab9f/papers/A006716) · [Paper](papers/A006716/main.pdf) · [Checks](papers/A006716/README.md)

**Open question.** Are there only finitely many squares with digits in `{1,4,9}`? Theorem 2.3 settles all roots with at most 24 nonzero digits, including the proposed weight 18. All six units digits give the same 17 roots in total as A027675. The carry bound controls each fixed weight. Theorem 5.1 covers a bounded number of periodic pieces with periods at most 376. A general argument still has to handle unbounded weight and unrestricted digit patterns. For larger periods the cyclotomic squarefreeness condition in Section 5 is the first check.

**Next finite search.** The optional [patch](papers/A006716/weight26.patch) changes the split from 8 + 16 to 9 + 17 and the overlap from four digits to five. It leaves the default weight-24 certificate intact. From `papers/A006716` in a POSIX shell with Boost headers, GNU patch and an OpenMP compiler, run

```sh
work=$(mktemp -d)
tr -d '\r' < verify_sparse.cpp > "$work/base.cpp"
tr -d '\r' < weight26.patch | patch -o "$work/weight26.cpp" "$work/base.cpp"
g++ -O3 -std=c++17 -Wall -Wextra -fopenmp "$work/weight26.cpp" -o "$work/weight26"
"$work/weight26" 0
OMP_NUM_THREADS=3 "$work/weight26" 781293 > "$work/weight26.log"
```

The leading search reached 983,920 prefixes and 215,314,570 overlap pairs. The ninth gap has maximum 9. The interrupted join produced zero completed units rows, so restart all six. Reserve several GB of memory. A single digit argument runs one branch. Save each completed branch's `cuts`, `matches`, `checked` and `roots`, and compare the roots with Theorem 2.3. A mismatch signals a new candidate or a verification error. Check every candidate by direct squaring. Extend the theorem only after all six branches agree with the proposed list and the coverage proof reflects the new split.

### A087354 · Least squares formed from square blocks

[Paper](papers/A087354/minima.pdf) · [Checks](papers/A087354/README.md) · [Certified rows](papers/A087354/b087354.txt)

The length bound is `floor((5n+118)/4)` for all positive indices. The table ends at 45. A search found the following **candidate** for row 46. Its square has 47 digits and the two-digit block `36` starts at position 15 from the left. Length 46 is excluded by A006716. Minimality within length 47 remains to be checked.

From `papers/A087354`, run

```sh
work=$(mktemp -d)
g++ -O3 -std=c++17 -Wall -Wextra verify_extra.cpp -o "$work/extra"
cp b087354.txt "$work/row46.txt"
printf '%s\n' '46 14114199944414369411494491914191119149114911441' >> "$work/row46.txt"
"$work/extra" --check 46 < "$work/row46.txt"
```

The candidate root is `118803198376198481079479`. The check searches both ends up to and including that root. If a smaller value is reported, replace the trial row and confirm it. Next, `"$work/extra" --find 48` tests length 48 for row 47. A zero result would require a search with more than one extra digit. For lengths above 48 extend the arithmetic bounds and the independent exclusion of length `n` before extending the table.

## [33](https://github.com/dongxuelian2/oeis-papers/pull/33) · Lucas–Pell square indices

[Source snapshot](https://github.com/dongxuelian2/oeis-papers/tree/55e5115bf808018ab1f8da0f121ac2c4c5312264/papers/A060405) · [Paper](papers/A060405/main.pdf) · [Checks](papers/A060405/README.md)

**Open question.** Is 3 the unique nonnegative index with `L_n + P_n` square? With `D=lcm(1,...,2310000)`, the remaining indices have `n = r + kD` for `r = 3, -3, -1`, `k >= 1` and `n < 2^(10^36)`. The lower exclusion uses Theorem 1.1. The upper exclusion uses the explicit box inequality specified in Proposition 4.1. The first place to audit the upper bound is the passage from the successive minima to a separated exterior power in Section 5.

For a global argument, begin with the [variable-prime tests](https://github.com/dongxuelian2/oeis-papers/blob/55e5115bf808018ab1f8da0f121ac2c4c5312264/papers/A060405/variable-primes.md) and the [limits of fixed local tests](https://github.com/dongxuelian2/oeis-papers/blob/55e5115bf808018ab1f8da0f121ac2c4c5312264/papers/A060405/shifted-dyadic-descent.md). A finite list of periods leaves translates of the anchors. One precise target is to produce a Jacobi obstruction for every surviving nonzero lift in Lemma 3.1 uniformly in the next prime power. Increasing the numerical cutoff alone improves the lower bound.

## [12](https://github.com/dongxuelian2/oeis-papers/pull/12) · Mountain concatenations

[Source snapshot](https://github.com/dongxuelian2/oeis-papers/tree/7789c60436a2f3f8a22bdc0e64f0c4f3e8a1bb9b/papers/A077187) · [Earlier reductions](https://github.com/dongxuelian2/oeis-papers/blob/7789c60436a2f3f8a22bdc0e64f0c4f3e8a1bb9b/papers/A077187/research/HANDOFF.md) · [Paper](papers/A077187/main.pdf) · [Checks](papers/A077187/README.md)

**Open question.** Does every prime other than 2 and 5 divide a decimal mountain? Use Section 6 with `ord_p(10)=uv`, where `u` is supported on 2 and 5. The cases `u | 20` and `v <= 99` are settled for all exponents allowed there. The finite calculation for the latter used 597 cyclotomic norms. Theorem 1.2(3) bounds the exceptional primes for each fixed `v` in its families. The density argument in Section 5 invokes the extended Riemann hypothesis for Dedekind zeta functions.

The hard case is simultaneous vanishing of `U(m)` and `V(m)` modulo the actual prime. First separate the characteristic-zero resultant in Section 7 from its reduction in Section 8. A nonzero integer norm gives a finite set of prime divisors for each fixed triple. Resolving the universal question requires controlling those surviving primes as the order varies, or finding a mountain directly from the layer quadratics when the translation vanishes. For a finite extension, start with `python3 verify_drift.py 101 101` and preserve the checks on exact order and both translation coordinates.

## [35](https://github.com/dongxuelian2/oeis-papers/pull/35) · Self-describing prime runs

[Source snapshot](https://github.com/dongxuelian2/oeis-papers/tree/8c33eb2c50e23e244394049fa1484067fc179c1f/papers/A231206-A231207) · [Paper](papers/A231206-A231207/main.pdf) · [Checks](papers/A231206-A231207/README.md)

**Open question.** Prove `S_R ~ R^2/2` unconditionally for the greedy prime target. The permutation theorem, modular identities and lower bounds for positive jumps are unconditional. The first 120 decimal blocks reach position 7,471.

Start from Section 3. With `v_j=a(S_j)`, it suffices to show that `V(R)=sum_{S_j <= R} v_j` is `o(R^2)`. The charging argument in Section 5 handles a uniform prime-gap exponent strictly below two. At exponent two it gives an upper bound of order `R^2 (log R)^2`. A possible improvement is to bound the total contribution of the actual prefix intervals whose successful suffixes have already been used. An estimate averaged over those intervals could address the quadratic law directly. Keep the prime-gap hypothesis explicit in any application of the conditional result.
