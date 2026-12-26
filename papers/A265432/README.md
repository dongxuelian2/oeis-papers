# Least common decimal suffixes of two squares

Qichao Wang and Daoyu Dong

[Paper](main.pdf) · [LaTeX](main.tex) · [Lean proof](lean/Forward.lean) · [OEIS review notes](oeis.txt) · [Integer algorithms](squares.py)

For prefixes $a,m\ge0$, let $F_a(m)$ be the least positive integer $k$ for which both $a\Vert k$ and $m\Vert k$ are squares. Here $0\Vert k=k$. [A265432](https://oeis.org/A265432) is $F_1$.

**Range.** Theorem 1.1 answers the 2016 question of Fox, Logan and Sloane. Every pair of prefixes has a common suffix. The range of $F_1$ is exactly [A272684](https://oeis.org/A272684), and each of its values appears infinitely often. Consequently [A272685](https://oeis.org/A272685) never equals $-1$. In [A273369](https://oeis.org/A273369) the value $-1$ occurs exactly when the corresponding [A272671](https://oeis.org/A272671) term ends in 0.

**First occurrences.** Put $B=10^d$ and $v^2=B+k$ for a $d$-digit value $k$ of $F_1$. Theorem 1.2 gives a first index below $10B$ at every length. For all sufficiently large $d$, at least one of the two indices $1+B/4\pm v$ works. The latter conclusion uses the Subspace Theorem and gives no explicit starting length. Theorem 5.1 gives the limiting distribution when the value is chosen uniformly from all such $d$-digit values. Its first index divided by $10^d$ has limiting mean $37/3472$. Theorem 3.1 counts the appearances of a fixed value, including a logarithmic correction for smaller competitors.

**Two fixed prefixes.** Theorem 2.1 counts common suffixes by width. For [A272672](https://oeis.org/A272672) it gives $0.28674213\ldots D+o(D)$ primitive terms of at most $D$ digits. The same factorization computes [A247885](https://oeis.org/A247885), [A272682](https://oeis.org/A272682) and [A272683](https://oeis.org/A272683).

## Corrections and new tables

The [2014 A247885 table](https://oeis.org/A247885/b247885.txt) contains 63 admissible squares with a smaller solution. At $n=1494$, for example, $225^2=50625$ and $12225^2=149450625$, improving on 75076. The [correction list](corrections.txt) gives the index and both replacement roots. The [replacement table](b247885.txt) contains all 10,000 minima. The reference table checked on 26 December 2026 had SHA-256 `bec22c5031a9e7cf283ee556d51fb2cdab24dc5e940b97bbb88c2c2f48bc3eb9`.

The tables for [A272684](b272684.txt), [A272685](b272685.txt) and [A273369](b273369.txt) each cover indices 1 through 10,000.

## Proof and formal statement

Two ingredients come from work on decimal fraction concatenation. The [cancellation at two scales](https://github.com/ddy314/decimal-fraction-concatenation-conjecture/blob/08a0fcbb591822623fa9146c7701ed810dec1fff/proofs/a2-ray24-angle-approx.md) becomes the identity $2(v+tB)-(v+2tB)=v$, which excludes simultaneous smaller competitors. The [product over the real and finite places](https://github.com/ddy314/decimal-fraction-concatenation-conjecture/blob/08a0fcbb591822623fa9146c7701ed810dec1fff/proofs/a2-special-denominators.md#a2-g19) controls near-integral Fourier frequencies in Lemma 5.3.

The [earlier formalization review](https://github.com/lefttosolve2/open-math-agents/issues/179581) identifies two requirements for the OEIS problem. In [LeastSuffix.lean](lean/LeastSuffix.lean), `LeastAt m k` puts $m$ in the prefix position and compares $k$ with **every** smaller admissible suffix. In [Forward.lean](lean/Forward.lean), `common_suffix` proves existence for arbitrary prefixes by the density of the logarithms of positive units in $\mathbb Z[1/10]$. The definition `A265432` takes the least common suffix. The one-based enumerations use the increasing order isomorphism of each infinite set with the naturals.

- `range_total` and `unbounded_indices` prove the range and recurrence for $a=1$.
- `inverse_at` proves that A272685 returns the least index of the corresponding primitive suffix, including index 0. `no_minus_one` and `minus_one_iff` give the two sentinel-value statements.
- The quantitative bounds and distribution laws are proved in the paper.

Run `lake exe cache get` and `lake build` in [lean](lean/). The project pins Lean 4.33.1 and [Mathlib v4.33.1](https://github.com/leanprover-community/mathlib4/tree/0df444a360eaa60ab8c11dca51a86af692955474). The nine printed axiom lists contain `propext`, `Classical.choice` and `Quot.sound`.

## Reproduction

Run `python3 -B verify.py` to check the integer tables, the two-logarithm calculation and the two independent enumerations of A247885. Add `--write` to regenerate the four b-files. [distribution.py](distribution.py) compares the first available root with the first actual minimum. Running `python3 -B distribution.py --digits 10` checks all primitive values of widths 2 through 10. Two passes of `pdflatex main.tex` rebuild the paper.

For the external comparison pass `--tables DIRECTORY` with these reference files in the same directory. Adding `--write` also regenerates the correction list from the original 2014 table.

- [b247885](https://oeis.org/A247885/b247885.txt), [b265432](https://oeis.org/A265432/b265432.txt), [b272682](https://oeis.org/A272682/b272682.txt), [b272683](https://oeis.org/A272683/b272683.txt).
- [b272671](https://oeis.org/A272671/b272671.txt), [b272672](https://oeis.org/A272672/b272672.txt), [a272672](https://oeis.org/A272672/a272672.txt), [b273369](https://oeis.org/A273369/b273369.txt).
