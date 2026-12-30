# WIP: Self-describing prime-run permutations

Sources: [A231206](https://oeis.org/A231206), [A231207](https://oeis.org/A231207), and [Angelini and Hasler's original discussion (2010)](https://oeis.org/A231206/a231206.pdf).

## 1. Construction and main theorem

Fix an integer base \(b\ge2\). Write \(C_b(P,t)=Pb^{\ell_b(t)}+t\), where \(\ell_b(t)\) is the number of base-\(b\) digits of a positive integer \(t\). The empty prefix has value zero.

Let \(T\subseteq\mathbb N_{>0}\) be an infinite target set with \(1\notin T\). Assume that for every positive prefix \(P\), infinitely many positive integers \(t\) satisfy \(C_b(P,t)\in T\). A sequence \(a\) is admissible if its entries are distinct positive integers and its consecutive blocks of lengths \(a(1),a(2),\ldots\) have concatenations in \(T\).

**Theorem 1.** The lexicographically least admissible infinite sequence exists, is unique, and is a permutation of the positive integers. Its first entry is 2. At subsequent nonterminal positions it takes the least unused positive integer; at a block endpoint it takes the least unused positive integer giving a concatenation in \(T\). If membership in \(T\) is decidable, both the permutation and its inverse are computable.

**Proof.** A first entry of 1 forces the first block to consist of 1, contrary to the target condition. A first entry of 2 can be extended to a two-entry block by the prefix hypothesis, avoiding the already used value 2. Choose the least such second entry.

For block \(r\ge2\), write \(S_{r-1}=\sum_{j<r}a(j)\). The initial value 2 and positivity give \(S_{r-1}\ge r\), so \(a(r)\) is already determined at the start of block \(r\). Fill its first \(a(r)-1\) slots with successive least unused positive integers. At its final slot, use the least unused \(t\) satisfying the target condition. The positive-prefix hypothesis supplies infinitely many choices for a block of length at least two; infinitude of \(T\) supplies infinitely many choices for a singleton. Each finite used set excludes finitely many candidates.

This gives an infinite sequence. At the first position where any other admissible sequence differs, the block length and prefix agree, except when the difference is at position 1, which was handled above. The chosen term is the least possible at each position, proving lexicographic minimality and uniqueness.

Let \(S_r=\sum_{j=1}^r a(j)\) and \(E(N)=\#\{r:S_r\le N\}\). Distinct positive block lengths give \(S_r\ge r(r+1)/2\), hence
\[
 E(N)\le \left\lfloor\frac{\sqrt{8N+1}-1}{2}\right\rfloor.
\]
There are infinitely many positions after the seed at which the least unused integer is selected. The least unused integer is nondecreasing and increases strictly after each such selection. Consequently it tends to infinity and every positive integer occurs. The construction with a decidable target is a terminating search at each slot, and its inverse is obtained by searching the resulting permutation. \(\square\)

## 2. Application to primes

**Lemma 2.** The prime numbers satisfy the prefix hypothesis in every integer base \(b\ge2\).

**Proof.** Fix \(P\ge1\). For each \(k\ge1\), consider primes in
\[
 [ (P+1/b)b^k,\ (P+1)b^k).
\]
By the prime number theorem their number is asymptotic to
\[
 \frac{(1-1/b)b^k}{k\log b},
\]
which tends to infinity. Every prime in this interval has the form \(Pb^k+t\), with \(b^{k-1}\le t<b^k\). Thus \(t\) has exactly \(k\) digits, and its concatenation with \(P\) is the prime itself. Distinct suffix lengths yield distinct positive suffixes. \(\square\)

The theorem applies to decimal primes, giving existence, lexicographic minimality, permutation status and computability of A231206, as well as existence and computability of its prime-block companion A231207. Exact primality decisions can be made by finite trial division. The same conclusions hold for prime runs in every base.

## 3. Quantitative displacement

**Theorem 3.** For the sequence in Theorem 1 and every \(n\ge1\),
\[
 a(n)\ge n-1-E(n-1).
\]
At every nonterminal position \(n\ge2\),
\[
 n-1-E(n-1)\le a(n)\le n.
\]
Consequently \(a(n)/n\to1\) in natural density, with at most \(E(N)+O_\varepsilon(1)\) exceptions to \(|a(n)/n-1|\le\varepsilon\) among the first \(N\) terms.

**Proof.** Let \(m\) be the least unused integer before position \(n\ge2\). Among the previous \(n-1\) terms at most \(1+E(n-1)\) are the seed or endpoints. Every remaining term was the least unused integer when chosen, so it is less than the current \(m\). Their distinctness implies \(m-1\ge n-2-E(n-1)\). Also \(m\le n\) by counting the \(n-1\) used values. Every chosen term is at least \(m\), with equality at nonterminal positions after the seed. The seed satisfies the stated lower bound directly. The bound on \(E\) then gives the density statement. \(\square\)

**Corollary 4.** For the inverse permutation \(q=a^{-1}\),
\[
 q(k)\le k+\frac{3+\sqrt{8k+1}}2 \qquad(k\ge1),
\]
and \(q(k)/k\to1\) in natural density.

**Proof.** Set \(n=q(k)\) and \(d=n-k-1\). If \(d\ge1\), Theorem 3 gives \(E(n-1)\ge d\), so \(d(d+1)/2\le n-1=k+d\), or \(d^2-d\le2k\). Solving gives the bound; \(d\le0\) satisfies it directly. Among \(k\le X\), every endpoint preimage lies below \(X+O(\sqrt X)\), and hence at most \(O(\sqrt X)\) such values have endpoint preimages. The seed contributes one further value. For all remaining values, \(k\le q(k)\le k+O(\sqrt k)\), proving the density statement. \(\square\)

In particular, the endpoint indices and their image values both have zero natural density, with counting functions bounded by \(O(\sqrt X)\).

## 4. Reduction of the quadratic boundary asymptotic

Write \(v_j=a(S_j)\) for the endpoint values and \(V(N)=\sum_{S_j\le N}v_j\).

**Theorem 5.** In the setting of Theorem 1,
\[
 S_r=\frac{r(r+1)}2+V(r)+O(r^{3/2}).
\]
Consequently \(S_r\sim r^2/2\) if and only if \(V(r)=o(r^2)\). In particular, any estimate \(v_j=O(S_j^\alpha)\) with \(\alpha<3/2\) implies \(S_r\sim r^2/2\) and \(E(N)\sim\sqrt{2N}\).

**Proof.** Separate the seed, the endpoint indices and the remaining indices in \(\sum_{i\le r}(a(i)-i)\). The seed contributes 1. The endpoint contribution is \(V(r)-\sum_{S_j\le r}S_j\), whose second summand is at most \(rE(r)=O(r^{3/2})\). The other indices contribute between \(-r(1+E(r))\) and zero by Theorem 3. This proves the identity and equivalence. For \(0\le\alpha<3/2\), \(V(r)=O(r^\alpha E(r))=o(r^2)\); negative exponents also imply the conclusion by boundedness. Inverting the increasing sequence \(S_r\) gives the endpoint count. \(\square\)

A uniform linear endpoint bound would suffice for the quadratic boundary asymptotic. Theorem 5 identifies the exact cumulative condition required.

## 5. Transferring prime-gap estimates to endpoint growth

In the prime case, let \(n=S_j\), \(L=a(j)\), and let \(P\) be the concatenation of the first \(L-1\) entries of block \(j\). For all sufficiently large \(j\), \(L\ge2\), because \(a\) is a permutation. Use natural logarithms in this section.

**Theorem 6.** Suppose every sufficiently large interval \([x,x+C x^\theta]\) contains a prime, for some fixed \(0<\theta<1\) and \(C>0\). Then, uniformly along the block endpoints,
\[
 \log v_j\le \frac{\theta}{1-\theta}\log(P+1)+O_{b,\theta,C}(\log n).
\]
In particular, the Baker--Harman--Pintz theorem gives the unconditional bound
\[
 \log v_j\le \frac{21}{19}\log(P+1)+O_b(\log n).
\]

**Proof.** Put \(h=E(n-1)+2\). All previously selected nonterminal entries after the seed are at most \(n-1\), so among candidates at least \(n+1\) at most \(h-1\) have been used (including the seed). Choose \(B=b^k\), the least power of \(b\) at least
\[
 K\max\{b(n+1),\ h^{1/(1-\theta)}(P+1)^{\theta/(1-\theta)}\},
\]
where \(K\) is a sufficiently large constant depending on the fixed parameters and on the threshold of the prime-gap estimate. The suffix interval \([B/b,B)\) consists of \(k\)-digit integers, all at least \(n+1\). Its corresponding prime-search interval is \([PB+B/b,(P+1)B)\).

Divide the interior of this interval into \(h\) disjoint subintervals of length comparable to \(B/h\), with small separating gaps to ensure distinct primes. The choice of \(K\) ensures \(B/h\) exceeds a fixed multiple of \(C((P+1)B)^\theta\), and all subintervals lie above the threshold of the prime-gap estimate. Each subinterval contains a prime. At most \(h-1\) of the resulting suffixes have been used. Greedy minimality yields \(v_j<B\). Taking logarithms, using \(h=O(\sqrt n+1)\) and the bounded rounding factor for \(B\), gives the asserted estimate. The exponent \(0.525=21/40\) of Baker, Harman and Pintz gives \(21/19\). \(\square\)

**Corollary 7.** Unconditionally \(\log v_j=O_b(L\log n)\). For all but \(O(\sqrt R)\) of the first \(R\) blocks,
\[
 \log v_j=O_b(\sqrt{S_j}\log S_j).
\]

**Proof.** All prefix entries are nonterminal positions, apart from the initial seed, and are bounded by \(n\). Thus \(\log(P+1)=O_b(L\log n)\). For block indices \(j\) outside the seed and endpoint set, \(L=a(j)\le j\le\sqrt{2S_j}\). The number of excluded indices is at most \(1+E(R)\). \(\square\)

**Theorem 8.** Let \(p_j\) be the prime concatenation of block \(j\), and set
\[
 D_j=\frac{\log p_j}{a(j)\log S_j}.
\]
Unconditionally,
\[
 1\le\liminf_{j\to\infty}D_j
 \le\limsup_{j\to\infty}D_j\le\frac{40}{19}.
\]
More generally the prime-gap hypothesis of Theorem 6 gives upper limit \(1/(1-\theta)\).

**Proof.** Theorem 3 yields \(i-O(\sqrt i)\le a(i)\le i\) at nonterminal positions, so \(\log a(i)=\log i+O(i^{-1/2})\) for all sufficiently large such \(i\). For \(n=S_j\) and \(L=a(j)\), the average of \(\log i\) over \(n-L+1\le i\le n\) is between \(\log n-O(1)\) and \(\log n\). Indeed it is at least the average over \(1\le i\le n\), which is \(\log n-O(1)\) by Stirling's formula. Removing the final term leaves the same bounds for the prefix, using the average over \(1\le i\le n-1\). A base-\(b\) digit length multiplied by \(\log b\) differs from the logarithm of its integer by at most \(\log b\). Hence \(\log P=(L-1)\log n+O_b(L)\), and \(L\to\infty\) gives \(\log P\sim L\log n\). Since \(p_j=Pb^{\ell_b(v_j)}+v_j\),
\[
 \log p_j=\log P+\log v_j+O_b(1).
\]
Apply Theorem 6 and divide by \(L\log n\), using \(L\to\infty\). \(\square\)

**Conditional corollary 9.** Under Cramér's conjectural uniform prime-gap estimate \(O((\log x)^2)\),
\[
 v_j=O_b\bigl(n+\sqrt n\,L^2(\log n)^2\bigr),
 \qquad \log p_j\sim L\log n.
\]

**Proof.** Repeat the disjoint-interval construction with \(B\) the least power of \(b\) at least
\[
 K\max\{b(n+1),h(\log(P+1)+\log(n+1))^2\}.
\]
As \(h=O(\sqrt n+1)\), \(\log B=O(\log K+\log(P+1)+\log(n+1))\). For a sufficiently large fixed \(K\), the interval length \(B/h\) dominates the conjectural gap bound throughout the search interval. This provides an unused suffix below \(B\). The bound on \(\log P\) in Corollary 7 gives the asserted estimate. Since \(L\le n\), it implies \(\log v_j=O_b(\log n)\). The proof of Theorem 8 now gives the equivalence. \(\square\)

Reference: R. C. Baker, G. Harman and J. Pintz, [The difference between consecutive primes, II](https://doi.org/10.1112/plms/83.3.532), Proc. London Math. Soc. (3) 83 (2001), 532--562.

## 6. Exact excess identity and a second-order boundary law

For \(N\ge2\), let \(U_N=\{a(1),\ldots,a(N)\}\), \(m_N=\min(\mathbb N_{>0}\setminus U_N)\), \(d_N=N-m_N+1\), and \(H_N=\{1,\ldots,N\}\setminus U_N\). Put \(x_+=\max(x,0)\).

**Theorem 10.** For every target in Theorem 1 and \(N\ge2\),
\[
 S_N-\frac{N(N+1)}2
 =\sum_{S_j\le N}(v_j-N)_+ + \sum_{t\in H_N}(N-t).
\]
The second sum is between zero and \(d_N(d_N-1)/2\), where \(0\le d_N\le1+E(N)\). In particular,
\[
 S_N=\frac{N(N+1)}2+\sum_{S_j\le N}(v_j-N)_++O(N).
\]

**Proof.** The sets \(U_N\setminus[1,N]\) and \(H_N\) have equal cardinality since \(|U_N|=N\). Subtract the sum of the missing integers from the sum of the excess integers, and insert \(N\) once for each member of the two sets. All nonterminal entries after the seed are at most their position, and the seed 2 is at most \(N\). Hence the excess integers are precisely the endpoint values above \(N\). Every missing integer is at least \(m_N\); the sum of their deficits is at most the sum of \(0,1,\ldots,d_N-1\). The least-unused argument of Theorem 3 applied after \(N\) entries gives \(m_N\ge N-E(N)\), and counting gives \(m_N\le N+1\). This proves all assertions. \(\square\)

The identity in particular gives a nonnegative boundary discrepancy and isolates its contribution from the values already inserted ahead of the index.

**Theorem 11.** Suppose \(v_j\le C S_j\) for all \(j\), and \(v_j/S_j\) converges to a constant \(c\) in natural density on the block indices \(j\). Then \(c\ge1\) and
\[
 S_r=\frac{r(r+1)}2+K(c)r^{3/2}+o(r^{3/2}),
 \qquad K(c)=\frac{\sqrt2}{3}\left(c-3+\frac{2}{\sqrt c}\right).
\]
Consequently
\[
 E(N)=\sqrt{2N}-K(c)(2N)^{1/4}+o(N^{1/4}).
\]

**Proof.** Theorem 3 gives \(v_j/S_j\ge1-O(S_j^{-1/2})\). The linear bound and Theorem 5 imply \(S_j\sim j^2/2\), so \(M=E(r)\sim\sqrt{2r}\). For \(j\le M\), \(S_j\le r\). The function \(x\mapsto(x-r)_+\) is 1-Lipschitz. Given \(\varepsilon>0\), all but \(o(M)\) of these indices satisfy \(|v_j-cS_j|\le\varepsilon S_j\). The sum of the differences between the two positive-part expressions is bounded in absolute value by \(\varepsilon Mr+(C+c)r\,o(M)\). Letting \(\varepsilon\) tend to zero proves that replacement of \(v_j\) by \(cS_j\) changes the sum by \(o(r^{3/2})\).

Uniformly for \(j\le M\), \(S_j=j^2/2+o(r)\): for sufficiently large \(j\), the error is bounded by an arbitrarily small constant times \(j^2\), and the finitely many smaller indices have bounded errors. Thus Theorem 10 and a Riemann sum give
\[
 \begin{aligned}
 \lim_{r\to\infty}\frac{S_r-r(r+1)/2}{r^{3/2}}
 &=\sqrt2\int_0^1(cx^2-1)_+\,dx\\
 &=\sqrt2\int_{1/\sqrt c}^1(cx^2-1)\,dx=K(c).
 \end{aligned}
\]
For the inverse expansion, set \(q=\sqrt{2N}\) and \(m=E(N)\). The asymptotic expansion at \(m\) and \(m+1\), together with \(S_m\le N<S_{m+1}\), yields \(N=m^2/2+K(c)m^{3/2}+o(m^{3/2})\). Since \(m\sim q\), division of the resulting difference of squares by \((m+q)/2\) gives \(m=q-K(c)q^{1/2}+o(q^{1/2})\). \(\square\)

The case \(c=2\) gives \(K(2)=(2-\sqrt2)/3\). This is the second-order coefficient for a limiting endpoint ratio of two.

## 7. A limitation of the abstract prefix hypothesis

**Theorem 12.** Fix \(b\ge2\) and any nondecreasing computable function \(F:\mathbb N_{>0}\to\mathbb N_{>0}\). There exists a decidable target \(T\) satisfying Theorem 1 for which
\[
 v_j\ge F(S_j)
\]
for every sufficiently large \(j\). In particular a target can have \(\limsup_{r\to\infty} S_r/r^2=\infty\), while its greedy permutation and inverse both converge to the identity in relative natural density.

**Proof.** Choose a computable integer function \(M(d)\ge1\) with \(b^{M(d)}\ge F(2b^d)\). Use canonical base-\(b\) words and let \(T\) consist of all integers represented by
\[
 w\,0^h\,1,\qquad |w|=d\ge1,\quad h\ge M(d),
\]
where \(w\) starts with a nonzero digit. The membership test examines the finitely many word splits preceding the final 1. For every positive prefix \(P\), take \(w\) to be its representation followed by a digit 1. The suffix \(1\,0^h\,1\) is canonical, and arbitrarily large \(h\) supply infinitely many valid extensions. Every member exceeds 1.

By Theorem 1 the corresponding permutation exists. Eventually 1 has been used, block lengths exceed 1, and \(n=S_j\) tends to infinity. At position \(n-1\) the entry is a nonterminal term, so Theorem 3 gives \(a(n-1)\ge n/2\) for all sufficiently large \(n\). The prefix \(P\) of block \(j\) therefore satisfies \(b^{\ell_b(P)}> n/2\).

Take a representation \(w0^h1\) of the target integer \(C_b(P,v_j)\). The suffix \(v_j\) exceeds 1 and begins with a nonzero digit. Its first digit must lie inside \(w\), because the padding consists of zeros and the final 1 alone would represent 1. Thus \(\ell_b(P)<d=|w|\), and \(v_j\) contains the entire padding, the final 1 and at least one digit of \(w\). In particular,
\[
 v_j\ge b^{h+1}\ge F(2b^d)\ge F(n).
\]
Choosing \(F(n)=n^3\) gives \(S_n\ge a(n)=v_j\ge n^3\) at all sufficiently large endpoints \(n\), which yields the divergent upper limit. The density results follow directly from Theorem 3 and Corollary 4. \(\square\)

This construction separates the universal permutation and density results from the quadratic boundary law, which requires extra information about the prime target.

## 8. A sufficient logarithmic prime-gap condition

**Conditional theorem 13.** Suppose all sufficiently large intervals \([x,x+C(\log x)^\kappa]\) contain a prime, where \(1\le\kappa<4/3\). Then
\[
 v_j=O_{b,\varepsilon}(S_j^{1/(2-\kappa)+\varepsilon})
\]
for every \(\varepsilon>0\). Consequently \(S_j\sim j^2/2\) and \(E(N)\sim\sqrt{2N}\).

**Proof.** Apply the interval construction of Corollary 9 with exponent \(\kappa\), \(n=S_j\), \(L=a(j)\), and \(h=j+1\). The choice of the least base power \(B\) above a sufficiently large constant times
\[
 \max\{b(n+1),h(\log(P+1)+\log(n+1))^\kappa\}
\]
gives \(v_j\le C_1(n+j(L\log n)^\kappa)\) for sufficiently large \(n\), with a fixed \(C_1\). Set \(e(n)=\log a(n)/\log n\) for \(n\ge2\). At endpoint indices \(n=S_j\) with \(j\ge2\), \(j\le\sqrt{2n}\) yields
\[
 e(n)\le \max\left\{1,\frac{\log j}{\log n}\bigl(1+\kappa e(j)\bigr)\right\}
       +O\left(\frac{\log\log n}{\log n}\right).
\]
At all other indices \(n\ge2\), \(e(n)\le1\). Since \(j<n\) and \(\kappa/2<1\), this recurrence first gives a uniform bound: choose \(t\) with \(\kappa/2<t<1\); for all sufficiently large \(n\), the coefficient of \(e(j)\) is at most \(t\) and the additive terms are bounded by a fixed constant. Induction with a sufficiently large constant bounds every \(e(n)\). As \(j\to\infty\) along endpoints, taking the upper limit \(A=\limsup e(n)\) in the recurrence gives \(A\le\max\{1,(1+\kappa A)/2\}\). Hence \(A\le1/(2-\kappa)\). The claimed power bound follows, and the strict inequality \(1/(2-\kappa)<3/2\) allows Theorem 5 to be applied. \(\square\)

The condition is stronger than the usual Cramér upper bound with exponent 2. The result identifies a sufficient uniform gap exponent; estimates specialized to the generated prefixes could provide a separate route to the quadratic law.

## 9. Amortized gap transfer

**Theorem 14.** Suppose every sufficiently large interval \([x,x+C(\log x)^\kappa]\) contains a prime, for a fixed \(\kappa\ge1\). Then
\[
 S_r=\frac{r(r+1)}2+O_{b,C,\kappa}\bigl(r^{\kappa+1/2}(\log r)^\kappa\bigr).
\]
In particular, for \(1\le\kappa<3/2\) the quadratic boundary law follows, and
\[
 E(N)=\sqrt{2N}+O_{b,C,\kappa}\bigl(N^{\kappa/2-1/4}(\log N)^\kappa\bigr).
\]
The usual conjectural Cramér bound \(\kappa=2\) gives \(S_r=O_b(r^{5/2}(\log r)^2)\), with the constant also depending on the conjectural gap constant.

**Proof.** The suffix interval construction in Corollary 9, with the fixed exponent \(\kappa\), gives
\[
 v_j\ll n+j(L\log n)^\kappa,\qquad n=S_j,\quad L=a(j),
\]
for sufficiently large \(j\). Indeed the logarithm of the upper search endpoint is \(O_b(L\log n)\); the interval supplies \(j+1\) distinct prime candidates beyond \(n\), enough to avoid the \(j-1\) earlier endpoint values. The finitely many small blocks can be included by increasing the implicit constant.

Write \(M=E(r)\), so \(S_M\le r\), \(M\le\sqrt{2r}\), and \(\sum_{j\le M}a(j)=S_M\). For \(\kappa\ge1\), the power-sum inequality gives \(\sum_{j\le M}a(j)^\kappa\le S_M^\kappa\le r^\kappa\). Therefore
\[
 V(r)\ll Mr+M(\log r)^\kappa\sum_{j\le M}a(j)^\kappa
 \ll r^{3/2}+r^{\kappa+1/2}(\log r)^\kappa .
\]
Theorem 5 gives the boundary estimate. For the inverse estimate, use \(m=E(N)\sim\sqrt{2N}\) and \(S_m\le N<S_{m+1}\). The displayed boundary bound at \(m\) and \(m+1\) gives \(N=m^2/2+O(m^{\kappa+1/2}(\log m)^\kappa)\). Dividing the difference of squares by \(m+\sqrt{2N}\) proves the asserted error term. \(\square\)

The power-sum argument extends the sufficient range in Theorem 13 from \(4/3\) to \(3/2\); Theorem 13 retains a pointwise endpoint bound.

## 10. Distributional second-order boundary law

Set \(c_j=v_j/S_j\). Let \(\mu_M=M^{-1}\sum_{j=1}^M\delta_{c_j}\) be the empirical probability measure of endpoint ratios.

**Theorem 15.** Assume \(\mu_M\) converges weakly to a probability measure \(\mu\), and the ratios are uniformly integrable in Cesaro mean:
\[
 \lim_{A\to\infty}\limsup_{M\to\infty}
 \frac1M\sum_{j\le M}c_j\,\mathbf 1_{\{c_j>A\}}=0 .
\]
Then \(\mu\) is supported on \([1,\infty)\), has finite first moment, and
\[
 \begin{aligned}
 S_r&=\frac{r(r+1)}2+K(\mu)r^{3/2}+o(r^{3/2}),\\
 E(N)&=\sqrt{2N}-K(\mu)(2N)^{1/4}+o(N^{1/4}),\\
 K(\mu)&=\frac{\sqrt2}{3}\int_{1}^{\infty}(c-3+2c^{-1/2})\,d\mu(c).
 \end{aligned}
\]
Moreover \(K(\mu)\ge0\), with equality exactly for \(\mu=\delta_1\).

**Proof.** The pointwise lower bound on \(v_j/S_j\) from Theorem 3 tends to 1. Weak convergence gives the support assertion, and uniform integrability gives a finite first moment and bounded Cesaro means of the ratios. Since \(S_j\le r\) for \(j\le M=E(r)\), we have \(V(r)\le r\sum_{j\le M}c_j=O(rM)=O(r^{3/2})\). Theorem 5 implies \(S_r\sim r^2/2\), and \(M\sim\sqrt{2r}\).

Define \(c_j^{(A)}=\min(c_j,A)\). The contribution of truncation to the excess sum in Theorem 10, divided by \(rM\), is bounded by \(M^{-1}\sum_{j\le M}c_j\mathbf 1_{\{c_j>A\}}\). For fixed \(A\), the uniform approximation \(S_j/r=(j/M)^2+o(1)\) for \(j\le M\) follows from \(S_j\sim j^2/2\) and \(M\sim\sqrt{2r}\), as in Theorem 11. Thus the truncated normalized sum equals
\[
 \frac1M\sum_{j\le M}\left(c_j^{(A)}(j/M)^2-1\right)_++o(1).
\]

For any continuous bounded function \(g\) of the ratio and \(0\le u<v\le1\), weak convergence of the empirical measures at \(\lfloor vM\rfloor\) and \(\lfloor uM\rfloor\) gives
\[
 \frac1M\sum_{uM<j\le vM}g(c_j)\longrightarrow (v-u)\int g\,d\mu.
\]
Approximating the continuous function \((\min(c,A)x^2-1)_+\) uniformly in \(x\in[0,1]\) by a step function in \(x\), with bounded continuous coefficient functions in \(c\), proves convergence of the truncated sum to
\[
 \int_0^1\int(\min(c,A)x^2-1)_+\,d\mu(c)\,dx.
\]
Uniform integrability and monotone convergence now permit \(A\to\infty\). Multiplication by \(M/\sqrt r\to\sqrt2\) and Theorem 10 give the second-order coefficient. For \(c\ge1\),
\[
 \int_0^1(cx^2-1)_+\,dx=\frac{c-3+2/\sqrt c}{3}.
\]
The inverse expansion follows by the argument in Theorem 11. The integrand is nonnegative and strictly positive for \(c>1\), giving the equality characterization. \(\square\)

Theorem 11 is recovered by taking \(\mu=\delta_c\). This distributional form accommodates fluctuating endpoint ratios and allows rare unbounded ratios under the stated tail condition.

## 11. Modular distribution of block boundaries

Write \(T_x=x(x+1)/2\). Partition the first \(R\) entries into maximal runs of consecutive increasing values: a run is an interval on which \(a(i+1)=a(i)+1\). Let \(B(R)\) denote the number of runs.

**Lemma 16.** In the setting of Theorem 1,
\[
 B(R)\le 3E(R)+3.
\]
On each run the integer \(C_i=S_i-T_{a(i)}\) is constant.

**Proof.** An adjacent pair involving an endpoint contributes at most two breaks per endpoint. The pair involving the initial seed contributes at most one further break. Every remaining adjacent pair consists of two successive least-unused selections. These selections form a strictly increasing subsequence. If such a pair skips an integer, the skipped integer has already been used as a seed or endpoint: an earlier least-unused selection is smaller than the first term of the pair. The skipped intervals of different pairs are disjoint. Charging each of these breaks to one skipped integer gives at most \(E(R)+1\) further breaks. Adding one for the initial run proves the bound. For a consecutive increasing pair,
\[
 S_{i+1}-S_i=a(i+1)=T_{a(i)+1}-T_{a(i)},
\]
so the asserted integer is invariant along the run. \(\square\)

**Theorem 17.** For every positive integer \(m\), every residue \(u\pmod m\), and every \(R\ge1\),
\[
 \left|\#\{i\le R:a(i)\equiv u\pmod m\}-R/m\right|\le B(R).
\]
For every \(k\ge1\), put \(m=2^k\). Uniformly in \(k\), every residue \(t\pmod m\) and each parity \(\epsilon\in\{0,1\}\) satisfy
\[
 \left|\#\{i\le R:S_i\equiv t\pmod m,\ a(i)\equiv\epsilon\pmod2\}
 -\frac{R}{2m}\right|\le B(R).
\]
In particular,
\[
 \left|\#\{i\le R:S_i\equiv t\pmod{2^k}\}
 -\frac{R}{2^k}\right|\le 2B(R)=O(\sqrt R),
\]
with an absolute implicit constant independent of \(k\).

**Proof.** Each increasing run visits consecutive integers \(x=a(i)\). Their residue counts modulo \(m\) differ from the run length divided by \(m\) by at most one. Summing over the runs proves the first claim.

On a run, \(S_i=T_x+C\) for a fixed integer \(C\). For a fixed parity \(x=\epsilon+2z\), expand
\[
 T_{\epsilon+2z}=T_\epsilon+z(2z+2\epsilon+1).
\]
The difference of the polynomial values at \(z\) and \(w\) is
\[
 (z-w)\bigl(2(z+w)+2\epsilon+1\bigr).
\]
The second factor is odd, so equality modulo \(2^k\) holds exactly when \(z\equiv w\pmod{2^k}\). The polynomial therefore permutes the residues modulo \(2^k\). Over any \(2m\) consecutive values of \(x\), each pair \((T_x+C\bmod m,x\bmod 2)\) occurs exactly once. Splitting a run into complete periods and a final partial period gives discrepancy at most one for each pair. Sum over the runs, then over the two parities for the marginal assertion. Lemma 16 and the bound on \(E(R)\) complete the proof. \(\square\)

**Theorem 18.** For an odd prime \(p\), let \(\chi_p\) be the quadratic character with \(\chi_p(0)=0\). Then
\[
 \begin{aligned}
 \#\{i\le R:S_i\equiv t\pmod p\}
 &=\frac{R}{p}+\frac1p\sum_{i=1}^R
       \chi_p(8(t-C_i)+1)+\eta,\\
 |\eta|&\le 2B(R).
 \end{aligned}
\]
In particular the count is at most \(2R/p+2B(R)\), uniformly in \(p\) and \(t\).

**Proof.** On each run, \(C_i=C\) is constant. The congruence \(T_x+C\equiv t\pmod p\) is equivalent to
\[
 (2x+1)^2\equiv8(t-C)+1\pmod p.
\]
Each complete period of \(p\) consecutive integers \(x\) supplies exactly \(1+\chi_p(8(t-C)+1)\) solutions. The residual part of the run has at most two solutions, and its expected count from the complete-period proportion is between zero and two. Thus the run discrepancy is at most two. Summation proves both claims. \(\square\)

**Corollary 19.** In every even base, for prime runs,
\[
 \#\{j\le R:v_j\ne S_j\}\ge R/2-O(\sqrt R).
\]
In fact at least \(R/2-O(\sqrt R)\) of the differences \(v_j-S_j\) are odd and hence nonzero.

**Proof.** Theorem 17 with \(k=1\) gives \(R/2+O(\sqrt R)\) even endpoint positions. All sufficiently late concatenated primes exceed 2, and in an even base the concatenation has the parity of its final integer. Thus \(v_j\) is odd for all sufficiently large \(j\). Each even endpoint position then contributes an odd difference. \(\square\)

The dyadic law and the odd-prime character formula depend on the consecutive-integer runs of the greedy permutation. The prime condition supplies the additional parity obstruction in Corollary 19. These results hold independently of the endpoint growth conjectures.

**Proposition 20 (pending values).** At every nonterminal position \(i\ge2\), set \(x=a(i)\) and
\[
 Q_i=(\{2\}\cup\{v_j:S_j<i\})\cap(x,\infty).
\]
Then
\[
 i=x+|Q_i|,\qquad C_i=\sum_{q\in Q_i}q,\qquad
 S_i-T_i=\sum_{q\in Q_i}(q-x)-T_{|Q_i|}.
\]
In particular \(a(i)=i\) exactly when \(Q_i\) is empty. In an even base with prime targets, all sufficiently late nonterminal positions satisfy
\[
 S_i-i\equiv T_{a(i)-1}\pmod2.
\]

**Proof.** At the least-unused selection \(x\), all integers from 1 through \(x\) have entered the permutation. All earlier least-unused selections are smaller than \(x\), so the remaining used values are exactly \(Q_i\). Counting and summing this disjoint union give \(i=x+|Q_i|\) and \(S_i=T_x+\sum_{q\in Q_i}q\). Subtract \(T_i=T_x+x|Q_i|+T_{|Q_i|}\) for the third identity. The fixed-point criterion follows from the first identity. For even bases, every endpoint suffix is odd once its concatenation exceeds 2. There are finitely many even exceptional values, and \(x\to\infty\) along the nonterminal positions. Eventually every element of \(Q_i\) is odd, giving \(C_i\equiv|Q_i|=i-x\pmod2\). The final congruence follows from \(T_x-x=T_{x-1}\). \(\square\)

The pending values thus give the run invariant in the odd-prime character formula a direct expression in terms of earlier endpoints. Their cardinality is exactly the downward displacement at each ordinary position.

## 12. A converse to the second-order boundary law

Put \(\Delta(N)=S_N-T_N\), \(T_N=N(N+1)/2\), and
\[
 A(N)=\sum_{S_j\le N}(v_j-S_j)_+ .
\]
The distinction between \(A(N)\) and the excess in Theorem 10 is that the latter measures the part of each forward jump still outstanding at index \(N\).

**Lemma 21 (amortized outstanding excess).** For every \(N\ge2\) and \(0<\delta\le1\), define \(r_k=N(1+\delta)^{-k}\) and \(K=\lfloor\log N/\log(1+\delta)\rfloor\). Then
\[
 \Delta(N)\le A(N)+\frac{d_N(d_N-1)}2,\qquad
 A(N)\le\sum_{k=0}^{K}\Delta(\lfloor r_k\rfloor)+\delta N E(N).
\]
Consequently, for every fixed \(\beta\ge3/2\),
\[
 \Delta(N)=o(N^\beta)\quad\Longleftrightarrow\quad A(N)=o(N^\beta).
\]

**Proof.** The first bound follows from Theorem 10 and \(S_j\le N\) for all contributing endpoints. For the second bound, partition the endpoint indices \(S_j\le N\) into disjoint bins \((r_{k+1},r_k]\), \(0\le k\le K\). These bins cover all positive integer indices up to \(N\). For an endpoint in bin \(k\), write \(s=S_j\), \(r=\lfloor r_k\rfloor\). Since \(s\le r\le r_k\),
\[
 (v_j-s)_+\le(v_j-r)_++r-s
 \le(v_j-r)_++\delta r_k.
\]
The sum of the first terms in each bin is at most \(\Delta(r)\) by Theorem 10. Here \(\Delta(1)=1\) also satisfies the required inequality, as there is no endpoint at 1. Summing the second terms over the disjoint bins gives at most \(\delta NE(N)\).

If \(A(N)=o(N^\beta)\), the first bound and \(d_N=O(\sqrt N)\) give the required estimate for \(\Delta(N)\). Conversely fix \(\delta>0\). The geometric sum of \(r_k^\beta\) is \(O_{\delta,\beta}(N^\beta)\). If \(\Delta(n)=o(n^\beta)\), the terms with \(\lfloor r_k\rfloor\) above any fixed threshold contribute an arbitrarily small multiple of this bound; the remaining finitely many scales contribute \(O_{\delta}(1)\) for a fixed threshold. Thus \(\sum_k\Delta(\lfloor r_k\rfloor)=o(N^\beta)\). Dividing the second bound by \(N^\beta\) gives a limit superior at most \(\sqrt2\delta\), since \(E(N)\le\sqrt{2N}\) and \(\beta\ge3/2\). Send \(\delta\) to zero. \(\square\)

**Theorem 22 (critical second-order equivalence).** For every target in Theorem 1,
\[
 \Delta(r)=o(r^{3/2})
 \quad\Longleftrightarrow\quad
 \frac1M\sum_{j=1}^M\left|\frac{v_j}{S_j}-1\right|\longrightarrow0.
\]
These conditions are also equivalent to \(E(N)=\sqrt{2N}+o(N^{1/4})\).

**Proof.** Set \(c_j=v_j/S_j\). Theorem 3 gives \(c_j\ge 1-O(S_j^{-1/2})\), and \(S_j\ge j(j+1)/2\), so the mean negative part of \(c_j-1\) is \(O(\log(M+1)/M)\).

Assume the mean absolute deviation tends to zero. For \(M=E(r)\),
\[
 A(r)=\sum_{j\le M}S_j(c_j-1)_+
 \le r\sum_{j\le M}(c_j-1)_+=o(rM)=o(r^{3/2}).
\]
Lemma 21 gives the first condition.

Conversely suppose \(\Delta(r)=o(r^{3/2})\). Then \(S_j\sim j^2/2\), and Lemma 21 gives
\[
 \sum_{j\le M}S_j(c_j-1)_+=A(S_M)=o(M^3).
\]
For \(M/2<j\le M\), \(S_j\ge M^2/8\), so \(\sum_{M/2<j\le M}(c_j-1)_+=o(M)\). Summing over dyadic index intervals proves \(\sum_{j\le M}(c_j-1)_+=o(M)\): above a fixed threshold each interval contributes at most an arbitrarily small constant times its upper index, whose geometric sum is at most \(2M\), and the finitely many smaller indices contribute a fixed constant. Add the negative-part estimate.

The forward inverse expansion follows from \(S_m\le N<S_{m+1}\) with \(m=E(N)\), as in Theorem 11 with coefficient zero. Conversely \(E(S_r)=r\) exactly. Substitution in the proposed inverse estimate gives \(r=\sqrt{2S_r}+o(S_r^{1/4})\); this first implies \(S_r\sim r^2/2\) and then, by squaring, \(\Delta(r)=o(r^{3/2})\). \(\square\)

Theorem 22 requires neither a limiting endpoint-ratio distribution nor a uniform bound on individual ratios. It characterizes the zero second-order coefficient by convergence in empirical \(L^1\).

**Corollary 23 (quantitative critical estimate).** If \(\Delta(N)=O(N^\beta)\) for some \(1\le\beta<3/2\), then
\[
 A(N)=O(N^{(\beta+3/2)/2}),\qquad
 \frac1M\sum_{j\le M}|c_j-1|=O(M^{\beta-3/2}).
\]
Conversely, if the latter mean is \(O(M^{-\gamma})\) for some \(0<\gamma\le1\), then
\[
 \Delta(N)=O(N^{3/2-\gamma/2}+N).
\]

**Proof.** In Lemma 21 the geometric sum is \(O(N^\beta/\delta)\), with a constant independent of \(0<\delta\le1\), since \(1-(1+\delta)^{-\beta}\gg_\beta\delta\). Balance this term with \(O(\delta N^{3/2})\) by choosing \(\delta=N^{(\beta-3/2)/2}\). This gives the first bound. As \(S_M\asymp M^2\), the sum of \((c_j-1)_+\) on \(M/2<j\le M\) is \(O(M^{\beta-1/2})\). The dyadic sum has the same order since \(\beta-1/2>0\). The mean negative part is \(O(\log(M+1)/M)\), which is smaller than the stated bound.

For the converse let \(M=E(N)\). Then \(A(N)\le N\sum_{j\le M}(c_j-1)_+=O(NM^{1-\gamma})=O(N^{3/2-\gamma/2})\), and the first bound of Lemma 21 gives the result. \(\square\)

## 13. Invertible odd-modulus transfer

For a fixed odd positive integer \(m>1\), write \(e_m(x)=\exp(2\pi\mathrm i x/m)\). Define
\[
 F_R(h)=\frac1R\sum_{i\le R}e_m(hS_i),\qquad
 H_R(h)=\frac1R\sum_{i\le R}e_m(hC_i),\qquad
 G_m(h)=\frac1m\sum_{x=0}^{m-1}e_m(hT_x).
\]

**Theorem 24.** For every \(h\) modulo \(m\),
\[
 |F_R(h)-G_m(h)H_R(h)|\le \frac{2mB(R)}R,\qquad
 |G_m(h)|=\sqrt{\frac{\gcd(h,m)}m}.
\]
In particular, the boundary sequence \((S_i)\) is equidistributed modulo \(m\) if and only if the invariant sequence \((C_i)\) is equidistributed modulo \(m\).

More generally, for every \(m=2^kq\) with \(q\) odd, the boundary sequence is equidistributed modulo \(m\) if and only if \((C_i)\) is equidistributed modulo \(q\) (with modulus 1 automatic).

**Proof.** On each of the \(B(R)\) increasing runs, the invariant is constant and the values \(a(i)\) are consecutive integers. For odd \(m\), \(T_x\bmod m\) has period \(m\). Splitting each run into full periods and a remainder of length less than \(m\) bounds the difference between its character sum and its length times \(e_m(hC)G_m(h)\) by \(2m\). This proves the first bound.

For the magnitude, let \(d=\gcd(h,m)\), \(l=m/d\). At \(h=0\) the assertion is immediate. Otherwise \(G_m(h)=G_l(h/d)\), where \(h/d\) is coprime to the odd integer \(l\). For a coprime frequency \(u\) modulo \(l\), expand the squared magnitude using a difference variable \(t=x-y\):
\[
 |lG_l(u)|^2=
 \sum_{t=0}^{l-1}e_l(uT_t)\sum_{y=0}^{l-1}e_l(uty)=l.
\]
The inner character sum vanishes unless \(t=0\), which proves the formula. Thus each odd-modulus multiplier is nonzero. Since \(B(R)=O(\sqrt R)\), the transfer error tends to zero for fixed \(m\). The finite Fourier criterion for equidistribution proves the equivalence.

For general \(m=2^kq\), consider a character \(e_m(hx)\) of order \(l=m/\gcd(h,m)\). If \(l\) is odd, the preceding argument applies modulo \(l\), and equidistribution of \(C_i\bmod q\) makes its nontrivial character mean vanish. If \(l=2^s u\) with \(s\ge1\) and \(u\) odd, the triangular sequence has period \(2^{s+1}u\) modulo \(l\). The Chinese remainder theorem makes \(x\bmod 2^{s+1}\) and \(x\bmod u\) independent across a complete period. Theorem 17 gives uniform triangular residues modulo \(2^s\), so the mean of the primitive character of order \(l\) vanishes. On every run, complete periods then cancel and the remainder contributes \(O_m(1)\). Hence \(F_R(h)\to0\) for all nontrivial frequencies of even order. This proves sufficiency; necessity follows by reducing boundary equidistribution modulo \(m\) to modulo \(q\), and applying the odd-modulus equivalence. \(\square\)

**Corollary 25 (sharpness of the universal modular law).** For the abstract target \(T=\{2,3,4,\ldots\}\) in any base, the greedy permutation is \(2,1,3,4,5,\ldots\), and \(S_i=T_i\) for \(i\ge2\). Therefore its boundaries are equidistributed modulo \(m\) exactly when \(m\) is a power of two (including \(m=1\)).

**Proof.** The first block \(2,1\) has a target concatenation, and all subsequent least-unused choices satisfy the target condition. Hence \(C_i=0\) for all \(i\ge3\). Apply Theorem 24. \(\square\)

This example separates the unconditional dyadic law from the genuinely target-dependent distribution modulo odd integers.

## 14. Unbounded forward jumps for prime targets

For prime runs in base \(b\ge2\), define the record forward displacement
\[
 J(N)=\max\bigl(\{0\}\cup\{v_j-S_j:S_j\le N\}\bigr).
\]

**Lemma 26 (bounded-displacement recovery).** Suppose \(J(N)\le C\), where \(C\ge1\) is an integer. Then for every \(2\le i\le N\),
\[
 i\notin\bigcup_{S_\ell\le N}[S_\ell,S_\ell+C]
 \quad\Longrightarrow\quad S_i=T_i .
\]
If \(s=S_j\le N\) and \(a(j)\ge C+1\), then
\[
 \{a(1),\ldots,a(s-1)\}=\{1,\ldots,s-1\},\qquad
 d_j:=v_j-s\in[0,C],\qquad S_s=T_s+d_j,
\]
provided \(s-1\ge2\).

**Proof.** Every ordinary term after the seed is at most its index, and the seed has value 2. For \(i\) outside the displayed intervals, every earlier endpoint \(t\le i\) satisfies \(t+C<i\), so its value is at most \(i\). All \(i\) distinct used values are therefore in \([1,i]\), establishing the first identity. For the second claim, all endpoint indices preceding \(s\) are at most \(S_{j-1}=s-a(j)\le s-C-1\); their values are at most \(s-1\). The same counting argument gives the used set immediately before \(s\). Greedy selection at \(s\) then requires \(v_j\ge s\); the assumed record bound gives the other inequality. The prefix-sum identity follows. \(\square\)

**Theorem 27 (unconditional record growth).** In every integer base \(b\ge2\), the self-describing prime-run permutation satisfies
\[
 \limsup_{j\to\infty}(v_j-S_j)=+\infty.
\]
In fact, as \(N\to\infty\),
\[
 J(N)\gg_b \log\log\log N .
\]

**Proof.** Fix an integer \(C\ge1\). We construct an upper bound \(N_C\) for an index witnessing \(J(N_C)>C\).

For every integer \(z\in[-C,C]\), choose a distinct odd prime \(p_z\nmid b\) and a residue \(r_z\) with
\[
 r_z^3+r_z+2z\equiv0\pmod{p_z}.
\]
Here is an elementary effective construction. Start with \(M=2b\). For \(z=0\) take a prime factor of \(M+1\), and set \(r_0=0\). For \(z\ne0\), put \(c=2z\), \(u=cM\), and take a prime factor of
\[
 \frac{u^3+u+c}{c}=c^2M^3+M+1 .
\]
The integer on the right exceeds 1 and is congruent to 1 modulo \(M\), so its prime factors are coprime to \(M\). Take \(r_z=u\bmod p_z\). After each choice replace \(M\) by \(Mp_z\). This ensures distinct primes, all coprime to \(2b\). At each step,
\[
 M_{\rm new}\le (4C^2+2)M_{\rm old}^4.
\]
At the end, \(\log M=O_b(4^{2C+1}\log(C+2))\). The Chinese remainder theorem gives one residue class \(r_*\bmod Q\), \(Q=\prod_zp_z\le M\), satisfying every congruence. Let \(H\) be the least common multiple of the multiplicative orders of \(b\) modulo the \(p_z\); then \(H\le\prod_z(p_z-1)\le M\).

Choose fixed real numbers \(1<\lambda<\mu<b\). Choose a positive multiple \(k\) of \(H\) sufficiently large that, with \(X=b^{(k-1)/2}\),
\[
 X\ge K_b(C+3)^2M^2,
\]
where \(K_b\) is a sufficiently large constant depending only on \(b,\lambda,\mu\). The least such positive multiple satisfies \(k=O_b(M+\log(C+3))\). Put \(N_C=b^k\). Assume \(J(N_C)\le C\).

Consider the integers \(j\) in
\[
 \sqrt{2\lambda}\,X\le j\le\sqrt{2\mu}\,X,\qquad
 j\equiv r_*\pmod Q.
\]
There are \(\gg_b X/Q\) such integers for large \(X/Q\). Exclude any \(j\) for which one of \(j,j-1,j-2\) lies in a recovery interval \([S_\ell,S_\ell+C]\). The number excluded is at most \((C+3)E(\lceil\sqrt{2\mu}X\rceil)\), which is \(O_b((C+3)\sqrt X)\). By the choice of \(K_b\) and \(Q\le M\), at least one candidate remains. All three indices lie between 2 and \(N_C\), so Lemma 26 gives
\[
 S_j=T_j,\quad S_{j-1}=T_{j-1},\quad S_{j-2}=T_{j-2}.
\]
In particular, blocks \(j\) and \(j-1\) have lengths \(j\) and \(j-1\), both exceeding \(C+1\). Their endpoints lie below \(N_C\): indeed \(T_j\le\mu b^{k-1}+O_b(X)\), and \(\mu<b\). By the same margin, \(T_{j-1}>b^{k-1}\) and \(T_j+C<b^k\). Lemma 26 gives \(S_{S_j}=T_{S_j}+d_j\) and \(S_{S_{j-1}}=T_{S_{j-1}}+d_{j-1}\) with both displacements in \([0,C]\).

Every entry of block \(j\) is between \(S_{j-1}\) and \(S_j+C\). The lower bound follows because all positive integers below \(S_{j-1}\) have already been used immediately before that endpoint. The upper bound holds for ordinary entries by their index bound, and for the final entry by \(J(N_C)\le C\). Hence every block entry has exactly \(k\) base-\(b\) digits.

The concatenation of the block entries is a prime \(P_j\). Since \(k\) is a multiple of \(H\), concatenation of these equal-length strings is congruent to their sum modulo every \(p_z\). But the block sum is
\[
 \begin{aligned}
 S_{S_j}-S_{S_{j-1}}
 &=T_{T_j}-T_{T_{j-1}}+d_j-d_{j-1}\\
 &=\frac{j(j^2+1)}2+d_j-d_{j-1}.
 \end{aligned}
\]
Taking \(z=d_j-d_{j-1}\in[-C,C]\), the prescribed congruence of \(j\) implies \(p_z\mid P_j\), since \(p_z\) is odd. Each block entry is at least \(b^{k-1}=X^2>M\ge p_z\), so \(P_j>p_z\). This contradicts primality. We conclude that \(J(N_C)>C\).

Finally,
\[
 \log N_C=k\log b=O_b(M+\log(C+3)),\qquad
 \log M=O_b(4^{2C+1}\log(C+2)).
\]
Thus for some constant \(K'_b>0\), uniformly for \(C\ge1\),
\[
 N_C\le \exp\!\bigl(\exp(\exp(K'_b(C+1)))\bigr).
\]
For sufficiently large \(N\), choose \(C=\lfloor(\log\log\log N)/(2K'_b)\rfloor\); then \(N_C\le N\) and monotonicity gives \(J(N)>C\). This proves the quantitative lower bound and hence the divergent upper limit. \(\square\)

The argument uses the common digit length to reduce the block prime modulo finitely many chosen primes to a cubic polynomial in its block index. A bounded forward displacement would force exact recovery of the permutation away from sparse endpoint neighborhoods, so the Chinese remainder theorem can simultaneously obstruct every possible bounded endpoint-displacement difference. The result permits \(v_j/S_j\to1\): the necessary absolute displacement can remain small compared with \(S_j\).

## 15. Exploratory computation

The program `explore.cpp` generates complete decimal prime runs using GMP probable-prime decisions. Compile with
```sh
c++ -O2 -std=c++17 explore.cpp -lgmpxx -lgmp -o explore
./explore 120
```

The resulting 120-block experiment reaches index 7471. The first 11 complete blocks agree with the exact certificate verifier; the early blocks also agree with Hasler's 2010 computation. The final block has length 115, endpoint value 7571, and a 460-digit probable prime. Across all 120 blocks, the mean endpoint ratio is approximately 1.48327, the median is 1.27073, the mean over the last 20 blocks is 1.19357, and 14 ratios exceed 2. The largest concatenation has 756 digits. The empirical boundary ratio \(S_{120}/(120\cdot121/2)\) is approximately 1.02906.

These are exploratory data based on probable-prime testing beyond the certified prefix. The distributional limit, uniform integrability and the unconditional quadratic boundary law remain mathematical targets.

## 16. Numerical check and next questions

Run `python verify.py` with Python 3.8 or later, using the standard library. The verifier certifies all 76 published terms and 11 complete blocks, including 416 rejected unused candidates. The file `prime_runs_certs.txt` gives complete factorizations of $p-1$ and Lucas witnesses for 81 primes, ordered by increasing size with 2 as the base case. The verifier checks the factorization, the Fermat congruence, and the required gcd conditions for each prime factor of $p-1$. Each smaller unused endpoint candidate has a compositeness witness, either a nontrivial divisor or a failed strong probable-prime test. The 76-term prefix and all certificates were independently checked with integer arithmetic; the excess identity was checked at every index from 2 through 76.

Run `python verify_modular.py` to check the modular and pending-value results. The Python check passed on the 76 certified terms (25 increasing runs, 11 endpoints) and a synthetic 25,000-term greedy prefix (96 increasing runs, 32 endpoints), including dyadic moduli through 1024, eight odd primes, joint parity counts and exact pending-value identities. The synthetic endpoint rule selects unused integers with a deterministic offset from the least unused integer.

Run `python verify_transfer.py` for the amortized inequalities, finite residue convolution and Gauss-sum magnitudes, checked locally on the 76 certified terms and two synthetic 25,000-term prefixes. The bounded-displacement recovery and cubic block-sum identities were also checked on four synthetic 25,000-term prefixes with displacement caps 1, 2, 5 and 10, yielding 146, 129, 84 and 29 eligible blocks respectively. The proof of Theorem 27 supplies the universal CRT obstruction.

Next mathematical targets: a prime-specific excess estimate sufficient for \(S_r\sim r^2/2\), empirical convergence of endpoint ratios in \(L^1\), and the distribution of the pending-value invariant modulo odd integers. Next manuscript tasks: literature audit and canonical LaTeX/PDF preparation.
