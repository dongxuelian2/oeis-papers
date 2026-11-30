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

## 4. Numerical check and next questions

Run `python verify.py` with SymPy 1.14. The script reproduces the 76 terms displayed in A231206 and checks the endpoint count, block lengths, distinctness, and displacement bounds. Eleven blocks are completed; nine endpoint searches use inputs below \(2^{64}\), where SymPy's primality decision is deterministic. Two searches use its larger-integer probable-prime test. The universal proofs above use exact primality.

Next mathematical targets: growth of the exceptional endpoint values, sharper asymptotics of \(S_r\), and effective suffix bounds. Next manuscript tasks: literature audit, exact certificates for the larger numerical examples, and canonical LaTeX/PDF preparation.
