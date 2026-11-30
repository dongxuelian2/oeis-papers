# WIP: Self-describing prime-run permutations

Sources: [A231206](https://oeis.org/A231206), [A231207](https://oeis.org/A231207), and [Angelini and Hasler's original discussion (2010)](https://www.cetteadressecomportecinquantesignes.com/PrimeRuns.htm).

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

The comment on [A231207](https://oeis.org/A231207) describes endpoint values typically about twice their neighbors. A uniform linear endpoint bound would suffice for the quadratic boundary asymptotic. Theorem 5 identifies the exact cumulative condition required.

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

## 6. Numerical check and next questions

Run `python verify.py` with Python 3.8 or later, using the standard library. The verifier certifies all 76 published terms and 11 complete blocks, including 416 rejected unused candidates. The file `prime_runs_certs.txt` gives complete factorizations of $p-1$ and Lucas witnesses for 81 primes, ordered by increasing size with 2 as the base case. The verifier checks the factorization, the Fermat congruence, and the required gcd conditions for each prime factor of $p-1$. Each smaller unused endpoint candidate has a compositeness witness, either a nontrivial divisor or a failed strong probable-prime test. All numerical checks passed locally.

Next mathematical target: the unconditional cumulative endpoint estimate \(V(r)=o(r^2)\), or a counterexample to the quadratic boundary asymptotic. Next manuscript tasks: literature audit and canonical LaTeX/PDF preparation.
