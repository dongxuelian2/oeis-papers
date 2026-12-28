# When prefixing a power of ten preserves a square

Qichao Wang and Daoyu Dong

[Paper](main.pdf) · [LaTeX](main.tex) · [OEIS A247264](https://oeis.org/A247264) · [Lean proof](FirstNewTerm.lean) · [OEIS review notes](oeis.txt) · [Algorithm](prefixes.py) · [Checks](verify.py)

For a fixed $n$, prefix the decimal square $v^2$ by a 1 followed by $n$ zeros. A247264 asks for the least positive $v$ with nonzero final digit for which the result is again a square.

The first six values on OEIS end at $n=5$. The next one is
$$
a(6)=5^{619}\left|5^{935}-2^{2171}\right|.
$$
It has 1084 digits. The next three roots have 1491, 744 and 10040 digits.

**Exact table.** In [indices.txt](indices.txt) each row $n,s,j$ encodes the value
$$
a(n)=\left|5^{j+1}-2^s5^{s+1-j}\right|,\qquad 0\le n\le1000.
$$
The square has $s+2-n$ digits. The [first ten values](expanded.txt) are also given in full.

**Proof.** The factorization of the difference of the two squares converts the digit condition into a two-sided interval for the error of a rational approximation. Theorem 2.1 gives the exact first denominator from two adjacent convergents of $\log 10/\log 25$. At $n=6$ one must also consider their sum. Theorems 3.1 and 4.1 give the two growth rates in terms of the irrationality exponent and prove polynomial bit complexity in $n$ for the compact answer. The argument adapts the decimal concatenation project's [continued fraction test](https://github.com/ddy314/decimal-fraction-concatenation-conjecture/blob/08a0fcbb591822623fa9146c7701ed810dec1fff/proofs/a2-ray24-digit-transport-crt.md) and [logarithmic estimates](https://github.com/ddy314/decimal-fraction-concatenation-conjecture/blob/08a0fcbb591822623fa9146c7701ed810dec1fff/proofs/a2-ray24-rotated-gram.md).

**Related sequences.** Theorem 1.1 parametrizes all the roots and gives a density per digit length. The [A242268 table](b242268.txt) has all 704 entries below $10^{1000}$, sorted numerically. The [original file](https://oeis.org/A242268/b242268.txt) contains 103 entries. Its six descending pairs start at indices 52, 58, 64, 69, 74 and 79.

## Verification

Run `python3 -B verify.py` to check all compact expressions at two fixed precisions and the first ten minima by an independent integer search. Use `--write` to regenerate all three files. The calculations use Python's integer arithmetic throughout.

For the external comparison add `--tables DIRECTORY` with [b242268](https://oeis.org/A242268/b242268.txt), [b247261](https://oeis.org/A247261/b247261.txt), [b247262](https://oeis.org/A247262/b247262.txt), [b247263](https://oeis.org/A247263/b247263.txt) and [b247312](https://oeis.org/A247312/b247312.txt). The last four tables matched in their original order. Two passes of `pdflatex main.tex` rebuild the manuscript.

### Lean verification

The theorem `PrefixSix.least` checks the full decimal condition and minimality at $n=6$. For each of the 2167 possible square lengths up to the target, it suffices to test the two powers of 25 bracketing a scaled power of ten. Run from this directory using the pinned [Lean and Mathlib environment](../A265432/lean/).

```sh
cd ../A265432/lean
lake exe cache get
lake env lean ../../A247264/FirstNewTerm.lean
```
