# Perfect powers in cyclic decimal concatenations

Qichao Wang and Daoyu Dong

[Paper (PDF)](main.pdf) · [LaTeX source](main.tex) · [OEIS A001292](https://oeis.org/A001292) · [Computations](verification/README.md) · [Lean proofs](lean/README.md)

Let $R_{m,k}$ be the integer obtained by writing $k+1,\ldots,m,1,\ldots,k$ in decimal notation, with $0\le k<m$. For example, $R_{11,8}=9101112345678$. [Kashihara's Problem 30, part 2](https://fs.unm.edu/Kashihara.pdf#page=25) asks which terms are perfect powers.

**Theorem 1.1.** Assuming [Theorem 10.2 of the December 14, 2026 spectral height preprint](https://github.com/openai/math/blob/25d68c071b4859f800ddbe07a3d51f37830104d2/preprints/Absolute-spectral-height-inequalities-on-the-projective-line-December-14-2026/build/main.tex#L16271-L16285), we obtain $R_{m,k}\ne y^e$ for every $m\ge2$, $0\le k<m$ and all integers $y,e\ge2$. Thus $1$ is the sole perfect power in A001292 under this hypothesis.

**Proposition A.1.** An independent computation with integers proves the exclusion unconditionally for $2\le m\le10^6$, covering all 500,000,499,999 rotations and all exponents.

## Argument

The decomposition into runs of equal digit length comes from [the earlier A001292 work](https://github.com/dongxuelian2/oeis-papers/tree/35b96f7b16084bc164a085d1c15d3030d424d337/papers/A001292). For a word of length $H$ we round each scaled boundary position $Nt/H$ to an integer. The resulting polynomial $P$ has degree $N$ and satisfies $P(1)=L R_{m,k}$ for a common denominator $L$. A congruence and a denominator test force a nonempty set of factors whose multiplicities are prime to the proposed prime exponent.

The convex hull of the labelled positions bounds the ramification of their roots. Applying the spectral inequality to cyclotomic covers gives a lower bound on the same quantity. Proposition 5.2 compares the two bounds. Section 7 uses a lattice argument and a rational subdivision for widths of at least 29 digits. Sections 8 and 9 combine a rectangle cover for widths 5 through 38 with integer sieves.

Appendix F proves the local estimate used in the spectral comparison. Appendix D specifies the inputs to the conditional Lean theorem for widths of at least 39 digits.

## Reproduction

From this directory, run the worked example and the short checks with Python 3.10 or later.

```sh
python3 -B verification/witness.py --example
python3 -B verification/quick.py
```

The [verification guide](verification/README.md) gives the full runs and the independent checks of the arithmetic. The [Lean guide](lean/README.md) links the formal statements to the paper. Rebuild the paper with two passes of `pdflatex main.tex` from this directory.
