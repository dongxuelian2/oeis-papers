# The Vanishing Density of Graphical Basis Partitions

For every even size $2n$, let $h(2n)$ count graphical basis partitions and $b(2n)$ count all basis partitions. We prove

$$\lim_{n\to\infty}\frac{h(2n)}{b(2n)}=\lim_{n\to\infty}\frac{\mathrm{A001130}(n)}{\mathrm{A066447}(2n)}=0.$$

Together with Pittel's 1999 theorem, this establishes the conjecture of Nolan, Sivaraman, Savage and Tiwari in [Graphical Basis Partitions](https://doi.org/10.1007/s003730050029) (1998).

The proof combines signed rank differences, a macroscopic Durfee window, a uniform lattice local limit estimate, and the zero-one law for the limiting Laplace prefix process.

- [Manuscript](main.pdf) · [LaTeX source](main.tex)
- [Independent finite verifier](verify.py): `python3 papers/A001130/verify.py` from the repository root. The signed-coordinate and direct partition enumerations agree for sizes 0–30; the graphical counts for sizes 2–30 agree with the first 15 terms of A001130.

Sequences: [A001130](https://oeis.org/A001130), [A066447](https://oeis.org/A066447).
