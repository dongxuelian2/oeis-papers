# How many ways can a decimal integer split into two squares?

Qichao Wang and Daoyu Dong

[Paper](main.pdf) · [LaTeX](main.tex) · [Lean proof](CutBound.lean) · [Proposed comments](oeis.txt) · [Common table](b192993.txt) · [Search counts](counts.txt)

The two cuts $1\mid64$ and $16\mid4$ both split 164 into nonzero squares. Can a number have three cuts? In 2026 Zhuorui He conjectured that [A192993](https://oeis.org/A192993), which requires at least two cuts, equals [A038670](https://oeis.org/A038670), which requires exactly two. [A193095](https://oeis.org/A193095) counts the cuts.

**Theorems.** Every integer has at most five cuts, and one coprime to 5 has at most four. After removal of trailing pairs of zeros, only finitely many integers can have four or more cuts. For any $\varepsilon>0$, the counts up to $X$ with at least two, three and four cuts are respectively $O_\varepsilon(X^{1/4+\varepsilon})$, $O_\varepsilon(X^{1/8+\varepsilon})$ and $O(\log X)$. The [previous six-cut bound](https://github.com/lefttosolve2/open-math-agents/blob/main/reductions/oeis-a192993.R3.lean) is due to OnyxZeroCool.

**Computer-assisted results.** Every positive integer below $10^{36}$ has at most two cuts. Below $10^{1000000}$ there are at most four. If four occur in this range, the two shortest suffixes have lengths of opposite parity. For any integer with five cuts, the three shortest suffixes have even, odd and even lengths in that order. The common table gives all 19,804 terms below $10^{23}$. The global two-cut conjecture remains open.

## How the proofs work

The sizes of square prefixes force cuts of matching parity apart. Three square suffixes agree up to signs at 2 and 5. Keeping track of the power of 5 dividing the whole number gives the opposing bound that excludes six cuts.

For the finiteness theorem, the [product estimate at three places](https://github.com/ddy314/decimal-fraction-concatenation-conjecture/blob/08a0fcbb591822623fa9146c7701ed810dec1fff/proofs/a2-special-denominators.md#a2-g19) from the decimal fraction concatenation project first restricts the limiting ratios of the four suffix lengths to the total length. They must be $0,b,1-b,1$ with $0<b<1/2$. Eight quadratic expressions in the roots then give a strict inequality in the Subspace Theorem. Applying it again on the resulting hyperplane eliminates the last possibility. The theorem gives no numerical cutoff for the last possible exception.

For three cuts we count the triples of prefix roots, the triples of suffix roots and the two outer roots separately. A lattice count using Poisson summation and the Subspace Theorem controls the first two counts. Factoring a difference of squares or solving a quadratic norm equation bounds the number of integers per choice.

For the finite search, two equal-parity widths followed by two wider cuts lead to

$$
2^a h\equiv\pm\sqrt{-1}\,x\pmod{5^d},\qquad
0<x<2^a,\qquad 0<h<10^{0.525+0.63d-0.37a}/\sqrt2.
$$

A [continued fraction test](https://github.com/ddy314/decimal-fraction-concatenation-conjecture/blob/08a0fcbb591822623fa9146c7701ed810dec1fff/proofs/a2-ray24-digit-transport-crt.md) supplies exact integer inequalities for whole rectangles of exponents. The finite bound through a million digits uses 2,217 such exclusions and 46 direct checks of individual cells.

## Verification

[CutBound.lean](CutBound.lean) proves the uniform bounds of five and four, the equivalence of the width test with decimal digit length, and the identity $w(100N)=w(N)$. It uses integer powers throughout. For example, $2^{10}>10^3$ gives $178m<130k+160$ for three widths $m<l<k$ of an odd integer. The proof shares the pinned Lean and Mathlib environment of [A265432](../A265432/lean/). Run these commands from this directory.

```sh
cd ../A265432/lean
lake exe cache get
lake env lean ../../A038670/CutBound.lean
```

From this directory, `python3 -B verify.py` checks the table and compares its initial segment with a direct enumeration of all concatenations below $10^8$. For the full calculation use a C++20 compiler with 128-bit integers, Python, `cypari2` and `gmpy2`. The reference run used GCC 16.2.1, PARI 2.19.1, cypari2 2.2.9 and gmpy2 2.3.2. The worker count in the second search is adjustable.

```sh
work=$(mktemp -d)
g++ -O3 -std=c++20 narrow.cpp -o "$work/narrow"
"$work/narrow" > "$work/narrow.txt"
python3 -B wide.py --test -j 4 "$work/wide.txt"
python3 -B verify.py --narrow "$work/narrow.txt" --wide "$work/wide.txt"
python3 -B five.py
```

- [narrow.cpp](narrow.cpp) enumerates pairs of cuts at distance at most 12, through 36 digits. The search matches 19,652 integers after removing trailing pairs of zeros.
- [wide.py](wide.py) handles the two outer cuts if both successive distances are at least 13. It also completes the table through 23 digits. The full run checks 330 width triples and 1,594,138 root pairs, with 5,452 matches. The `--test` option compares both norm solvers to direct search through $K=10000$.
- [verify.py](verify.py) recovers every cut of all 25,104 distinct matches by integer division and square roots. Add `--write` to the command with both output files to regenerate the table and counts.
- [five.py](five.py) tests $10\le a+d\le400000$. PARI supplies trial rational approximations. Every excluded rectangle passes the integer determinant inequality (6.1). Sixteen tuples survive the individual congruence checks. The width tests leave one tuple and two possible width choices. The final loop excludes all 124,999 possible prefix roots.

For external comparison add `--tables DIRECTORY` to the `verify.py` command, with [b192993](https://oeis.org/A192993/b192993.txt), [b038670](https://oeis.org/A038670/b038670.txt) and [b193095](https://oeis.org/A193095/b193095.txt). Both sequence files retrieved on 26 December 2026 contained 5,649 terms. The computed count below $10^{21}$ also equals the 12,262 stated in Corneth's link description. Two passes of `pdflatex main.tex` rebuild the paper.
