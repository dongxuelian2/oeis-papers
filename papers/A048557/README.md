# Growth of nested perfect powers and least square extensions

Qichao Wang and Daoyu Dong

[Paper](main.pdf) · [LaTeX](main.tex) · [OEIS review notes](oeis.txt) · [Exact checks](verify.py)

**Growth.** Start with a positive $q$th power and keep extending it to another $q$th power in base $b$. Choose the shortest positive block, then the smallest value at that width. The ratio of successive prefix lengths tends to $q$, both for ordinary concatenation and for extensions allowing initial zeros. The limiting base-$b$ fraction is transcendental, even without greediness.

This answers the 2012 question in [A061110](https://oeis.org/A061110). For the appended integers, $\log\log a_n\sim n\log 2$, so every $1<c<2$ gives the eventual lower bound $10^{c^n}$. The proof gives an ineffective threshold. It also covers [A051671](https://oeis.org/A051671), the square extensions in [A048557](https://oeis.org/A048557) and [A048559](https://oeis.org/A048559), and the cubes in [A048563](https://oeis.org/A048563).

**A distinction at step 10.** The ninth square for seed 1 has 176 digits. A048557 next appends a 175-digit block starting with 0. A061110 appends an ordinary 176-digit integer. Thus the tenth concatenation in A061110 has 352 digits, one more than A048557(10).

**Recurrence.** For [A359800](https://oeis.org/A359800), the least suffix $m$ making $M^2\Vert m$ a square occurs exactly once if its length is even, and infinitely often if its length is odd. Theorem 3.2 counts the occurrences of a fixed odd-length value by reducing a Pell equation. The example following it gives all indices for 516.

## From decimal concatenation to consecutive roots

The [relative length argument](https://github.com/ddy314/decimal-fraction-concatenation-conjecture/blob/08a0fcbb591822623fa9146c7701ed810dec1fff/proofs/a1-two-denominators.md#subspace) and the [fixed-head proof](https://github.com/ddy314/decimal-fraction-concatenation-conjecture/blob/08a0fcbb591822623fa9146c7701ed810dec1fff/proofs/a2-special-denominators.md#a2-g19) combine real cancellation with divisibility at primes of the base. In Lemma 2.1 the coordinates are consecutive roots, multiplied by powers of $b$ to bring them to a common scale. Each extra difference contributes another earlier prefix length. Letting the number of coordinates grow **after** the limit in the prefix length gives the sharp ratio.

## Checks and tables

Run `python3 -B verify.py`. The program verifies the transition formula through 10,000, the four progressions for 516, the first divergence, and the local tables [A061110](b061110.txt) ($1\le n\le12$), [A051671](b051671.txt) ($0\le n\le10$) and [A048559](b048559.txt) ($0\le n\le9$). Use `--write` to regenerate them.

For an independent table comparison, download [b048557](https://oeis.org/A048557/b048557.txt), [b048563](https://oeis.org/A048563/b048563.txt) and [b359800](https://oeis.org/A359800/b359800.txt) into one directory and pass `--tables DIRECTORY`. The checks cover 11 squares, 7 cubes and 10,000 one-step values respectively. Two passes of `pdflatex main.tex` rebuild the paper.

### Lean verification

[LeastExtension.lean](LeastExtension.lean) proves existence of the least suffix, the even-length formula and uniqueness, and unbounded recurrence for odd-length values. [Growth.lean](Growth.lean) takes a three-variable instance of the Subspace Theorem as an explicit hypothesis. In its notation, the real forms are $w$, $w-\sqrt{c}u$ and $w-\sqrt{10}v$, with coordinate forms at 2 and 5. The product is at most $RS/(w10^{p+q})\le w^{-1/8}$, and $w$ is the height. The finitely many rational hyperplanes supply the bound on the squared integer coefficients in `ThreePlaceBound`.

For the blocks indexed from zero after the seed, `SquareGrowth.double_exponential` then gives $a_i\ge 10^{2^k}$ whenever $i\ge N+4k$. The sharp rate in Theorem 1.1 uses longer tuples of roots. Run from this directory using the pinned [Lean and Mathlib environment](../A265432/lean/).

```sh
cd ../A265432/lean
lake exe cache get
lake build
lake env lean -R ../../A048557 -o .lake/build/lib/lean/LeastExtension.olean ../../A048557/LeastExtension.lean
lake env lean ../../A048557/Growth.lean
```
