# The first decimal prefix requiring a given square extension

Qichao Wang and Daoyu Dong

[Paper](main.pdf) · [LaTeX](main.tex) · [OEIS A272678](https://oeis.org/A272678) · [Lean proof](PrefixGaps.lean) · [OEIS review notes](oeis.txt) · [Algorithm](gaps.py) · [Checks](verify.py)

How small can a prefix be if the shortest square beginning with it needs $n$ extra digits? For $n\ge3$ put $H=10^{n-1}$. The exact answer is
$$
a(n)=H/4+\lceil\sqrt{k_n H}\rceil+k_n-1.
$$
The first 1001 [upper bounds by Chai Wah Wu](https://oeis.org/A272678/a272678.txt) all give the [exact minima](b272678.txt). For example, $k_{13}=4$ gives $a(13)=250002000003$.

At length $n-1$, the skipped prefixes occur at the jumps of $\lfloor u^2/H\rfloor$. At each gap one integer square root tests length $n-2$. The first gap that survives gives $k_n$. This determines the correction in Wu's second conjecture. A [previous Lean proof](https://github.com/lefttosolve2/open-math-agents/pull/98939) gives the leading ratio in the first conjecture.

**Size of the correction.** We prove $k_n\ll n^6(\log n)^3$ effectively. The [two-scale cancellation argument](https://github.com/ddy314/decimal-fraction-concatenation-conjecture/blob/08a0fcbb591822623fa9146c7701ed810dec1fff/proofs/a2-ray24-angle-approx.md) from the decimal concatenation project leads here to a simultaneous approximation problem for square roots. Lemma 2.2 constructs a signed sum with vanishing moments to bound the length of a run of unusually good approximations. Whether $k_n$ has a uniform constant bound remains open.

**Computation.** The [records and frequencies](records.txt) for $3\le n\le10^6$ have maximum 17 at $n=872260$. The scan uses a common stream of digits for each radical and exact integer arithmetic near every decision boundary.

## Verification

Run `python3 -B verify.py` to enumerate the small cases and check the exact table. Add `--million` for the scan and a separate computation with full integers at each record, using `gmpy2`. Use `--write --million` to regenerate both data files.

For the external comparison add `--tables DIRECTORY` containing [a272678](https://oeis.org/A272678/a272678.txt), [b018796](https://oeis.org/A018796/b018796.txt), [b018851](https://oeis.org/A018851/b018851.txt) and [b272677](https://oeis.org/A272677/b272677.txt). Two passes of `pdflatex main.tex` rebuild the paper.

### Lean verification

The theorem `PrefixGaps.formula` proves the first surviving gap criterion for $n\ge3$. The proof reads [b272678.txt](b272678.txt) directly. Theorems `indices` and `all_minima` verify the indices and the exact minimum at each one, including $n=0,1,2$. Run from this directory using the pinned [Lean and Mathlib environment](../A265432/lean/).

```sh
cd ../A265432/lean
lake exe cache get
lake env lean ../../A272678/PrefixGaps.lean
```
