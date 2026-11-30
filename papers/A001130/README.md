# A001130 — Graphical basis partitions (WIP)

**Target.** The 1998 conjecture of Nolan, Sivaraman, Savage and Tiwari equates the limiting proportions of graphical basis partitions and graphical ordinary partitions. Pittel's 1999 theorem gives zero for the latter along even sizes. The target is therefore
\[
\lim_{n\to\infty}\frac{\mathrm{A001130}(n)}{\mathrm{A066447}(2n)}=0.
\]

This research note gives a candidate proof through a conditioned signed-partition model. Review priority: uniform local limit estimates in Section 3 and the conditioning argument in Section 4. The finite verifier independently checks the combinatorial reduction.

## 1. Signed coordinates

Let \(N\) be the partition size and \(d\) its Durfee size. Write the Frobenius arms and legs as \(a_i,b_i\) for \(1\le i\le d\), with \(a_{d+1}=b_{d+1}=-1\). Set
\[
u_i=a_i-a_{i+1}-1,\quad v_i=b_i-b_{i+1}-1.
\]
These are arbitrary nonnegative integers. The successive ranks are \(r_i=a_i-b_i\), with \(r_{d+1}=0\); their differences \(x_i=r_i-r_{i+1}=u_i-v_i\) determine the rank vector. The partition size is \(d^2+\sum_{i=1}^d i(u_i+v_i)\).

For fixed \(x\), the unique minimum is attained at \(u_i=\max(x_i,0), v_i=\max(-x_i,0)\). Consequently basis partitions of size \(N\) and Durfee size \(d\) correspond bijectively to
\[
x\in\mathbb Z^d,\qquad \sum_{j=1}^d j|x_j|=N-d^2.
\]
By Nash-Williams' criterion, for even \(N\) graphicality is equivalent to
\[
\sum_{i=1}^k r_i=\sum_{j=1}^d \min(j,k)x_j\le -k,\qquad 1\le k\le d.
\]
This gives the known basis generating function
\[
B_d(q)=q^{d^2}\prod_{j=1}^d\frac{1+q^j}{1-q^j}.
\]

## 2. A macroscopic Durfee window

Write \(b(N,d)=[q^N]B_d(q)\) and \(b(N)=\sum_d b(N,d)\). For \(d=\lfloor\sqrt{N/2}\rfloor\ge1\), choose each \(x_j\) to have magnitude one, then add the remaining mass to \(|x_1|\). The inequality \(d^2+d(d+1)/2\le N\) holds for \(d\ge1\). The independent signs give \(b(N)\ge 2^d=\exp((\log 2/\sqrt2+o(1))\sqrt N)\).

Fix \(\kappa>0\) smaller than \(\log 2/\sqrt2\). Put \(t=\kappa/\sqrt N\). For \(1\le d\le\epsilon\sqrt N\), with \(\epsilon\le1\),
\[
b(N,d)\le e^{tN}\prod_{j=1}^d\coth(tj/2)
\le e^{\kappa\sqrt N}\frac{(C\sqrt N)^d}{d!}.
\]
Here \(C\) depends on \(\kappa\), since \(z\coth(z/2)\) is bounded on \(0<z\le\kappa\). Using \(d!\ge(d/e)^d\), the exponent divided by \(\sqrt N\) is at most \(\kappa+\epsilon\log(eC/\epsilon)\) for sufficiently small \(\epsilon\).

For \(M=N-d^2\ge1\), the coefficient bound at \(t=1/\sqrt M\) gives
\[
b(N,d)\le \exp(tM+I/t)=\exp((1+I)\sqrt M),\qquad
I=\int_0^\infty\log\coth(s/2)\,ds<\infty.
\]
The integral bound follows from monotonicity and integrability at both endpoints. For \(M=0\) the count equals one. Thus the Durfee distribution of a uniform basis partition has exponentially small probability outside
\[
\epsilon\sqrt N\le d\le\sqrt{(1-\delta)N}
\]
for sufficiently small fixed \(\epsilon,\delta>0\), by summing at most \(1+\sqrt N\) coefficient bounds. In this window \(M/d^2\) lies in a fixed compact subset of \((0,\infty)\).

## 3. Local limit estimate for the signed model

Take any sequence of pairs \((N,d)\) in the window of Section 2 with \(N\to\infty\). Let \(X_j\) be independent with
\[
\Pr(X_j=m)=\frac{1-e^{-tj}}{1+e^{-tj}}e^{-tj|m|},\quad m\in\mathbb Z.
\]
Let \(Y_j=j|X_j|\), \(T=\sum_{j\le d}Y_j\). Choose \(t>0\) by
\[
\mathbb E T=\sum_{j=1}^d \frac{j}{\sinh(tj)}=M.
\]
The expectation is continuous and strictly decreasing from infinity to zero. The upper bound \(M/d^2\le 1/(td)\) bounds \(td\) above because \(M/d^2\) is bounded below. The lower bound \(M/d^2\ge 1/(2\sinh(td))\) bounds \(td\) away from zero. Thus \(t\asymp d^{-1}\).

Conditional on \(T=M\), the law is uniform on the desired signed vectors.

**Local estimate.** For the sum \(T_A=\sum_{j\notin A}Y_j\), where \(A\) deletes a fixed number of indices (possibly depending on \(d\)), let \(\mu_A,\sigma_A^2\) be its mean and variance. Uniformly for bounded deletion cardinality,
\[
\sigma_A^2\asymp d^3,\qquad
\sup_{\ell\in\mathbb Z}\left|\sigma_A\Pr(T_A=\ell)-
\frac{1}{\sqrt{2\pi}}e^{-(\ell-\mu_A)^2/(2\sigma_A^2)}\right|\to0.
\]

Proof: the tail of \(Y_j\) is bounded by \(2e^{-ty}\) for \(y\ge0\), using \(\Pr(|X_j|\ge m)=2e^{-tjm}/(1+e^{-tj})\) for integer \(m\ge1\). Thus the second and centered third absolute moments are \(O(d^2)\) and \(O(d^3)\). For \(d/2\le j\le d\), the probabilities of \(Y_j=0,j\) are bounded below, giving variance \(\gg d^2\) per retained index. This proves the variance bounds and the Lyapunov ratio \(O(d^{-1/2})\). The centered characteristic function at frequency \(u/\sigma_A\) tends to \(e^{-u^2/2}\) for every fixed \(u\), by the third-order Taylor expansion and multiplication.

For completeness the lattice tail estimate follows from the same two atoms: if \(\phi_j\) is the characteristic function of \(Y_j\),
\[
|\phi_j(\theta)|\le \exp(-c\sin^2(j\theta/2)),\qquad d/2\le j\le d,
\]
with a fixed \(c>0\), by expanding \(|\phi_j|^2\) as the characteristic function of \(Y_j-Y'_j\). The sum of these squared sines over retained \(j\) is \(\gg d\min(1,d^2\theta^2)\) for \(|\theta|\le\pi\). Indeed, for \(|\theta|\le1/d\) use the linear sine lower bound. For \(1\le d|\theta|\le C\), the normalized sum converges uniformly to \(\int_{1/2}^1\sin^2(vd\theta/2)\,dv\), whose minimum on the compact range is positive. For \(d|\theta|\ge C\), use the geometric-series bound \(|\sum e^{ij\theta}|\le1/|\sin(\theta/2)|\le\pi/|\theta|\), taking \(C\) sufficiently large. Removing a bounded number of terms preserves the estimates (in the first range use the remaining number of indices directly).

The product characteristic function is therefore bounded by \(e^{-c' d^3\theta^2}\) for \(|\theta|\le1/d\) and \(e^{-c'd}\) for \(1/d\le|\theta|\le\pi\). Fourier inversion on the integer lattice, with \(u=\sigma_A\theta\), now gives the displayed uniform estimate: the integrand converges on bounded \(u\)-intervals, is dominated by a Gaussian up to \(\sigma_A/d\), and has exponentially small integrated tail thereafter. The oscillatory factor has modulus one, so the error bound is independent of \(\ell\). All constants depend only on the compact window and deletion cardinality. In particular \(\Pr(T=M)\asymp d^{-3/2}\).

## 4. The conditioned prefix process

Let \(L_1,L_2,\ldots\) be independent standard symmetric Laplace variables (density \(e^{-|z|}/2\)). For any fixed \(J\), the unconditioned vector \((tX_1,\ldots,tX_J)\) converges to \((L_1,L_2/2,\ldots,L_J/J)\), by the discrete geometric tail formula.

The same convergence holds conditional on \(T=M\). Indeed, the conditional density relative to the unconditioned law of the first \(J\) coordinates is
\[
\frac{\Pr(T_{\{1,\ldots,J\}}=M-\sum_{j\le J}Y_j)}{\Pr(T=M)}.
\]
The removed sum and its expectation are \(O_{\Pr}(d)\) and \(O(d)\), respectively; its variance is \(O(d^2)\). Section 3 implies that the ratio converges to one in probability, since the remaining standard deviation has order \(d^{3/2}\) and its ratio to the full standard deviation tends to one. The same estimate bounds the ratio uniformly, hence convergence also holds in mean.

For any single coordinate, the local upper bound with that coordinate removed gives \(\mathbb E[X_j^2\mid T=M]\le C\mathbb E X_j^2\), uniformly in \(j\). The identity \(\mathbb E X_j^2=2e^{-tj}/(1-e^{-tj})^2\le 2/(tj)^2\) bounds the conditional second moment of \(tX_j\) by \(C'/j^2\). Conditional signs remain independent and symmetric given the magnitudes, so cross moments between distinct coordinates vanish.

For fixed \(k\), the squared mean of the tail (that is, its second moment) satisfies
\[
\mathbb E\left[\left(t\sum_{j>J}^d\min(j,k)X_j\right)^2\mid T=M\right]
\le C' k^2\sum_{j>J}j^{-2}.
\]
The analogous estimate holds for the infinite Laplace series. Finite-coordinate convergence followed by this uniform \(L^2\) truncation yields, jointly for any fixed number of prefixes,
\[
\left(t\sum_{j=1}^d\min(j,k)X_j\right)_{k=1}^K
\ \Longrightarrow\
(S_k)_{k=1}^K,\qquad
S_k=\sum_{j=1}^\infty\frac{\min(j,k)}{j}L_j.
\]
Each infinite sum converges almost surely and in \(L^2\), since its independent centered terms have summable variances.

## 5. Persistence of the limit process

The variance \(V_k=2\sum_{j\ge1}(\min(j,k)/j)^2\sim4k\), and the sum of the third absolute moments of the summands is \(O(k)\). Applying the characteristic-function Taylor expansion (or the Lyapunov central limit theorem, with truncation at \(j=k^2\)) gives \(S_k/\sqrt k\Rightarrow\mathcal N(0,4)\). For the truncation the omitted variance divided by \(k\) tends to zero.

Consequently \(\lim_{k\to\infty}\Pr(S_k>\sqrt k)>0\). The event \(\{\limsup_{k\to\infty}S_k/\sqrt k\ge1\}\) has positive probability by the infinitely-often event bound \(\Pr(\limsup E_k)\ge\limsup\Pr(E_k)\). Changing finitely many \(L_j\) changes \(S_k\) by a fixed finite constant for all sufficiently large \(k\). The event is therefore a tail event, and Kolmogorov's zero-one law gives probability one. In particular
\[
\lim_{K\to\infty}\Pr(S_1\le0,\ldots,S_K\le0)=0.
\]

## 6. Transfer to the conjecture

For even \(N\), graphicality implies the first \(K\) scaled prefix sums are nonpositive whenever \(d\ge K\). The closed-set inequality for weak convergence in Section 4 gives, along every sequence of pairs in the macroscopic window,
\[
\limsup_{N\to\infty}\Pr(\text{graphical}\mid N,d)
\le\Pr(S_1\le0,\ldots,S_K\le0).
\]
Since the convergence argument applies to every sequence of pairs, this upper bound holds for the limsup of the maximum over the window. Letting \(K\to\infty\) and adding the exponentially small Durfee tail proves the candidate limit. Together with Pittel's theorem this yields the equality conjectured in 1998.

## References

- J. M. Nolan, V. Sivaraman, C. D. Savage and P. K. Tiwari, [Graphical Basis Partitions](https://doi.org/10.1007/s003730050029), Graphs and Combinatorics 14 (1998), 241–261. [Author copy](https://www2.ee.unsw.edu.au/~vijay/pubs/jrnl/98graphs.pdf).
- J. M. Nolan, C. D. Savage and H. S. Wilf, [Basis partitions](https://doi.org/10.1016/S0012-365X(97)00101-5), Discrete Mathematics 179 (1998), 277–283.
- T. M. Barnes and C. D. Savage, [A Recurrence for Counting Graphical Partitions](https://www.combinatorics.org/ojs/index.php/eljc/article/view/v2i1r11), Electronic Journal of Combinatorics 2 (1995), R11.
- B. Pittel, [Confirming Two Conjectures About the Integer Partitions](https://doi.org/10.1006/jcta.1999.2986), Journal of Combinatorial Theory A (1999).
- [OEIS A001130](https://oeis.org/A001130); [OEIS A066447](https://oeis.org/A066447).

Verification: run `python3 verify.py` in this directory. The two independent enumerations agree through total size 30. The next review is proof-level verification and conversion into the canonical manuscript/PDF.
