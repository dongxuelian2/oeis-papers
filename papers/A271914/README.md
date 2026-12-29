# Avoiding Isosceles Triangles in Three Rows

Qichao Wang and Daoyu Dong

[Paper (PDF)](main.pdf) · [LaTeX source](main.tex) · [Exhaustive check](verify.py) · [Proposed OEIS comment](oeis.txt) · [A271914](https://oeis.org/A271914)

**Theorem 1.1** proves Chai Wah Wu’s 2016 conjecture for three rows. On an $n$ by $3$ grid, collinear triples are allowed and every positive-area isosceles triangle is forbidden. For $n\ge5$ the maximum size is $n+1$ for odd $n$ and $n+2$ for even $n$.

For even $n\ge6$, take one outer row on the interior columns and the other two rows at both ends. Reflecting across the middle row gives the second maximum set. At $n=6$ there is one additional set, with both outer rows occupied in columns 0, 1, 4 and 5. The paper illustrates all three constructions and proves the classification by matching two-point columns to empty neighbors.

## Reproduction

Run in this directory with Python 3.10 or later and pdfLaTeX with TikZ.

```sh
python3 verify.py
pdflatex -interaction=nonstopmode -halt-on-error main.tex
pdflatex -interaction=nonstopmode -halt-on-error main.tex
```

The verifier generates forbidden triples by integer area and squared-distance tests. It enumerates maximum sets by branching on individual points and pruning by the number of available points. The proof in the paper is independent of this search.

For $1\le n\le16$ the search gives successive maxima of 3, 4, 4, 5, 6, 8, 8, 10, 10, 12, 12, 14, 14, 16, 16 and 18. It checks the stated constructions for every tested $n\ge5$ and compares the full family of labelled maximum sets with the classification at each even $n\ge6$.
