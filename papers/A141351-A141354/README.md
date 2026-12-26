# Catalan Numbers with a Geometric Perturbation

Qichao Wang and Daoyu Dong

[Paper (PDF)](main.pdf) · [LaTeX source](main.tex) · [Exact checks](verify.py) · [Proposed OEIS edits](oeis.txt)

For $a_0(t)=1$ and $a_k(t)=C_k+t^k$ for $k>0$, let $D_n(t)$ be the Hankel determinant of size $n+1$ starting at index zero.

- **Theorem 1.1** proves R. J. Mathar’s recurrences for [A141351](https://oeis.org/A141351) and [A141353](https://oeis.org/A141353) for every $n\ge4$. At $n=3$ the left sides are 2 and 8, respectively.
- **Corollary 1.3** derives the Hankel transforms [A141352](https://oeis.org/A141352) and [A141354](https://oeis.org/A141354) from the same determinant identity.
- **Theorem 2.1** gives exactly two simple real zeros $\alpha_n<0<\beta_n$ for $n\ge2$. The intervals between them shrink strictly, with $n^3\alpha_n\to(-15-9\sqrt{5})/2$ and $n^3\beta_n\to(-15+9\sqrt{5})/2$.

## Reproduction

Run these commands in this directory with Python 3, SymPy (tested with 1.14.0) and pdfLaTeX.

```sh
python3 verify.py
pdflatex -interaction=nonstopmode -halt-on-error main.tex
pdflatex -interaction=nonstopmode -halt-on-error main.tex
```

The script checks the symbolic recurrence factorization and the boundary term, then tests both OEIS recurrences through index 1000. It compares the generating functions with direct integer determinants through index 50. For $0\le n\le16$ it computes the determinants directly over the polynomial ring and checks Lemma 1.2. Rational isolating intervals certify the real root counts, multiplicities and nesting for $2\le n\le16$.
