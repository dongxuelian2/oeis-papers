# How many ways can a decimal integer split into two squares?

Qichao Wang and Daoyu Dong

[Paper](main.pdf) · [LaTeX](main.tex) · [Lean proof](CutBound.lean) · [OEIS review notes](oeis.txt) · [Common table](b192993.txt) · [Search counts](counts.txt)

The two cuts $1\mid64$ and $16\mid4$ both split 164 into nonzero squares. Can a number have three cuts? In 2026 Zhuorui He conjectured that [A192993](https://oeis.org/A192993), which requires at least two cuts, equals [A038670](https://oeis.org/A038670), which requires exactly two. [A193095](https://oeis.org/A193095) counts the cuts.

**Theorems.** Every integer has at most five cuts, and one coprime to 5 has at most four. Call an integer primitive if its last digit is nonzero. Only finitely many primitive integers can have four or more cuts. For any $\varepsilon>0$, the counts up to $X$ with at least two, three and four cuts are respectively $O_\varepsilon(X^{1/4+\varepsilon})$, $O_\varepsilon(X^{1/8+\varepsilon})$ and $O(\log X)$. The [previous six-cut bound](https://github.com/lefttosolve2/open-math-agents/blob/main/reductions/oeis-a192993.R3.lean) is due to OnyxZeroCool.

**Exactly two cuts.** The number of primitive integers up to $X$ with exactly two cuts at fixed distance $g$ is asymptotic to $\kappa_g(\log_{10} X)^2$ for odd $g$ and $\kappa_g\log_{10} X$ for even $g$. The paper gives the constants explicitly, with $\kappa_1=0.7808204951\ldots$. Allowing the distance to vary gives more than any fixed power of $\log X$ examples.

**A possible third cut.** For fixed $g$ only finitely many primitive integers can have three cuts whose two largest widths differ by $g$. For even $g$ this holds for any two of the widths. For odd $g$ an infinite family with widths $m,m+g,k$ would require $m/\log_{10}N\to0$ and $k/\log_{10}N\to1$.

**Computer-assisted results.** The number of cuts is at most two below $10^{48}$, at most three below $10^{100}$ and at most four below $10^{1000000}$. If four occur in the last range, the two shortest suffixes have lengths of opposite parity. For any integer with five cuts, the three shortest suffixes have even, odd and even lengths in that order. The common table gives all 19,804 terms below $10^{23}$. The global two-cut conjecture remains open.

## How the proofs work

The sizes of square prefixes force cuts of matching parity apart. Three square suffixes agree up to signs at 2 and 5. Keeping track of the power of 5 dividing the whole number gives the opposing bound that excludes six cuts.

For the finiteness theorem, the [product estimate at three places](https://github.com/ddy314/decimal-fraction-concatenation-conjecture/blob/08a0fcbb591822623fa9146c7701ed810dec1fff/proofs/a2-special-denominators.md#a2-g19) from the decimal fraction concatenation project first restricts the limiting ratios of the four suffix lengths to the total length. They must be $0,b,1-b,1$ with $0<b<1/2$. Eight quadratic expressions in the roots then give a strict inequality in the Subspace Theorem. Applying it again on the resulting hyperplane eliminates the last possibility. The theorem gives no numerical cutoff for the last possible exception.

For three cuts we count the triples of prefix roots, the triples of suffix roots and the two outer roots separately. A lattice count using Poisson summation and the Subspace Theorem controls the first two counts. Factoring a difference of squares or solving a quadratic norm equation bounds the number of integers per choice. For $D$-digit integers the proportion of triples of cut positions realized by at least one integer tends to zero. If the shortest prefix has length at least $\delta D$ for a fixed $\delta>0$, only $O_\delta(D^2)$ triples can occur.

If the widths are $m,m+g$ and $\log_{10} N-m+7g\le m/45$, then for every sufficiently large primitive $N$ these are the only cuts. The proof uses nine quartic monomials. At fixed $g$, the remaining count comes from a difference of squares for even $g$ and a Pell equation for odd $g$. For example, $1849631297031640625$ splits as $136^2\mid5594375^2$ and $43^2\mid25125625^2$.

To handle a fixed odd distance and a potential third cut, the Pell representation gives a useful expansion of the additional root. For a shorter suffix we expand at infinity. For a longer one we expand at 5. Each expansion gives an exponentially small linear form, and a valuation comparison excludes the resulting polynomial identities.

For the larger family, set both outer blocks equal to 16. Choosing paired cyclotomic factors of $10^n-1$ and $10^n+1$ gives distinct integers with cuts at widths $2$ and $2n$. A valuation at 101 rules out every odd width, and the spacing of square prefixes rules out the remaining even widths. This construction is elementary.

For the finite search, two equal-parity widths followed by two wider cuts lead to

$$
2^a h\equiv\pm\sqrt{-1}\,x\pmod{5^d},\qquad
0<x<2^a,\qquad 0<h<10^{0.525+0.63d-0.37a}/\sqrt2.
$$

A [continued fraction test](https://github.com/ddy314/decimal-fraction-concatenation-conjecture/blob/08a0fcbb591822623fa9146c7701ed810dec1fff/proofs/a2-ray24-digit-transport-crt.md) supplies exact integer inequalities for whole rectangles of exponents. The finite bound through a million digits uses 2,217 such exclusions and 46 direct checks of individual cells.

## Verification

[CutBound.lean](CutBound.lean) proves the uniform bounds of five and four, the equivalence of the width test with decimal digit length, the identity $w(100N)=w(N)$, and the existence of arbitrarily large primitive integers with exactly two cuts. For each $n=303+1212k$ with $k\ge0$, the last construction gives exactly the widths $2$ and $2n$. It uses integer powers throughout. For example, $2^{10}>10^3$ gives $178m<130k+160$ for three widths $m<l<k$ of an odd integer. The proof shares the pinned Lean and Mathlib environment of [A265432](../A265432/lean/). Run these commands from this directory.

```sh
cd ../A265432/lean
lake exe cache get
lake env lean ../../A038670/CutBound.lean
```

From this directory, `python3 -B verify.py` checks examples from both constructions, the Pell representatives and the constant for adjacent widths. It also checks the table and compares its initial segment with a direct enumeration of all concatenations below $10^8$. For the full calculation use a C++20 compiler with 128-bit integers, Boost.Multiprecision, OpenMP and Python with cypari2, gmpy2 and fpylll. The reference run used GCC 16.2.1, PARI 2.19.1, cypari2 2.2.9, gmpy2 2.3.2 and fpylll 0.6.4. The worker counts are adjustable. Keep C++ and Python assertions enabled.

```sh
work=$(mktemp -d)
g++ -O3 -std=c++20 narrow.cpp -o "$work/narrow"
"$work/narrow" > "$work/narrow.txt"
python3 -B wide.py --test -j 4 "$work/wide.txt"
python3 -B verify.py --narrow "$work/narrow.txt" --wide "$work/wide.txt"
python3 -B five.py
python3 -B wide.py --outer -j 4 "$work/outer.txt"
python3 -B verify.py --outer "$work/outer.txt"
python3 -B triples.py "$work"
g++ -O3 -std=c++20 -fopenmp lattice.cpp -o "$work/lattice"
"$work/lattice" --test
OMP_NUM_THREADS=6 "$work/lattice" "$work/P.txt"
OMP_NUM_THREADS=6 "$work/lattice" "$work/S.txt"
python3 -B four.py -j 4
```

- [narrow.cpp](narrow.cpp) enumerates pairs of cuts at distance at most 12, through 36 digits. The search matches 19,652 integers after removing trailing pairs of zeros.
- [wide.py](wide.py) handles the two outer cuts if both successive distances are at least 13. It also completes the table through 23 digits. The full run checks 330 width triples and 1,594,138 root pairs, with 5,452 matches. The `--test` option compares both norm solvers to direct search through $K=10000$.
- [verify.py](verify.py) recovers every cut of all 25,104 distinct matches by integer division and square roots. Add `--write` to the command with both output files to regenerate the table and counts.
- [five.py](five.py) tests $10\le a+d\le400000$. PARI supplies trial rational approximations. Every excluded rectangle passes the integer determinant inequality (6.1). Sixteen tuples survive the individual congruence checks. The width tests leave one tuple and two possible width choices. The final loop excludes all 124,999 possible prefix roots.
- The additional outer-block search for 37 to 48 digits checks 540,480 root pairs and gives 10,595 integers, each with exactly two cuts.
- [triples.py](triples.py) and [boxes.py](boxes.py) partition the other width choices into necessary exclusions and two lattice searches. LLL supplies a trial basis. All changes of basis and bounds on coefficients use exact determinants. Direct enumeration through eight digits checks coverage of 413 prefix triples and 3,608 suffix triples satisfying the valuation conditions.
- [lattice.cpp](lattice.cpp) enumerates both sets of boxes. Its self-test covers all square roots modulo powers of ten through $10^6$ and samples larger prime powers through exponent 24. The prefix and suffix passes scan 48,153,076,803 and 77,059,500,177 coefficient tuples, respectively. Both return zero triples.
- [four.py](four.py) treats 49 through 100 digits using the parity restriction from the million-digit proof. The prefix calculation finds 667 triples of prefixes with the required block lengths. The suffix calculation leaves 15 quadruples of suffixes after the residue tests. Every candidate is excluded.

For external comparison add `--tables DIRECTORY` to the `verify.py` command, with [b192993](https://oeis.org/A192993/b192993.txt), [b038670](https://oeis.org/A038670/b038670.txt) and [b193095](https://oeis.org/A193095/b193095.txt). Both sequence files retrieved on 26 December 2026 contained 5,649 terms. The computed count below $10^{21}$ also equals the 12,262 stated in Corneth's link description. Two passes of `pdflatex main.tex` rebuild the paper.
