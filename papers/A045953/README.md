# Counting squares obtained by inserting a block of digits

Haoze Tian (Tongji University) and Daoyu Dong (University of Electronic Science and Technology of China)

[Paper](main.pdf) · [LaTeX](main.tex) · [OEIS A045953](https://oeis.org/A045953) · [Lean proof](Insertion.lean) · [OEIS review notes](oeis.txt) · [Exact checks](verify.py)

For example, inserting `02` between the digits of 95 gives $95^2=9025$. Write $C(k)$ for the number of $k$-digit terms. Following the entry, count 0 and 1 at $k=1$.

**Theorem 1.1.** Ianakiev's proposed equality $C(k)=2k$ holds exactly for $1\le k\le13$. There are **27** terms at 14 digits, [indices 183 through 209](b045953.txt#L183-L209). Every $k\ge14$ has $C(k)<2k$.

The proof combines a short real interval with a residue calculation, as in the [decimal concatenation argument](https://github.com/ddy314/decimal-fraction-concatenation-conjecture/blob/08a0fcbb591822623fa9146c7701ed810dec1fff/proofs/a2-ray24-fourth-root.md). Matching the left end leaves three possible prefixes, and matching the right end gives four idempotents modulo $10^t$. The smaller mixed root $r_t$ repeats for the first time at $r_{12}=r_{13}=81787109376$. This duplicates two candidates. The extra candidate $89918212890625$ fits precisely at $k=14$.

Let $Z_k$ count consecutive repetitions among $r_1,\ldots,r_{k-1}$. The elementary proof gives $C(k)\le2k-Z_k$ for $k\ge14$. Section 4 applies the $p$-adic Subspace Theorem to show $C(k)=2k-2Z_k+o(k)$.

## Tables and verification

- [First 10,000 terms](b045953.txt), indexed from 1.
- [Counts for 1 through 1,000 digits](counts.txt).

Run `python3 -B verify.py` to check both files, or add `--write` to regenerate them. The script tests all integers of two through six digits. It also lifts roots one digit at a time and tests the decimal strings through 120 digits, independently of the CRT computation and four candidate tests. With `--table PATH` it compares to [Zumkeller's first 100 terms](https://oeis.org/A045953/b045953.txt). Build the paper with two passes of `pdflatex main.tex`.

### Lean verification

The Lean proof starts from the digit insertion rule. For every `k >= 2`, `Insertion.values_iff` proves that the enumeration finds exactly the qualifying integers. The theorem `Insertion.initial_counts` checks the first 14 counts, and `Insertion.counterexample` certifies a list of 27 distinct 14-digit terms. [Section 3 of the paper](main.pdf#page=2) proves the strict deficit at every greater length.

Run from this directory using the pinned [Lean and Mathlib environment](../A265432/lean/).

```sh
cd ../A265432/lean
lake exe cache get
lake env lean ../../A045953/Insertion.lean
```
