# Square values of the Lucas–Pell sum (A060405)

Let \(L_0=2,L_1=1,L_{n+2}=L_{n+1}+L_n\) and
\(P_0=0,P_1=1,P_{n+2}=2P_{n+1}+P_n\).
Write \(a_n=L_n+P_n\), as in [A060405](https://oeis.org/A060405).

**Classification target.** Determine all \((n,x)\in\mathbb Z_{\ge0}^2\)
with \(a_n=x^2\). The candidate answer is \((3,3)\).

**Canonical manuscript.** [main.tex](main.tex) and compiled [main.pdf](main.pdf).

## Current square classification

The [four-anchor theorem](anchor-forcing.md) reduces every square index
to one of the four classes \(3,-3,-2,-1\pmod{720720}\).
The [norm descent](norm-descent.md) excludes the even class at every
nonnegative index. On the three odd classes, the
[extended lifting certificate](extended-lifting.md) gives
\[
 0\le n\le10^{1200},\quad a_n=x^2,\quad x\ge0
 \quad\Longleftrightarrow\quad(n,x)=(3,3).
\]
The Gaussian part of the norm descent gives prime-factor conditions
on divisors of \(n-2\) and \(n+2\). On the branch \(r=-1\), every
prime factor of \((n-2)/3\) must be a quadratic residue modulo 5.
The parity conclusion on this branch applies to every divisor of
\(n-2\), including divisors divisible by 3.
The global classification on the three odd branches remains open.

## Exact periods and elementary gap principle

For \(h\ge1\), set \(G(h)=\gcd_{0\le j<4}(a_{h+j}-a_j)\).
The [period theorem](period-and-gap.md) gives
\[
 G(h)=
 \begin{cases}
 1&h\text{ odd},\\
 \gcd(L_k,2Q_k)&h=2k,\ k\text{ odd},\\
 \gcd(5F_k,2P_k)&h=2k,\ k\text{ even}.
 \end{cases}
\]
Here \(Q_k\) is the half companion Pell sequence. A modulus admits
period \(h\) precisely when it divides \(G(h)\).
This characterizes all congruence tests with a specified period.

The same note proves, independently of the Subspace Theorem, that for every
positive integer \(d\), every \(0\le r<4\) and every integer \(m_0\ge50\),
at most 14 indices \(m\in[m_0,m_0+\lfloor m_0/5\rfloor]\) satisfy
\(a_{4m+r}=dx^2\). This uniform effective gap principle complements the
ineffective asymptotic upper bound on the last square index.

## Exact local square geometry

The [local geometry theorem](local-geometry.md) determines the square
conditions at all six primes dividing \(720720\). On the zero-anchor
branch \(n=720720t-1\), the primes \(2,3,7,11,13\) have exact
valuation and unit formulas in \(t\); at 5 there are two simple
analytic roots, \(0\) and a nonintegral \(\tau\in1+5\mathbb Z_5\),
with exact square criteria on both neighborhoods.
The [local certificate](verify_local_geometry.py) verifies the
matrix constants and lifts \(\tau\) modulo \(5^{24}\).
The other three anchors automatically satisfy the local square
condition at all six base primes.
The same note bounds the degree of the normalized reduction by three
at every prime using a sufficiently deep period. For odd residue
classes the bound is two at every prime \(5<p<10^6\). The exact formula
at the zero anchor classifies the linear and quadratic cases.

The same note uses Baker–Brumer logarithmic independence to show
that each of the four anchor branches contains infinitely many
nonnegative indices passing the local square test at every prime
in any specified finite set, even when all prime powers are allowed.
A local proof of the unrestricted classification must therefore
use primes depending on the candidate index, or an independent
global argument.

## Variable-prime obstructions

The [Frobenius descent theorem](variable-primes.md) gives, for
even \(k\), primes \(p>5\), and \(e\ge1\),
\[
 a_{r+kp^e}\equiv L_{r+(5/p)^e k}+P_{r+(2/p)^e k}\pmod p,
\]
where the parentheses denote Legendre symbols. In particular
\(a_{r+kp^{2j}}\equiv a_{r+k}\pmod p\).
This allows a variable obstruction from primes dividing an index offset.

Combining the composite and zero-anchor divisibility certificates
gives final divisor lengths 429, 439, 342 and 3483 for the anchors
\(3,-3,-2,-1\), respectively. The
[exact witness certificate](verify_variable_primes.py) proves
square-class independence for the four mixed recurrence values
associated with each of these divisors. For indices \(r+D_rp^e\),
the variable test modulo the multiplier prime excludes a density
\(1/2\) of primes for either exponent parity and a density \(5/16\)
for both parities simultaneously.

For every fixed finite set of local primes there are infinitely many
indices in each anchor branch that pass the entire fixed set of tests
but fail this variable-prime test. The remaining coverage question is
the exclusion of every nonzero offset in the three odd classes.

## Offset-prime limitations and global square-class constraints

The [offset-prime counterexample](smooth-support.md) shows that for
\(r\in\{3,-3,-2,-1\}\) and \(K=(N!)^2\), \(N\ge13\),
every prime divisor \(p\mid K\) satisfies \(a_{r+K}\equiv a_r\pmod{p^3}\).
For the nonzero anchors these are actual local squares at all such
primes. Thus offset-prime nonresidue tests leave untouched those
candidates whose offsets inherit all local square residues modulo \(p^3\).

The same note gives an exact square-class criterion on the zero
anchor for fixed prime supports and sufficiently divisible offsets.
With \(h_2=48,\ h_3=24,\ h_5=3000,\ h_p=p(p^2-1)\) for \(p>5\),
let \(H_N=\operatorname{lcm}_{p\le N}h_p\), with prime \(p\).
The [certificate](verify_smooth_support.py) excludes every positive
\(N\)-smooth multiple \(k\) of \(H_N\) as a square offset
\(a_{k-1}\), for every \(13\le N\le100000\).

The [global square-class obstruction](forced-squareclass.md) requires
no smoothness assumption. Let \(F\) be the 832 previously forced
primes, \(D=720720\prod_{p\in F}p\), and
\(E=7\cdot11\cdot13\prod_{p\in F}p\).
Any square index on the zero anchor must satisfy
\(n+1=5^\delta E d y^2\), where \(d\) is positive squarefree,
coprime to \(D\), and has a prime divisor at least 9857.
Also \(d\equiv17\pmod{24}\) for \(\delta=0\), or
\(d\equiv13\pmod{24}\) for \(\delta=1\).
The [dual character certificate](verify_forced_signatures.py)
combines 838 local quadratic characters, and proves the exclusion
with an explicit separating vector involving 420 odd primes.
These are structural restrictions on unbounded indices; the full
square classification is still open.

## Archimedean separation

The [square-gap theorem](square-gap.md) proves that, for each fixed
positive integer \(d\),
\[
 \lim_{n\to\infty}\frac1n\log\min_{x\in\mathbb Z}|a_n-dx^2|
 =\tfrac12\log(1+\sqrt2).
\]
The squarefree kernel tends to infinity. In addition, combining the
fixed-exponent theorem below with the general Shorey–Stewart–Pethő
exponent bound yields finiteness of all perfect powers with varying
exponents. The gap proof provides an asymptotic rate while leaving the
effective index threshold open.

## Higher-power separation

The [fixed-exponent gap theorem](power-gaps.md) extends the asymptotic
distance result to all fixed exponents \(k\ge3\), with a cubic resonance
on \(n=3m\). For every \(m\ge1\), the unique nearest cube to \(a_{3m}\)
is \((2P_m)^3\), at distance \(L_{3m}+3(-1)^mP_m>0\).
For all \(k\ge4\), and for cubes on the other two residue classes,
the logarithmic growth rate of the distance is
\((1-1/k)\log(1+\sqrt2)\).

## Quantitative square-index bound

The [quantitative count](quantitative-square-count.md) applies the
Evertse–Ferretti quantitative Subspace Theorem to a minimal-dimension
six-coordinate embedding with three approximation places. Every
exceptional hyperplane contains at most eleven square indices within each
residue class modulo four. Moreover,
if the normalized coefficients of such a hyperplane have logarithmic
height at most \(B\), every square index it contains satisfies
\(n\le 1150(B+1)+3\).

The [fixed Laurent norm calculation](quantitative-square-count.md#6-norms-of-fixed-laurent-expressions)
gives nonnegative norm growth for every fixed regular expression
on the square cover, over every finite coefficient extension.
The [Galois-symmetric approximation](quantitative-square-count.md#7-the-canonical-exceptional-subspace-in-a-symmetric-approximation)
has zero canonical exceptional subspace in the Evertse–Ferretti
interval theorem. In this seven-coordinate representation, a specified
hyperplane of absolute projective logarithmic height \(B_0\) contains
square indices only for \(n\le200B_0+105\). An integer determinant
limits each interval of ratio \(5/4\) to six indices per anchor, giving
a global count below \(8\times10^{23}\). The interval theorem gives no
effective upper limit on the locations of the intervals.

## Unified algebraic–analytic structure and new exclusions

The [unified structure note](unified-norm-classification.md) classifies
all monomial splitting curves on the odd-index double cover
\(x^2=(u-u^{-1})+\frac{1}{2\sqrt2}(v+v^{-1})\), proving that arbitrary-degree
binomial-factor norm identities occur precisely in the four families
\((0,1)\), \((1,0)\), \((1,\pm1)\), and \((2,\pm1)\). Families \((1,0)\)
and \((1,\pm1)\) yield the dual \(\mathbb Z[\sqrt2]\) identity and two
new mixed-unit norm identities over \(K=\mathbb Q(\sqrt2,\sqrt5)\).

The same note and its certificate
[verify_unified_structure.py](verify_unified_structure.py) establish:
* strengthened §2 exclusions including \(125\nmid n\pm2\),
  \(49,121\nmid n+2\), and \(59,61\nmid(n-2)/3\) on \(r=-1\);
* §3 common-factor bound \(\gcd(Q_n,5F_nL_n)\) and
  unconditional one-step prime forcing \(33\mid n\implies1321\mid n\),
  \(35\mid n\implies7001\mid n\), and \(17\mid n\implies51511\mid n\) on
  \(n\equiv\pm3\pmod{720720}\) for the last implication;
* all-parity Frobenius descent (excluding \(n+2=p^e\) when \((5/p)=-1,\
  (2/p)=+1\) and \(n-2=3p^e\) when \((5/p)=+1,\ (2/p)=-1\) for odd \(e\));
* the Round-1 Wieferich-type double-root geometry at \(p=19,307\), and
  6-round forced-prime closure with the 5-adic split raising the outside
  cutoff of [forced square classes](forced-squareclass.md) to \(9949\)
  (\(\delta=0\)) and \(9967\) (\(\delta=1\)).

Each of two estimates would settle all three odd branches. The first
is the coefficient-height bound \(B\le 8.6\times10^{1196}\) for the
\(K^6\) covering hyperplanes. The second is
\(\|A_r V^m+B_r(U/V)^m\|_{\mathbb Z}\ge 5(U^2/V^3)^m\)
for \(r\in\{1,3\}\) and \(m\ge2.5\times10^{1199}\).

## Coupled norm descent and finite prime support

The [coupled norm-order rule](coupled-norm-descent.md) records the
exact valuation-parity condition for products of unit-power factors,
including cancellations at shared prime ideals. On the three odd
branches, it gives a constraint system on the finitely supported
prime-exponent vector of the index. A directed forcing graph is a
special case: ten [certified implications](verify_norm_order.py)
include \(53\mid n\Rightarrow6679\mid n\Rightarrow66791\mid n\).
The new primes in these implications occur to odd valuation.

The [terminal-vertex certificate](verify_norm_graph_limits.py)
proves that \(17,19,23\) have no outgoing edges in the simple graph
using orders equal to an individual source prime, even with no
restriction on the witness prime. This uses the exact rational norm
\(N_{K/\mathbb Q}(\eta^s-1)=4Q_s^2-5F_{2s}^2\) for odd \(s\).
The [rational norm descent](coupled-norm-descent.md#6-rational-norm-descent-at-primes-congruent-to-7-or-9-modulo-16)
proves that for every divisor \(s\) of an odd square index \(n\), each
prime \(p\equiv7,9\pmod{16}\) in \(5F_{2s}^2-4Q_s^2\) has even valuation
and splits in \(\mathbb Q(\sqrt3,\sqrt5)\). The proof uses the square
condition to show that each such prime has a single active prime ideal,
then descends through rational norm quotients. It excludes
\(29,31,53,61,71,73,97,6679\) as divisors of every square index, and
\(17\) as a divisor on \(n\equiv\pm3\pmod{720720}\).

The [tangent norm](coupled-norm-descent.md#8-a-tangent-norm-at-the-zero-anchor)
gives valuation and divisibility conditions on a factor indexed by
\(k=(n+1)/2\). The [Gaussian tangent norm](coupled-norm-descent.md#10-the-gaussian-tangent-norm-at-the-zero-anchor)
gives the interchanged Pell and Fibonacci phase restrictions and an
exact identity linking the two tangent norms. The
[dual Lucas norm](coupled-norm-descent.md#9-a-dual-norm-of-the-lucas-term)
requires even valuations for every prime \(p\equiv7,9\pmod{16}\)
in \(2L_n^2-1\) at a square index.
The [common valuation formulas](coupled-norm-descent.md#11-common-square-root-valuations-in-the-norm-equations)
couple the Gaussian, dual Lucas, and mixed norms through the
same square root. Their nonsplit prime powers have disjoint
support and their product divides the square term.
The [simultaneous unit norm calculation](coupled-norm-descent.md#16-compatible-units-and-simultaneous-norms)
removes the unit ambiguity from the common principal ideal. Its
generator can be chosen with exact norms
\((-a_0,-b_0,J_n)\). The two signs follow from the real embeddings
and the simultaneous norm map modulo 4.

The [shifted dyadic calculation](shifted-dyadic-descent.md)
studies the exact valuation \(a=v_2(n-r)\ge14\).
At each fixed \(a\), the mixed dyadic layers through \(a\)
and the companion layers below \(a\) can jointly exclude
the stratum by square-residue tests only through
completely split primes with recurrence order of valuation at least
\(a+2\) at 2.
The exact test finds no such prime through \(10^8\).
For the mixed factors, a character-sum estimate also constrains
the odd part of the period at any prime that excludes a fixed
2-primary residue of the multiplier.
Artin reciprocity gives a prime of odd valuation with full
2-primary Lucas order in every mixed factor \(C_j\) for \(j\ge3\).
Replaying [dyadic-witnesses.tsv](dyadic-witnesses.tsv) and the 500-row
certificate [dyadic-even-depths-2000.tsv](dyadic-even-depths-2000.tsv)
via [verify_shifted_dyadic.py](verify_shifted_dyadic.py) and
[verify_zero_even_depths.py](verify_zero_even_depths.py) excludes
every offset valuation through 1000 on \(r=\pm3\) and every even depth
\(14\le v_2(n+1)\le2000\) on \(r=-1\).
Remaining offsets have \(v_2(n-r)\ge1001\) on \(r=\pm3\) and even
\(v_2(n+1)\ge2002\) on \(r=-1\). Combining these restrictions with
the forced odd divisors gives \(n>10^{1200}\) unconditionally and
\(n\ge2^{1{,}440{,}125}-1>10^{433520}\) on \(r=-1\). Three further
[cofactor exclusions](extended-lifting.md#an-odd-cofactor-restriction-at-all-remaining-depths)
apply at every remaining valuation, including the case when the odd
part of the offset equals the forced odd divisor. The
[deeper zero-anchor descent](extended-lifting.md#a-deeper-exclusion-on-the-zero-anchor)
forces 77,371 prime factors counted with multiplicity and
excludes that branch through \(10^{433219}\) prior to depth 2000. The gcd of offsets
that satisfy all local square conditions at primes below \(10^6\)
on this forced progression is exactly its final divisor. The corresponding
unit characters require a prime above \(1{,}050{,}000\) with odd
valuation in every zero-anchor offset. Further structural limits appear in
[shifted dyadic descent](shifted-dyadic-descent.md): a sharp finite-panel
obstruction via Brumer's \(p\)-adic Baker theorem and Dirichlet's
theorem (realizing local squareness and any locally tested norm conditions
on every finite odd prime panel of \(2\)-depth \(\le j+1\)), together
with fixed aggregate Artin obstructions on \(C_i\), \(L_{2^j}\), and \(Q_{2^j}\).

## Singular CM K3 geometry, \(D_4\) norm obstruction, and extended closures

Further structural obstructions and extended finite-divisor closures appear in
[unified-norm-classification.md](unified-norm-classification.md),
[coupled-norm-descent.md](coupled-norm-descent.md), and
[quantitative-square-count.md](quantitative-square-count.md), verified by
[verify_k3_and_norm_closure.py](verify_k3_and_norm_closure.py),
[verify_zero_even_depths.py](verify_zero_even_depths.py), and the PARI/GP scripts
[verify_shared_ideal.gp](verify_shared_ideal.gp) and
[verify_simultaneous_units.gp](verify_simultaneous_units.gp):

* **Singular CM K3 lattices, Kummer map, and all-primes Frobenius proof:** Setting \(v=\beta^n\) turns the odd square cover into the elliptic fibration \(E_v:\,Y^2=X^3+cv(v^2+1)X^2-v^4X\) (\(c=1/(2\sqrt2)\)) of type \(2I_4^*+4I_1\). Over \(\mathbb Q(v)\), \(\widetilde E_v:\,y^2=u^3+Au^2-2u\) has exact Mordell–Weil group \(\mathrm{MW}(\overline S)=\mathbb Z P\oplus\mathbb Z Q\oplus\mathbb Z/2\mathbb Z\cdot T_0\) (height matrix \(2I_2\)), \(\det\mathrm{NS}(\overline S)=-16\) (Smith invariants \(1^{18},4,4\)), \(T(\overline S)\cong 4I_2=[4,0,4]\), \(\operatorname{End}_{\mathrm{Hodge}}=\mathbb Z[i]\), and explicit Kuwata–Shioda Kummer identification \(\overline S_{\mathbb C}\cong\operatorname{Km}(E_0^2)\) (\(W_2^2=a(a^2-1)a_2(a_2^2-1)\)), together with a theoretical all-primes proof of both weighted and unweighted Frobenius trace identities for every prime \(p\ge7\), \(p\equiv\pm1\pmod8\), and effective Kummer twist separation on \((u,v)=(\alpha^n,\beta^n)\) (separating \(n=-3,3\) at \(2081\) and escaping every fixed finite prime set).
* **Non-abelian \(D_4\) norm obstruction and exact active-prime overlap:** Every odd square satisfies \((\beta w_+)^2-\sqrt2(w_-x)^2=-\beta\gamma_n\) in \(\mathbb Z[\sqrt2]\), forcing even valuation at every odd prime ideal \(\mathfrak p\) with \((\sqrt2/\mathfrak p)_2=-1\) and excluding \(p\mid N(\gamma_n)\) at all primes \(p\equiv5\pmod8\) and \(p\equiv1\pmod{16}\) with \((2/p)_4=-1\). Three certified split-prime witnesses \(p=16q+1>10^6\) exclude infinite progressions along \(r\in\{3,-3,-1\}\pmod{720720}\), while active \(D_4\) primes for \(p>5\) coincide precisely with \(\{p\equiv9\pmod{16}:p\mid T_n\}\cup\{p\equiv15\pmod{16}:p\mid\gcd(T_n,a_n)\}\) and active zero-anchor tangents remain disjoint from \(R_{n\pm2}\), \(M_n\), and \(T_n/D_4\).
* **All seven terminal closures, mixed-unit laws, and cyclotomic reciprocity:** At \(\mathfrak p\mid\eta^s-\sigma\) above \(p>5\) with \((5/p)=1\), \((\sigma2\sqrt2/\mathfrak p)_2=-1\) holds precisely when \(p\equiv7,9\pmod{16}\). Together with \(14\) extended \(M_s\) witnesses (adding \(3\cdot67,17^2,23^2,37^2,67^2,79^2\)) and \(6\) rational-norm terminal closures (through \(M_{111}/(124M_{37})\) and \(M_{237}/(124M_{79})\)), \(19\) direct recurrence-period witnesses prove \(\gcd(n,17\cdot19\cdot23\cdot37\cdot67\cdot79)=1\) on \(r\in\{3,-3,-1\}\pmod{720720}\) and \(41\nmid(n-2)/3\) on \(r=-1\), removing all \(25\) primes below \(100\) from \((n-2)/3\) on \(r=-1\). Möbius-inverted Artin totals for \(A_d^*\), Gaussian \((d_\pm/R_d^*)_4\) and \((2/R_s)_4\) (\(5\mapsto-i\)), dual Lucas \((1-\sqrt2 L_n)\), and \((\gamma_n)\), plus the Zsigmondy-style bound \(\log M_d^*>4\varphi(d)\log\alpha-45\) (\(d\ge10^4\) odd), characterize primitive-divisor behavior.
* **Effective Diophantine obstructions (Runge, odd-valuation escape, Bajpai–Bennett, Matveev):** On the odd square surface and every geometrically connected finite étale cover (via Oka's theorem), any smooth projective compactification satisfies \(r\le4m\le m|S|\) for positive-Iitaka-dimension boundary components, ruling out Levin's Theorem 4 inequality \(m|S|<r\); meanwhile \(J_n\) and \(g\) escape every fixed finite prime set to odd valuation beyond a computable Bugeaud–Győry bound, and exact archimedean/moving-height audits cover Bajpai–Bennett and Matveev.
* **Cubic reciprocity and simultaneous units:** PARI/GP `bnfcertify` establishes class number 1 for \(L_A,L_B,F,E\), excluding \(n\equiv9,15,21\pmod{36}\) and certifying compatible unit triples modulo simultaneous norms as \(C_2\times C_2\).

## Theorem 1 (finiteness for every fixed exponent)

For each fixed integer \(d\ge2\), only finitely many nonnegative indices
satisfy \(a_n=x^d\) for an integer \(x\).

**Proof.** Put \(\alpha=(1+\sqrt5)/2,\ \beta=1+\sqrt2\).
The Binet expressions give
\[
 a_n=\alpha^n+(-\alpha^{-1})^n
       +\frac{\beta^n-(-\beta^{-1})^n}{2\sqrt2}.
\]
The four distinct roots have a unique dominant root \(\beta>1\)
at the real place. Apply Theorem 2 of Corvaja and Zannier [1] to
\(g(Z,X)=X^d-Z\) over \(\mathbb Q(\sqrt2,\sqrt5)\).
If infinitely many integral powers occur, there is an arithmetic
progression \(n=r+ht\), \(h>0\), on which
\[
 a_{r+ht}=\left(\sum_{j=1}^s c_j\gamma_j^t\right)^d,
 \qquad t\ge0,
\]
with nonzero algebraic roots. Restrict further to a progression with
even step, and then to a further subprogression annihilating the
torsion of the finitely generated multiplicative group of all roots
on the two sides. Relabel its step as \(h\). The resulting group
generated by those roots is free abelian: taking a common multiple
of torsion orders as a new exponent gives a torsion-free subgroup.

The roots \(u=\alpha^h\) and \(v=\beta^h\) are multiplicatively
independent. Indeed, if \(u^p v^q=1\), the automorphism changing
\(\sqrt5\) to \(-\sqrt5\) and fixing \(\sqrt2\) sends \(u\) to \(u^{-1}\)
and fixes \(v\); division gives \(u^{2p}=1\), hence \(p=q=0\).

In the Laurent group algebra of the resulting free abelian group over
\(\overline{\mathbb Q}\), the left hand side corresponds to
\[
 F=A[u]+B[u^{-1}]+C[v]+D[v^{-1}],
\]
where all four coefficients are nonzero. Distinct group elements
give linearly independent exponential sequences on \(t\ge0\) by
the Vandermonde determinant. The hypothesized identity of sequences
therefore implies \(F=H^d\) in this Laurent polynomial ring.

Choose a real linear functional on the exponent lattice that gives
both \(u\) and \(v\) weight 1; their independence permits such a
functional. The highest-weight part of \(F\) is \(A[u]+C[v]\).
The highest-weight part of a product is the product of the
highest-weight parts, since the Laurent ring is a domain.
Consequently this binomial would be a \(d\)-th power.
But it is a unit times \(A+C[w]^k\), where \(w\) is a primitive
lattice direction and \(k\ge1\). Extend \(w\) to a lattice basis.
Over \(\overline{\mathbb Q}\), the polynomial \(A+Cz^k\) has
\(k\) distinct nonzero roots, so each corresponding irreducible
Laurent factor occurs to multiplicity 1. This contradicts
\(d\ge2\). Thus only finitely many indices can occur. QED.

This establishes finiteness for every fixed exponent, while leaving the
effective upper bound for the last square index as an open global target.

## Theorem 2 (global congruence restriction)

If \(a_n\) is a square, then
\[
 n\equiv 3,\ 360357,\ 360363,\ 720717,\ 720718,\ 720719
 \pmod {720720}.
\]
Equivalently, writing \(M=720720\), the allowed residues are
\(3,M/2-3,M/2+3,-3,-2,-1\) modulo \(M\).

**Proof.** For each modulus \(q\), iterate the state
\((L_n,L_{n+1},P_n,P_{n+1})\) modulo \(q\) from \((2,1,0,1)\).
The update is invertible (both component matrices have determinant
\(-1\)), and the first return to the initial state certifies a full
period. Retain exactly those residues whose sum is a square modulo
\(q\), including zero.

The attached [certificate](verify_sieve.py) uses the moduli
\(3,5,7,11,13,17,19,23,29,31,41,43,71,79,83,89,131,181,
197,199,281,307,467,521,631,881,911,991,1249,1321,16\).
Each certified period divides \(M\). Their simultaneous square-residue
conditions leave exactly the six residues above out of \(M\).
All operations are exact finite integer calculations. QED.

In particular \(a_3=9\) is the only square for \(0\le n<360357\).

## A limitation of finite congruence sieves

Extend the two recurrences backwards. The sums at indices
\(-3,-2,-1,3\) are \(1,1,0,9\), respectively.
For any finite collection of moduli, the combined state has a common
positive period \(T\). Every nonnegative index congruent to one
of those four indices modulo \(T\) passes all square-residue tests.
Therefore a finite periodic congruence sieve leaves open the complete
nonnegative square classification over arbitrarily large periods. The
remaining global target is to turn Theorem 1 into an effective exclusion
or supply an unbounded arithmetic obstruction excluding every remaining index.

## Reproduction

Run from this directory (`papers/A060405/`):

    python3 verify_sieve.py
    python3 verify_anchor_forcing.py
    python3 verify_composite_lifting.py
    python3 verify_extension.py
    python3 verify_extended_lifting.py --zero-branch
    python3 verify_local_geometry.py
    python3 verify_quadratic_geometry.py
    python3 verify_variable_primes.py
    python3 verify_smooth_support.py
    python3 verify_forced_signatures.py
    python3 verify_zero_branch_descent.py
    python3 verify_norm_order.py
    python3 verify_norm_graph_limits.py
    python3 verify_shifted_dyadic.py
    python3 verify_zero_even_depths.py
    python3 verify_unified_structure.py
    python3 verify_k3_and_norm_closure.py
    gp -q -f -s 128M verify_shared_ideal.gp
    gp -q -f -s 256M verify_simultaneous_units.gp

All Python verifiers use the Python standard library and exact modular
arithmetic, and the PARI/GP certificates check class numbers and
simultaneous unit signatures across \(L_A,L_B,F,E\).

## Reference

[1] P. Corvaja and U. Zannier, *Some New Applications of the Subspace
Theorem*, Compositio Mathematica 131 (2002), 319–340, Theorem 2,
p. 322. https://doi.org/10.1023/A:1015594913393
