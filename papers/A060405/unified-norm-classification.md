# Unified algebraic–analytic structure and new exclusions for A060405

Write \(a_n=L_n+P_n\), extended to integer indices. For odd \(n\), set
\(u=\alpha^n\) and \(v=\beta^n\), where \(\alpha=(1+\sqrt5)/2\) and
\(\beta=1+\sqrt2\), and define the double cover
\[
 S:\quad x^2 = f(u,v) := (u-u^{-1})+\frac{1}{2\sqrt2}(v+v^{-1})
\]
over \(K=\mathbb Q(\sqrt2,\sqrt5)\). This note classifies all monomial
splitting curves on \(S\), derives strengthened Gaussian and mixed-unit
divisor exclusions (including unconditional one-step prime forcing on
the odd branches \(r=\pm3\)), records the odd-offset Frobenius
corollaries, and describes the \(p=19,307\) double-root geometry and
5-adic splitting on the zero-anchor branch.

## 1. Complete classification of monomial splitting curves

A binomial-factor norm identity
\(U(u,v)^2 - D f(u,v) W(u,v)^2 \equiv 0 \pmod{c u^p v^q - 1}\)
of arbitrary degree requires \(f(u,v)\) restricted to the monomial curve
\(u^p v^q = c^{-1}\) (\(\gcd(p,q)=1\), \(c\in\mathbb C^\times\)) to
take the form \(C t^e g(t)^2\) in \(\mathbb C[t^{\pm1}]\).

**Theorem 1 (Splitting-curve completeness).** Over \(\mathbb C\), a
monomial curve \(u^p v^q = c^{-1}\) (\(\gcd(p,q)=1\)) gives
\(f|_{u^p v^q = c^{-1}} = C t^e g(t)^2\) precisely in four families:
1. \((p,q)=(0,1)\), where \(P_n=\pm 2i\), recovering the Gaussian
   factorization of [norm descent](norm-descent.md) §2;
2. \((p,q)=(1,0)\), where \(\sqrt2\,L_n=\pm 1\), giving the dual
   \(\mathbb Z[\sqrt2]\) norm identity below;
3. \((p,q)=(1,\pm 1)\), giving the two mixed-unit norm identities below;
4. \((p,q)=(2,\pm 1)\), where \(v=\pm u^{\pm 2}\), recovering
   [norm descent](norm-descent.md) §3.

**Proof.** Parameterize \(u^p v^q=c^{-1}\) by \((u,v)=(a_0 t^q, b_0 t^{-p})\).
The four monomial exponents of \(f\) are \(\pm q,\pm p\).
When \(pq\ne 0\) and \(|p|\ne |q|\), these four exponents are distinct.
By the symmetries \(t\mapsto t^{-1}\) and \(u\leftrightarrow v\), write
\(M=\max(|p|,|q|)\), \(m=\min(|p|,|q|)\), \(k=M-m>0\), and
\(P(t)=t^M f(t)=u_0 t^{2M}+u_1 t^{M+m}+u_2 t^{M-m}+u_3\) with
\(u_0 u_1 u_2 u_3\ne 0\). Since \(P(0)\ne 0\), \(f=C t^e g(t)^2\) holds
precisely when \(P(t)\) is a polynomial square \(h(t)^2\) of degree \(M\).
Rescaling \(t\) and \(P\) gives \(P(t)=t^{2M}+2\lambda t^{M+m}+u_2' t^{M-m}+u_3'\)
with \(\lambda\ne 0\). Matching coefficients from \(t^{2M}\) down to
\(t^M\) uniquely forces \(h(t)=t^M\sum_{j=0}^{\lfloor M/k\rfloor}\binom{1/2}{j}(2\lambda)^j t^{-jk}\).
Because \(u_3'=h(0)^2\ne 0\), the constant term is nonzero, forcing
\(k\mid M\). Since \(\gcd(M,k)=\gcd(M,m)=1\), we obtain \(k=1\) and
\(m=M-1\). The leading remainder term of \(h(t)^2\) below \(t^M\) lies at
\(t^{M-1}\) with nonzero coefficient \(-2\binom{1/2}{M+1}(2\lambda)^{M+1}\).
For this remainder to match \(u_2' t^{M-m}=u_2' t\), we need \(M-1=1\),
so \((m,M)=(1,2)\). Checking \((1,2)\) in both orientations:
\((p,q)=(2,\pm 1)\) realizes the square with \(v=\pm u^{\pm 2}\),
whereas \((p,q)=(1,\pm 2)\) fails the coefficient ratio \(u_0 u_3 / (u_1 u_2)\)
by a factor of 64. The remaining boundary cases are \(pq=0\) and
\(|p|=|q|\), giving Families (1), (2), and (3). \(\square\)

In the even-index regime, Family (1) shifts from \(P_n=\pm 2i\) to
\(P_{2m}-2=2Q_{m+1}P_{m-1}\), whose factor index \(n+2\) matches the
even-anchor offset \(n-r\) at \(r=-2\). For the odd anchors
\(r\in\{3,-3,-1\}\), the offsets \(n-r\in\{n-3,n+3,n+1\}\) lie outside
the indices produced by all four splitting-curve families.

**Dual \(\mathbb Z[\sqrt2]\) identity (Family 2).** For odd \(n=2m+1\),
put \(w_+=P_m+(-1)^m P_{m+1}+\frac12(Q_m-(-1)^m Q_{m+1})\sqrt2\in\mathbb Z[\sqrt2]\)
and let \(w_-\) be its \(\mathbb Q(\sqrt2)\)-conjugate. Direct
expansion from Binet's formulas gives \(\beta w_+^2=\sqrt2 P_n+1\),
\(\beta^{-1}w_-^2=\sqrt2 P_n-1\), and \(w_+ w_-=(-1)^m Q_n\).
Substituting \(P_n=x^2-L_n\) yields
\[
 (\beta w_+)^2-(\sqrt2\beta)\,x^2=-\beta(\sqrt2 L_n-1).
\]
At any odd prime ideal \(\mathfrak p\mid(\sqrt2 L_n-1)\), one has
\(\sqrt2\beta\equiv(2L_n+1)/L_n\pmod{\mathfrak p}\).
For positive odd \(n\), put \(N=2L_n^2-1\). Then
\[
 \left(\frac{(2L_n+1)L_n}{N}\right)
 =\left(\frac{L_n+1}{N}\right)=+1.
\]
The first equality uses \(2L_n^2\equiv1\pmod N\). Write
\(L_n+1=2^e d\) with \(d\) odd. If \(L_n\) is odd, then
\(N\equiv1\pmod8\). If \(L_n\) is even, the Lucas recurrence
modulo four has period six and gives \(4\mid L_n\) at every odd index
with even \(L_n\), so \(e=0\) and \(d\equiv1\pmod4\).
In both cases reciprocity yields \((d/N)=(N/d)=1\), since
\(L_n\equiv-1\pmod d\).

**Mixed-unit identities (Family 3).** For odd \(n=2m+1\), expanding in
\(K\) gives
\[
 (4x)^2-(2\alpha)(3\alpha^m)^2
 =2\alpha^{-n}N_{K/\mathbb Q(\sqrt5)}\!\left((\alpha\beta)^n-2\sqrt2\right)
 =(7L_n+16P_n)-9F_n\sqrt5,
\]
\[
 2\sqrt2\,x^2-9\beta(\beta^m)^2
 =8\beta^{-n}N_{K/\mathbb Q(\sqrt2)}\!\left((\alpha\beta)^n+\frac{1}{2\sqrt2}\right)
 =-9Q_n+(2L_n-7P_n)\sqrt2.
\]
With \(c=1/(2\sqrt2)\), the norms on the right expand to
\(-u^2+c^{-1}u(v+v^{-1})-c^{-2}\) and
\(-v^2+cv(u-u^{-1})+c^2\), respectively.

## 2. Strengthened Gaussian and mixed-unit divisor constraints

The certificates [verify_unified_structure.py](verify_unified_structure.py)
and [verify_k3_and_norm_closure.py](verify_k3_and_norm_closure.py)
supply explicit odd-valuation Gaussian prime witnesses with
\(\chi_\pm=-1\) in \(R_s\) ([norm descent](norm-descent.md) §2),
yielding the following unconditional exclusions for every odd square
index \(n\ge3\):
* \(p\nmid n-2\) for \(p\in\{17,31,37,43,47,61,71,73,79,83\}\)
  (new witnesses \(7741\mid R_{79}\) and \(1993\mid R_{83}\));
* \(p\nmid n+2\) for \(p\in\{19,31,37,47,71,79\}\)
  (new witness \(157\mid R_{79}\));
* \(49,121\nmid n+2\), \(55,65,77\nmid n\pm2\), \(91\nmid n-2\), and
  \(125\nmid n\pm2\) (bounding \(v_5(n+2)\le2\) on \(r=3\) and
  \(v_5(n-2)\le2\) on \(r=-3\));
* on \(r\equiv-1\pmod{720720}\), \(p\nmid (n-2)/3\) for
  \(p\in\{19,23,29,31,53,59,61,67,71,89,97\}\)
  (new witnesses \(81042255829535617\mid R_{69}\), \(317\mid R_{159}\),
  \(140764321\mid R_{201}\), \(9105749\mid R_{213}\),
  \(6858697\mid R_{267}\), and \(16047642557\mid R_{291}\)). Since
  \(n\equiv-1\pmod{720720}\) forces \(\gcd((n-2)/3,2\cdot3\cdot5\cdot7\cdot11\cdot13)=1\)
  and combines with the unconditional \(n-2\) exclusions above, \(q=41\)
  is the unique candidate below \(100\) permitted by Gaussian norm descent on
  \(r=-1\) (with \(R_{41}\) and \(R_{123}/R_{41}\) factoring into \(5\)
  and primes with \(\chi_+=\chi_-=+1\)). The direct recurrence-period
  certificate at \(p=8117\) (\(h=16236\), \(a_{12671}\equiv7062\pmod{8117}\),
  nonresidue) in [coupled norm descent](coupled-norm-descent.md#17-direct-anchor-class-closure-of-terminal-cases-reciprocity-and-odd-valuation-escape)
  excludes \(41\mid(n-2)/3\) on \(r=-1\) as well, leaving all \(25\)
  primes below \(100\) excluded from \((n-2)/3\) on the zero-anchor branch,
  alongside \(\gcd(n,17\cdot19\cdot23\cdot37\cdot67\cdot79)=1\) across
  all three odd anchor classes.

For [norm descent](norm-descent.md) §3, any odd prime ideal
\(\mathfrak p\) of \(K\) dividing both \(\eta^n-1\) and \(\xi^n-1\)
satisfies \(\eta^n\equiv\xi^n\equiv1\pmod{\mathfrak p}\), whence
\(\beta^{2n}\equiv 1\) and \(\alpha^{4n}\equiv 1\pmod{\mathfrak p}\).
Since \(n\) is odd, \(\beta^n\equiv\pm1\) implies \(p\mid Q_n\), and
\(\alpha^{2n}\equiv\pm1\) implies \(p\mid 5F_n L_n\). Thus common odd
primes divide \(\gcd(Q_n,5F_n L_n)\). Moreover, \(\xi=\eta u^2\) is a
square modulo any \(\mathfrak p\mid(\eta^s-1)\) for odd \(s\).

**Proposition 2 (One-step prime forcing from §3).** Whenever an odd
divisor \(s\mid n\) has a prime ideal \(\mathfrak p\mid(\eta^s-1)\) of
odd valuation with \((2\sqrt2/\mathfrak p)_2=-1\) and
\(\operatorname{ord}_{\mathfrak p}(\xi)\nmid n\), the rational prime
\(p\) below \(\mathfrak p\) divides \(n\). Indeed, if \(p\nmid n\),
the quotient \((\eta^n-1)/(\eta^s-1)\) reduces to the unit \(n/s\)
modulo \(\mathfrak p\). The product \((\eta^n-1)(\xi^n-1)\) then has
odd valuation, contradicting the norm condition in [norm descent](norm-descent.md) §3.
In particular:
* for every odd square index \(n\ge3\), \(33\mid n\implies 1321\mid n\)
  (\(\operatorname{ord}_{\mathfrak p}(\xi)=110\)) and
  \(35\mid n\implies 7001\mid n\) (\(\operatorname{ord}_{\mathfrak p}(\xi)=250\));
* on the two branches \(n\equiv\pm3\pmod{720720}\), the condition
  \(17\mid n\) implies \(s=51\mid n\). The witness above \(51511\) has
  \(\operatorname{ord}_{\mathfrak p}(\xi)=8585=5\cdot17\cdot101\);
  since \(5\nmid n\), it forces \(51511\mid n\).

## 3. All-parity Frobenius descent and zero-anchor double-root geometry

For arbitrary integers \(r_0,k\in\mathbb Z\), prime \(p>5\), and
\(e\ge1\), writing \(\varepsilon_5=(5/p)^e\) and \(\varepsilon_2=(2/p)^e\),
the Frobenius identity extends uniformly across all parities:
\[
 a_{r_0+kp^e}\equiv \varepsilon_5^{k}\,L_{r_0+\varepsilon_5 k}
                   +\varepsilon_2^{k}\,P_{r_0+\varepsilon_2 k}\pmod p.
\]
Setting \(r_0=0\) gives \(a_{mp^e}\equiv L_m+(2/p)^e P_m\pmod p\) for
odd \(m\). Setting \((r_0,k)=(-2,1)\) excludes \(n+2=p^e\) for odd
\(e\) whenever \((5/p)=-1\) and \((2/p)=+1\) (since \(a_n\equiv 5\pmod p\)),
and \((r_0,k)=(2,3)\) excludes \(n-2=3p^e\) for odd \(e\) whenever
\((5/p)=+1\) and \((2/p)=-1\) (since \(a_n\equiv 10\pmod p\)).

On the zero-anchor branch \(n=k-1\equiv-1\pmod{720720}\), extending the
forced-prime closure of [extension](extension.md) §3 to \(p<250{,}000\)
yields 3,908 forced primes (over 19,000 digits) across 8 rounds, while
the proportion of forced primes decays from \(25.8\%\) at \(X=30{,}000\)
to \(17.7\%\) at \(X=250{,}000\). Combining the 6-round closure below
\(30{,}000\) (837 forced primes) with the exact 5-adic split of
[local geometry](local-geometry.md) Theorem 2 adds the row \(p=5\) to the
\(\mathbb F_2\) linear system of
[forced square classes](forced-squareclass.md), raising the first
consistent outside-prime bound from \(9857\) to \(9949\) (\(\delta=0\),
rank \(842/844\)) and \(9967\) (\(\delta=1\), rank \(843/844\)).

In Round 1 of the closure below \(250{,}000\), exactly two primes
\(p\in\{19,307\}\) satisfy \(T^{h_p}\equiv I\pmod p\) with
\(v_p(a_{h_p-1})=2\) (`h_19=360`, `h_307=5544`). Because
\(v_p(\ell C^3 s)\ge 3\) and \(j-v_p(j!)\ge 3\) for all \(j\ge3\) at
\(p>5\), the restricted power series \(F_p(t)=a_{h_p t-1}/p^2\) lies
in \(\mathbb Z_p\langle t\rangle\) and reduces modulo \(p\) to
\[
 F_{19}(t)\equiv 15\,t(t-4)\pmod{19},\qquad
 F_{307}(t)\equiv 81\,t(t-33)\pmod{307}.
\]
Hensel's lemma gives two simple roots \(0\) and \(\tau_p\in r_0+p\mathbb Z_p\),
with \(\tau_{19}\equiv 1350020572964207\pmod{19^{12}}\) and
\(\tau_{307}\equiv 69800898470995632160\pmod{307^8}\). Since
\(p\equiv3\pmod4\), the divided-difference leading unit is a quadratic
residue near \(t=0\) (`16 mod 19`, `90 mod 307`) and a quadratic
nonresidue near \(t=\tau_p\) (`3 mod 19`, `217 mod 307`).

## 4. Minimal open targets

The infinite classification reduces to either:
1. the global analytic closing bound in
   [quantitative square count](quantitative-square-count.md) §5
   (\(B\le 8.6\times 10^{1196}\) for the \(K^6\) covering hyperplanes,
   or the separation estimate \(\|A_r V^m+B_r(U/V)^m\|_{\mathbb Z}\ge 5(U^2/V^3)^m\)
   for \(r\in\{1,3\}\) and \(m\ge2.5\times 10^{1199}\)), covering all
   three odd branches simultaneously; or
2. for the zero-anchor branch \(r=-1\) independently, non-termination
   of the forced-prime closure (for every finite divisor \(D\) in the
   closure, existence of \(p\nmid D\) with \(h_p\mid D\) and
   \(v_p(a_{h_p-1})=1\)).

## 5. Finite étale covers of the odd square surface

Let \(T=(\mathbb G_m)^2\) over the coefficient field \(K\).
The affine square surface \(S\) over \(T\) has equation
\[
 x^2=f(u,v),\qquad f(u,v)=u-u^{-1}+c(v+v^{-1}),\qquad
 c=1/(2\sqrt2).
\]
Every finite étale cover of \(S\) is the pullback of a unique
finite étale cover of \(T\), up to isomorphism. The same holds
for each square surface obtained by a monomial isogeny of
the two torus coordinates, including the fourth-power model
of the [quantitative analysis](quantitative-square-count.md#6-norms-of-fixed-laurent-expressions).

Over \(\mathbb C\), the Newton polytope of \(x^2-f\) is the
three-dimensional pyramid with a diamond base in the plane
of \(u,v\) and the apex at the exponent of \(x^2\). A face
containing the apex has nonzero logarithmic \(x\)-derivative
on the torus. Each edge of the base is a binomial with two
distinct exponents, hence has a smooth zero set on the torus.
At a critical point of \(f\) on the torus, \(u^2=-1\) and
\(v^2=1\), so \(f=\pm2i\pm2c\ne0\). These checks give
Newton nondegeneracy, both for \(x^2-f\) in three variables
and for its restriction \(-f\) at \(x=0\) in two. A monomial
isogeny or a nonzero rescaling of the torus coordinates
preserves the checks by étale pullback and invertible real
transformation of the exponent planes.

These are the hypotheses of Oka's full nondegenerate
complete-intersection theorem with the single polynomial
coordinate \(x\). For dimension three and one equation it
gives an isomorphism on topological fundamental groups for
the inclusion \(S(\mathbb C)\hookrightarrow (\mathbb C^*)^2\times
\mathbb C\). Composing with the projection to \(T(\mathbb C)\)
thus gives \(\pi_1^{\mathrm{top}}(S(\mathbb C))\cong\mathbb Z^2\)
and identifies the projection with that isomorphism.
[Oka, Nagoya Mathematical Journal 121 (1991), Theorem (1.1)](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/S0027763000003421)

The comparison of finite étale and topological coverings and
invariance under algebraically closed field extension give
the isomorphism of geometric étale fundamental groups. Over
\(K\), the morphism of étale fundamental-group exact sequences
induces that isomorphism on the geometric kernels and the
identity on \(\operatorname{Gal}(\overline K/K)\). It is therefore
also an isomorphism in the middle, proving the cover statement.
In particular a lifting condition through such a cover at a
square index depends only on \((u,v)=(\alpha^n,\beta^n)\).

The geometric Picard group of \(S\) has no torsion. For every
positive integer \(m\), the Kummer sequence puts its
\(m\)-torsion in the quotient of
\(H^1_{\mathrm{\acute et}}(S_{\overline K},\mu_m)\) by the classes
of units. The two torus units already generate this cohomology by the isomorphism
above. Thus every Kummer cover produced by a torsion divisor is already
realized by these torus-unit covers.

The same calculation gives zero irregularity for a smooth
projective compactification of any of these surfaces.
Choose one dominating the normalization over the product of
the two projective coordinate lines. A meridian around a
component above \(u=0\), with \(v\) finite and nonzero,
represents a nonzero multiple of the first generator of
\(\pi_1^{\mathrm{top}}(S)\). A meridian above \(v=0\)
represents a nonzero multiple of the second. Both contract
in the compactification. The inclusion of the affine open
surjects onto the compactification's fundamental group,
since loops can be moved off the boundary. It follows that
the compactification has zero first rational cohomology,
and Hodge decomposition gives zero irregularity and trivial
Albanese. On the open surface, the first rational cohomology
is generated by the torus classes and the deck involution
acts trivially on it.

**Norm factors at the anchors.** If rational functions on a
smooth square surface satisfy \(A^2-D B^2=gh\) for a nonzero
constant \(D\), a quaternion symbol \((D,g)\) can ramify
only on a divisor where both \(g\) and \(h\) have odd order.
In fact at a divisor with nonsquare residue of \(D\) the
order of the norm on the left is even, by comparing the
valuations of \(A\) and \(B\) after removing their common
uniformizer power. The tame residue of \((D,g)\) is nontrivial
exactly if \(D\) has nonsquare residue and the order of \(g\)
is odd. In particular when \(g,h\) are regular and have no
common divisor the symbol extends across every point by purity,
including an anchor where \(g\) vanishes, leaving the quaternion
algebra unramified across the surface for such coprime factors.

There is a further restriction if the common divisor is
sought with \(A=x-x_0\) and \(B\) a Laurent polynomial in
the two torus coordinates. For real \(x_0\), the level
\(f=x_0^2\) is Newton nondegenerate: the only critical
values of \(f\) are \(\pm2i\pm2c\), and its boundary
edges remain binomials after subtracting \(x_0^2\).
These checks persist after any monomial isogeny. Oka's theorem
in two variables gives connectedness of the level curve in
the torus. Since the curve is smooth, it is irreducible.
Thus \(x-x_0\) defines a prime divisor on the square
surface. If it divides \(B\), then \(B\) is divisible in
the torus Laurent ring by \(f-x_0^2\). This makes it possible
to cancel \((x-x_0)^2\) from the norm identity. Otherwise the
two norm components share no divisor.

On the half-index and triple-index models this conclusion
also holds for \(A=x-x_r U^iV^j\), for any integers \(i,j\)
and either nonzero anchor \(r=\pm3\) with \(x_r^2=a_r\).
Set \(u=\alpha^r U^M\), \(v=\beta^r V^M\) where \(M=2\)
or \(3\). The curve of interest is
\[
 f(u,v)-a_r U^{2i}V^{2j}=0.
 \tag{9}
\]
We prove it is Newton nondegenerate, hence smooth and
irreducible by Oka's theorem as above.

The additional monomial cannot cancel a vertex coefficient,
since those coefficients are nonrational. For \(M=3\) it
cannot be collinear with an edge of the original diamond,
whose line has equation \(\pm e_1\pm e_2=3\) in the two
exponent coordinates. For \(M=2\) a three-term face can be
written, up to a monomial factor, as \(A_0+B_0 t-a_r t^q\),
where \(q\ne0,1\). Here \(A_0\) is one of the two Lucas
coefficients and \(B_0\) is one of the two Pell coefficients.
A multiple nonzero root would give
\(t=-q A_0/((q-1)B_0)\) by the derivative equation. Substitution
then expresses rational \(a_r\) as a nonzero rational multiple
of \(A_0^{1-q}B_0^q\). Flipping \(\sqrt5\) preserves \(B_0\)
and changes the absolute value of \(A_0^{1-q}\), a
contradiction. All other proper faces are binomials or monomials.

For the full face, if \(i=j=0\) use the critical values of
\(f\) above. Otherwise suppose there is a critical zero and put
\(w=a_r U^{2i}V^{2j}\ne0\), \(I=2i/M\), \(J=2j/M\).
The logarithmic derivative equations for (9) give
\(u+u^{-1}=Iw\) and \(c(v-v^{-1})=Jw\).
Consequently, for \(X=u-u^{-1}\) and \(Y=c(v+v^{-1})\),
\[
 X^2+4=I^2w^2,\qquad Y^2-1/2=J^2w^2,\qquad X+Y=w.
\]
Writing \(d=1+I^2-J^2\), one obtains
\(X=(2dw^2-9)/(4w)\). Substitution into the first equation
gives the even polynomial equation
\[
 4(d^2-4I^2)w^4+(64-36d)w^2+81=0.
\]
Under \(w\mapsto-w\), the rational expressions for
\(X,Y,u=(X+Iw)/2\), and \(v/s=(Y+Jw)\) all change sign,
where \(s=\sqrt2\). In particular the even powers of \(u\)
and \(v\) lie in \(\mathbb Q(w^2)\). Raising the definition
of \(w\) to the \(M\)-th power yields
\[
 \alpha^{2ir}\beta^{2jr}=a_r^M u^{2i}v^{2j}/w^M.
\]
The left side is totally positive and generates \(K\) when
\(ij\ne0\), which follows by independently inverting the two
even powers under Galois conjugation and using multiplicative
independence. If just one exponent is nonzero it generates
the corresponding quadratic field.

For \(M=3\), the equation already puts the left side in
\(\mathbb Q(w)\). This field has degree four when \(ij\ne0\).
If \(i=0\), then \(u=\pm\sqrt{-1}\), which
also lies in \(\mathbb Q(w)\) together with \(\sqrt2\),
again giving degree four. If \(j=0\), then \(v=\pm1\),
so \(Y=\pm1/s\) gives \(\sqrt2\) in \(\mathbb Q(w)\)
along with \(\sqrt5\). In each case the degree-four
minimal polynomial of \(w\) is even. The embedding sending
\(w\) to \(-w\) negates the right side of the last display,
contradicting total positivity of the left side.

For \(M=2\), that display puts the left side in
\(\mathbb Q(w^2)\), which has degree at most two. This is
impossible for \(ij\ne0\). If \(i=0\) and \(j\ne0\),
then \(\mathbb Q(w^2)=\mathbb Q(\sqrt2)\). The discriminant
of the displayed polynomial in \(w^2\) is
\(64(9I^2+72J^2-8)\). Since \(I=0\), this would require
\(9j^2-1\) to be a rational square, impossible between
\((3|j|-1)^2\) and \((3|j|)^2\). If \(j=0\) and
\(i\ne0\), then \(\mathbb Q(w^2)=\mathbb Q(\sqrt5)\),
so \(9i^2-8\) would be five times a rational square.
The latter number is a unit at 3 and reduces to 1 there,
whereas five times the square of a 3-adic unit reduces to 2.
This proves nondegeneracy for \(M=2\) as well.

Thus \(x-x_rU^iV^j\) defines a prime divisor in these
models. A Laurent polynomial in \(U,V\) vanishing along
it is divisible by (9), allowing the common square factor
to be canceled from the norm identity. The coprime case
again yields an unramified symbol.

**Local values of unramified classes.** On the original
odd square surface, each real component with specified signs
of \(u,v\) is parametrized by \((v,x)\): the function
\(u-u^{-1}\) bijects either half-line onto \(\mathbb R\).
This gives a connected component at each real embedding,
with the same signs for every odd index, including the
three signed anchors. A Brauer class of this surface has
locally constant evaluation. It extends over the integral
model away from finitely many primes, where its values at
integral local points vanish. For any fixed finite list of
classes, the [local proximity argument](local-geometry.md#4-finite-prime-limitation-theorem)
therefore gives arbitrarily large indices on each branch
whose local evaluations at the finitely many remaining primes
equal those at the corresponding anchor. Indeed one can
choose the initial period to approximate both torus units
to any prescribed precision and choose the local square
roots close to the anchor root. At the real primes the
values agree by connectedness. Thus arbitrarily large indices
pass the local evaluations of every class in the fixed list.
On the half-index and triple-index models, a specified sign
of each new torus coordinate again selects a sign of \(u,v\).
The same parametrization applies there. The high dyadic
divisibility of \(n-r\) makes the shifted exponent even on
both models, so the real components again match the anchor.
At finite places one chooses the initial period so that the
new torus coordinates are close to 1. The same conclusion
therefore holds on both pullbacks.

## 6. Elliptic division and varying ramification

Put \(C=c(v+v^{-1})\) and set \(Y=ux\) on the surface.
The fibration in \(v\) has elliptic equation
\(Y^2=u^3+Cu^2-u\), with the rational point \((0,0)\) of
order two. The isogeny with this kernel maps to
\[
 E'_v: Y'^2=X((X-C)^2+4),\qquad
 X=x^2,\quad Y'=x(u+u^{-1}).
 \tag{10}
\]
In particular these formulas satisfy the target equation,
since \(X-C=u-u^{-1}\). The target has full two-torsion over
\(K(i)\), at \(X=0,C-2i,C+2i\).

Let \(n\ge1\) be an odd square index and specialize
\(u=\alpha^n,v=\beta^n\), so \(C=P_n\). Write \(M=K(i,\sqrt\alpha)\)
and \(\vartheta=\alpha^{n/2}\in M\). The three
differences of \(X\) from the roots of the target cubic
are squares in \(M\), with respective square roots up to sign
\[
 x,\qquad A_+=\vartheta+i\vartheta^{-1},\qquad
 A_-=\vartheta-i\vartheta^{-1}.
\]
Their squares are \(a_n,L_n+2i,L_n-2i\), respectively.
Consequently the point in (10) can be halved over \(M\).
For any half point with first coordinate \(X_1\), choose the
signs of the three roots \(r_1,r_2,r_3\) so that
\(r_1r_2r_3=-Y'\). The explicit halving formula gives
\[
 X_1-(C-2i)=(r_1+r_2)(r_2+r_3),\qquad
 r_2+r_3\in\{\pm2\vartheta,\ \pm2i\vartheta^{-1}\}.
 \tag{11}
\]
The formula follows by adding \(r_2^2=X-(C-2i)\) to the
correction \(r_1r_2+r_1r_3+r_2r_3\) in the half point's first
coordinate. [Bekker and Zarhin, *Division by 2 of rational points on elliptic curves*](https://doi.org/10.1090/spmj/1512)

For every finite set of rational primes \(S_0\) containing
2 and 5, there is an effective bound \(N(S_0)\) such that
for every odd square index \(n>N(S_0)\), no half point
in (11) can be halved in an extension of \(M\) unramified
outside \(S_0\).

To prove it, first consider an arbitrary positive odd index.
If \(P_n^2+4\) has even valuation outside \(S_0\), write
\(P_n^2+4=d z^2\) with \(d>0\) squarefree and supported on
\(S_0\). The Pell identity gives \(Q_n^2=2P_n^2-1\), so
\((P_n,dzQ_n)\) is an integral point on
\[
 W^2=d(T^2+4)(2T^2-1).
\]
The quartic has four distinct roots for every such \(d\),
and there are finitely many \(d\). The effective bound for
integral solutions of hyperelliptic equations therefore bounds
\(P_n\), hence \(n\), in terms of \(S_0\).
[Bérczes, Evertse and Győry, *Effective results for hyper- and superelliptic equations over number fields*, Theorem 2.2](https://arxiv.org/abs/1301.7168)

For odd \(n\), \(P_n\) is odd, and the Gaussian factors
\(P_n\pm2i\) are coprime. At a rational prime outside \(S_0\)
of odd valuation in \(P_n^2+4\), the unique Gaussian prime
\(\pi\) dividing \(P_n-2i\) has that same odd valuation.
By the [Gaussian square identity](norm-descent.md#2-a-gaussian-factorization-for-the-odd-indices),
\(A_+\) lies in \(J=\mathbb Q(i,\sqrt{1+2(-1)^{(n-1)/2}i})\)
and the norm of either \(x+A_+\) or \(x-A_+\) from \(J\)
to \(\mathbb Q(i)\) is \(P_n-2i\).
The extension is unramified at \(\pi\). Since the norm
valuation is odd, at least one prime over \(\pi\) has odd
valuation in the factor \(r_1+r_2\), irrespective of the
sign choice. Also \(M/\mathbb Q(i)\) is unramified at
primes above \(p\notin S_0\), since it is built from the
units \(\alpha\), \(i\) and the radicals \(\sqrt2,\sqrt5\).
In (11) the factor \(r_2+r_3\) is a unit at every odd
prime. Thus \(X_1-(C-2i)\) has odd valuation at a prime
of \(M\) outside \(S_0\). It cannot become a square in an
extension unramified at that prime, as would be required
for a second halving.

**The other fibration.** Write \(t=u-u^{-1}\). The change
\((V,Z)=(cv,cvx)\) gives \(Z^2=V^3+tV^2+c^2V\), with
the order-two point \((0,0)\). Its corresponding isogeny
gives the point
\[
 X=x^2,\quad Z'=cx(v-v^{-1})\qquad\text{on}\qquad
 Z'^2=X\big((X-t)^2-4c^2\big).
\]
At an odd square index put \(n=2m+1\). The square roots
of \(X\), \(X-(t-2c)\) and \(X-(t+2c)\) are, up to sign,
\[
 x,\qquad B_+=\tfrac12(\theta\beta^m+\theta'\beta^{-m}),\qquad
 B_-=\tfrac12(\theta\beta^m-\theta'\beta^{-m}),
\]
with \(\theta=\sqrt{2+\sqrt2}\), \(\theta'=\sqrt{2-\sqrt2}\).
Here \(B_\pm^2=P_n\pm2c\). The first halving is defined
over \(K(\theta)\). In the corresponding version of (11),
the sum of the signed roots from \(B_+,B_-\) is a unit at
every odd prime, and the relative norm of \(x\pm B_+\) to \(K\) is
\(L_n-2c\). The conjugate factor is \(L_n+2c\).
At odd primes their valuation supports are disjoint in
\(K\), and the product is \((2L_n^2-1)/2\).

In the quadratic field \(\mathbb Q(\sqrt2)\), a rational
prime \(p>2\) dividing \(2L_n^2-1\) splits, because
\(2L_n^2\equiv1\pmod p\). At the prime dividing
\(L_n-2c\), the valuation is \(v_p(2L_n^2-1)\).
The same parity holds after extension to \(K\) if \(p>5\),
since that extension is unramified there. Thus an odd
valuation in \(2L_n^2-1\) forces ramification in the
second halving of every half point in this fibration.
Conversely at any \(p>5\) not dividing \(2L_n^2-1\),
the coordinates required for the second halving are units
at all primes above \(p\), by the same formulas. Adjoining
their square roots is unramified there.

As in the first fibration, the ramification cannot be
confined to any fixed \(S_0\) at sufficiently large square
indices, with effective threshold. If
\(2L_n^2-1=d z^2\) has squarefree part supported in \(S_0\),
use \(L_n^2+4=5F_n^2\) to obtain the integral point
\((L_n,5dF_nz)\) on \(W^2=5d(T^2+4)(2T^2-1)\).

On the two nonzero anchors there is a rational prime
\(p>5\) that must ramify in the second halving for the first
fibration and is unramified for the second fibration.
Indeed \(P_n^2+4\equiv5\pmod8\), so some prime with odd
valuation in it is \(5\bmod8\) because all its primes are
\(1\bmod4\). The prime 5 itself does not divide
\(P_n^2+4\) on either nonzero anchor, since the Pell
matrix has period dividing 12 modulo 5 and
\(P_{\pm3}\equiv0\pmod5\). A prime \(5\bmod8\) cannot
divide \(2L_n^2-1\). This distinguishes the two division
extensions even after passing to the compositum of their
fixed fields, which is unramified at that prime.

## 7. Divisibility evaluated along an index offset

Let \(q(U,V)\ne0\) be a Laurent polynomial over a number
field. If
\[
 \frac{q(\alpha^{2k},\beta^{2k})}{q(\alpha^k,\beta^k)}
\]
is integral outside a fixed finite set of places for all
sufficiently large \(k\), then every geometric irreducible
factor of \(q\) cuts out a monomial equation
\(U^aV^b=\zeta\) with \(\zeta\) a root of unity.

The denominator is eventually nonzero by its distinct
positive exponential bases, since \(\alpha,\beta\) are
multiplicatively independent. By the Hadamard quotient
theorem, the given quotient is eventually a sum of powers
of algebraic numbers with polynomial coefficients in \(k\).
[Van der Poorten, *Hadamard operations on rational functions*, Theorem A](https://www.numdam.org/article/GAU_1982-1983__10_1_A3_0.pdf)

Pass to \(k=dj\), with \(d\) a multiple of the torsion order
of the multiplicative group generated by all the bases and
\(\alpha,\beta\). Their \(d\)-th powers generate a torsion-free
group \(G\). In the group algebra of \(G\) with an additional
polynomial variable \(j\), the identity giving the quotient
holds formally by linear independence of the distinct
polynomial-exponential terms on the infinite tail. The two
evaluations of \(q\) are in the subgroup generated by
\(\alpha^d,\beta^d\). The group algebra is a domain, and
multiplication by the denominator preserves each coset of
that subgroup and the polynomial degree in \(j\). The
quotient therefore belongs to that same subgroup algebra
and has polynomial degree zero. Identifying the two
independent generators with \(U,V\) shows that
\(q(U,V)\mid q(U^2,V^2)\) over the algebraic closure.

Thus squaring sends every geometric component of the
zero locus into another component. Consider a periodic
component, whose return map is coordinate-wise raising
to \(m=2^e>1\). On its smooth projective completion this
map has degree \(m\), by composing with any nonconstant
torus coordinate. Let \(B\) contain all zeros and poles
of the two coordinates. Its inverse image under the
map equals itself, giving total ramification at those
points equal to \((m-1)|B|\). Riemann–Hurwitz gives
\((m-1)(2-2g)\ge(m-1)|B|\). Since \(|B|\ge2\), the curve
has genus zero and just two boundary points. Both torus
coordinates are then monomials in a parameter, up to
scalars. The constant in their primitive relation must
be a root of unity by periodicity. A preperiodic component
maps to a periodic one by a power map. The preimage of
the resulting monomial equation factors into equations
of the same kind, so the conclusion holds for it as well.

In particular, let a Laurent factor through \((1,1)\) be
used in a primitive norm identity on a shifted square
surface with \(u=\alpha^r U^M\), \(v=\beta^r V^M\), for
\(r=\pm3,-1\). Suppose a component through \((1,1)\) has
\(f(u,v)\) square in its geometric function field, as occurs
when the factor divides \(A^2-D f(u,v)B^2\) and \(B\) is
nonzero generically on that component. The factor cannot
satisfy the eventual divisibility above. Indeed a torsion
monomial component through \((1,1)\) maps to a monomial
curve through \((\alpha^r,\beta^r)\). A power map preserves
the multiplicities of zeros in the torus, so such a curve
must occur in the splitting classification in Section 1.
Families 1 and 2 fail at the anchor since \(P_r\) is real
and \(L_r\) integral. Family 4 fails by multiplicative
independence of \(\alpha,\beta\). In Family 3 the two
exponents on the curve are opposite. Their coefficients
could give a square up to a monomial only if one vanishes.
The positive sum cannot vanish, and the other would
require \(\alpha^{-r}=c\beta^{\pm r}\). Norm to
\(\mathbb Q(\sqrt5)\) would give \(\alpha^{-2r}=1/8\),
impossible for the quadratic unit of nonzero exponent.

## 8. Units over either mixed diagonal

Consider the power model \(S_M\) with equation
\[
 x^2=aU^M+bU^{-M}+c_1V^M+c_2V^{-M},\qquad
 a b=-1,\quad c_1c_2=1/8,
\]
where \(M\ge1\) and all coefficients are nonzero. Put
\(T=UV\) or \(T=U/V\). After localizing at any factors in
\(T\) alone, every unit of the square surface is of the
form \(U^k R(T)\). Here \(R\) is a rational function whose
zeros and poles are at zero, infinity, or the removed
values of \(T\). This holds over the algebraic closure and
thus in particular after any fixed coefficient extension.

Work first over the field of rational functions in \(T\).
The square equation becomes
\(x^2=A(T)U^M+B(T)U^{-M}\), where in the case \(T=UV\)
the coefficients are \(A=a+c_2T^{-M}\), \(B=b+c_1T^M\).
For \(T=U/V\) they are \(A=a+c_1T^{-M}\), \(B=b+c_2T^M\).
Each has simple nonzero zeros and is nonsquare in the
rational function field.

If \(M\) is even, the transformation \(Y=U^{M/2}x\)
gives \(Y^2=A(T)U^{2M}+B(T)\). The smooth projective
completion has a single closed point of degree two
over \(U=0\), by the nonsquareness of \(B\), and a single
closed point of degree two over infinity, by that of \(A\).
The coordinate \(U\) has a simple zero and a simple pole
there. The divisor of a unit on the affine fiber is
supported at these two closed points and has degree zero,
so is an integer multiple of the divisor of \(U\).

If \(M\) is odd, use \(Y=U^{(M+1)/2}x\) to obtain
\(Y^2=U(A(T)U^{2M}+B(T))\). The completion has genus
\(M\ge1\), and the two rational points over zero and
infinity are ramification points. The divisor of
\(U\) is twice their difference. That difference is not
principal, since a function with such a divisor would have
degree one on a curve of positive genus. Therefore any
principal divisor supported at these two points is again
an integer multiple of the divisor of \(U\).

Dividing by the corresponding power of \(U\) gives a
function with no divisor on the complete generic fiber,
so it is a scalar in the rational function field in \(T\).
At any nonzero finite value of \(T\) that has not been removed,
the square cover has a nonempty fiber with a divisor and
\(U\) remains a unit there. A zero or pole of \(R\) at that
value would give a zero or pole of the original function.
This proves the asserted unit description.

In particular, if a Laurent expression on the square cover
has norm to the torus supported only on one family of mixed
diagonal fibers, it becomes a unit on inverting those fibers.
The unit description makes it independent of \(x\), so its
quadratic norm has even order on every such fiber. This
explains why the two explicit factors of the shared norm in
[coupled norm descent](coupled-norm-descent.md#14-prime-support-of-the-shared-mixed-unit-norm)
require cofactors from the other diagonal.

## 9. Singular CM K3 geometry and the non-abelian \(D_4\) norm obstruction

Setting \(v=\beta^n\) on the odd square cover turns the curve into
the elliptic fibration
\[
 E_v:\qquad Y^2 = X^3 + c\,v(v^2+1)X^2 - v^4 X,
 \qquad c=\frac{1}{2\sqrt2}.
\]
The change of coordinates \((X,Y)=(v^2 u/\sqrt2, v^3 y/2^{3/4})\) puts
the fibration over \(\mathbb Q(v)\):
\[
 \widetilde E_v:\qquad y^2 = u^3 + A u^2 - 2u,
 \qquad A = \frac{v+v^{-1}}{2}, \qquad B = \frac{v-v^{-1}}{2}.
\]
On the integral model \(x_0=v^2 u\), \(y_0=v^3 y\), the Weierstrass
invariants are
\[
 c_4 = 4v^2(v^4+26v^2+1), \qquad
 \Delta = 16v^{10}(v^4+34v^2+1),
\]
with the same model in \(1/v\) at \(v=\infty\) (in the unscaled \(E_v\)
coordinates these correspond to \(c_4 = 2v^2(v^4+26v^2+1)\) and
\(\Delta_{\mathrm{poly}} = 2v^{10}(v^4+34v^2+1)\)). Because \(v=0,\infty\)
have valuation pair \((2,10)\), both fibers are of Kodaira type \(I_4^*\),
and the four simple roots of \(v^4+34v^2+1=0\) give four \(I_1\) fibers.
The relatively minimal elliptic surface has fundamental line bundle
\(\mathcal O_{\mathbb P^1}(2)\) and a zero section \(O\), so the
canonical bundle formula and Leray spectral sequence give trivial
canonical bundle and zero irregularity: the smooth minimal model
\(\overline S\) is a K3 surface of trivial lattice rank \(2+8+8=18\).

### Mordell–Weil lattice, CM endomorphism ring, and Néron–Severi saturation

The identities \(B^2=A^2-1\) and
\[
 (1-A)\bigl((1-A)^2+A(1-A)-2\bigr)=B^2,\qquad
 (-1-A)\bigl((-1-A)^2+A(-1-A)-2\bigr)=-B^2
\]
show identically that
\[
 P = \widetilde S_1 = (1-A,\, B) \in \widetilde E_v(\mathbb Q(v)), \qquad
 Q = \widetilde S_2 = (-1-A,\, iB) \in \widetilde E_v(\mathbb Q(i)(v)),
\]
along with the \(2\)-torsion section \(T_0 = (0,0)\), are sections of
\(\widetilde E_v\) (matching \(S_1=(-P_n+1/\sqrt2,\,Q_n/2^{3/4})\) and
\(S_2=(-P_n-1/\sqrt2,\,iQ_n/2^{3/4})\) on \(Y_0^2=u_0^3+P_n u_0^2-u_0\)).

The order-four automorphism \(\tau(v,u,y)=(-v,-u,iy)\) extends to
\(\overline S\) and acts on sections by \(\tau(P)=-Q\) and
\(\tau(Q)=P\). Specializing at \(v=2\) gives the integral model
\(Y^2=X^3+5X^2-32X\) sending \(P(2)\mapsto(-1,6)\) with
\(X([2](-1,6))=\frac{121}{16}\notin\mathbb Z\), proving infinite order
by Nagell–Lutz. By invariance of the canonical height under \(\tau\),
\(Q\) also has infinite order and \(\langle P,Q\rangle=\langle -Q,P\rangle=0\),
so Shioda–Tate gives Picard rank \(\rho=18+2=20\). Moreover, the global
holomorphic \(2\)-form
\[
 \omega = \frac{dv}{v}\wedge\frac{du}{2y}
 = \frac{dv\wedge dx_0}{2y_0}
\]
extends regularly across \(v=0,\infty\) and satisfies
\(\tau^*\omega = i\omega\). Hence \(J=\tau^*\) acts on the rank-\(2\)
transcendental lattice \(T(\overline S)\) with \(J^2=-1\), turning
\(T(\overline S)\) into a rank-\(1\) torsion-free \(\mathbb Z[i]\)-module.
Because \(\mathbb Z[i]\) is a principal ideal domain, a generator \(e\)
gives a \(\mathbb Z\)-basis \(e,Je\) with Gram matrix \(dI_2\) for a
positive even integer \(d\), and any rational Hodge endomorphism preserves
the \(\pm i\)-eigenlines of \(J\) and commutes with \(J\): thus the
transcendental Hodge endomorphism ring is \(\mathbb Z[i]\) and the
CM field is \(\mathbb Q(i)\).

Blowing up at \(v=0\) via \(x_0=vx_1\), \(y_0=vy_1\) yields
\(y_1^2=vx_1\bigl(x_1^2+\frac{1+v^2}{2}x_1-2v^2\bigr)\). The initial
multiplicity-\(2\) component meets the identity component and has a
simple-root node at \(x_1=-1/2\), whose resolution produces the other
multiplicity-\(1\) vector node \(\Theta_1\) of \(D_8\). Both \(P\) and
\(Q\) pass through \(x_1=-1/2+O(v)\) with \(v\) of order \(1\), so they
meet \(\Theta_1\) at both \(v=0\) and \(v=\infty\) and remain disjoint
from \(O\). By Shioda's height formula with inverse \(D_8\) Cartan entry
\(1\) at \(\Theta_1\),
\[
 \langle P,P\rangle = \langle Q,Q\rangle = 4 - 1 - 1 = 2,
 \qquad \langle P,Q\rangle = 0, \qquad P\cdot Q = 0,
\]
so the free height matrix is \(2I_2\). Torsion injects into the product
of the two \(I_4^*\) component groups (exponent \(2\)), and the
other generic \(2\)-torsion roots require \(A^2+8\) to be a square, which
its four simple zeros preclude; hence \(\mathrm{MW}(\overline S)_{\mathrm{tors}}=\langle T_0\rangle\cong\mathbb Z/2\mathbb Z\),
with \(T_0\) meeting a spinor node \(\Theta_8\) at both ends so its
local height correction balances \(4-2-2=0\).

If the finite-index free sublattice \(\mathbb Z P\oplus\mathbb Z Q\)
had index \(m\) in \(\mathrm{MW}(\overline S)/\langle T_0\rangle\), the
determinant formula would give \(|\det\mathrm{NS}(\overline S)|=4^2\cdot 2^2/(2^2 m^2)=16/m^2=d^2\)
by unimodularity of the K3 lattice, leaving \(m\in\{1,2\}\). From the
component groups, index \(2\) occurs only if \(P+Q\in 2\mathrm{MW}(\overline S)\)
up to doubles and torsion. Dual \(2\)-isogeny preimages of \(P+Q\) have
quotient coordinate \(\xi\) solving
\[
 \xi^2-\bigl(4x(P+Q)+2A\bigr)\xi+(A^2+8)
 = \left(\xi-\frac{i(v^2-6iv-1)}{2v^2}\right)\left(\xi+\frac{i(v^2+6iv-1)}{2}\right)
 = 0.
\]
If \(P+Q=2R\), the preimage arising from the first \(2\)-isogeny would
satisfy \(\xi=(y(R)/u(R))^2\); the simple zeros of both quadratic roots
rule this out over \(\overline{\mathbb Q}(v)\). Thus \(m=1\) and
\[
 \mathrm{MW}(\overline S) = \mathbb Z P \oplus \mathbb Z Q \oplus \mathbb Z/2\mathbb Z\cdot T_0
 \cong \mathbb Z^2 \oplus \mathbb Z/2\mathbb Z.
\]
Using the ordered basis \((F,O,\Theta^{(0)},\Theta^{(\infty)},P,Q)\)
with the positive \(D_8\) Cartan matrix \(C\) and \(\mathbf 1=(1,1)^t\),
the index-\(2\) sublattice has \(20\times 20\) Gram matrix
\[
 G=
 \begin{pmatrix}
  0&1&0&0&\mathbf 1^t\\
  1&-2&0&0&0\\
  0&0&-C&0&e_1\mathbf 1^t\\
  0&0&0&-C&e_1\mathbf 1^t\\
  \mathbf 1&0&\mathbf 1 e_1^t&\mathbf 1 e_1^t&-2I_2
 \end{pmatrix},
 \qquad \det G = -64.
\]
Adjoining \(T_0 = O + 2F - \sum_{\nu=0,\infty}(C^{-1}e_8)\cdot\Theta^{(\nu)}\)
with \(C^{-1}e_8=(1/2,1,3/2,2,5/2,3,3/2,2)^t\) (replacing
\(\Theta_1^{(0)}\)) produces a \(\mathbb Z\)-basis of the entire
Néron–Severi lattice \(\mathrm{NS}(\overline S)\) with
\(\det\mathrm{NS}(\overline S)=-16\) and Smith invariant factors
\(1^{18},4,4\). Consequently the transcendental lattice is \(T(\overline S)\cong 4I_2=[4,0,4]\),
and by the Shioda–Inose classification \(\overline S_{\mathbb C}\cong\operatorname{Km}(E_0^2)\)
for \(E_0:\,y^2=x^3-x\).

### Explicit Kummer correspondence and all-primes Frobenius proof

The quotient of \(\widetilde E_v\) by translation by \(T_0=(0,0)\) is
\[
 \xi = u + A - \frac{2}{u},\qquad \eta = y\left(1+\frac{2}{u^2}\right),\qquad
 \eta^2 = \xi\bigl((\xi-A)^2+8\bigr).
\]
Set \(r=\sqrt2\), \(k=3+2r=(1+r)^2\), \(\lambda=k^2\),
\(h=v/(ik)\), \(d_0=-ik/2\), and \(\rho_0=(1-i)(1+r)/2\)
(\(\rho_0^2=d_0\)). Then \(X=v^2\xi/d_0\), \(Y=v^3\eta/\rho_0^3\)
satisfy \(Y^2=X(X-e_1)(X-e_2)\) with \(e_1=h(h-1)(\lambda h+1)\),
\(e_2=h(h+1)(\lambda h-1)\), matching the Kuwata–Shioda Kummer pencil
\(J_6\). Defining
\[
 D = \frac{2(1-h)(1-\lambda h)}{h},\quad
 q = \frac{X}{h^2 D}-\frac12,\quad
 a = 1+\frac1q,\quad b = \frac{a}{h},\quad
 W = \frac{bY}{q^2h^3 D}
\]
gives the birational Kummer model \(W^2 = a(a^2-1)b(b-1)(b-\lambda)\),
with inverse \(h=a/b\), \(q=1/(a-1)\), \(X=h^2 D(q+1/2)\). Substituting
\(z=b/k\), \(a_2 = 1 + (z-6+z^{-1})/4\), and \(W_2 = W(1-z^{-2})/(8(1+r)^3)\)
exhibits the explicit \(2\)-isogeny from \(b(b-1)(b-\lambda)\) to
\(E_0\), giving \(W_2^2 = a(a^2-1)a_2(a_2^2-1)\) on \(\operatorname{Km}(E_0^2)\).

**Theorem (All-Primes Frobenius Trace Formulas).** Let \(p\ge 7\) be a
prime with \(p\equiv\pm1\pmod8\), and let \(r_2\in\mathbb F_p\) be
the chosen square root of \(2\) with \(c=1/(2r_2)\). Writing \(\#E_v(\mathbb F_p)-(p+1)=-a_p(E_v)\)
in terms of the quadratic character \(\chi\) on \(\mathbb F_p\) (with \(\chi(0)=0\)):
1. *Weighted trace:* \(\sum_{v\in\mathbb F_p^\times}(v/p)\bigl(\#E_v(\mathbb F_p)-(p+1)\bigr)=(r_2/p)(2p+2)\).
2. *Unweighted trace:*
   \[
    \sum_{v\in\mathbb F_p^\times}\bigl(\#E_v(\mathbb F_p)-(p+1)\bigr)
    = \begin{cases}
      0, & p\equiv7,15\pmod{16},\\
      (2/p)_4\cdot 4a^2, & p=a^2+b^2\equiv1\pmod8,\ a\ \text{odd}.
    \end{cases}
   \]

*Proof.* Set \(s=(w-w^{-1})/r_2\) and \(t=v+v^{-1}\) in
\(\sum_{w\ne0}\chi(w-w^{-1}+r_2^{-1}t)\) (coming from \(X=v^2 w\) after
rescaling). The multiplicity of \(s\) is \(1+\chi(s^2+32)\) and the
signed \(t\)-multiplicity (weight \((v/p)\)) is \(\chi(t+2)+\chi(t-2)\).
The constant part of the \(s\)-multiplicity sums to zero, and for either sign,
\(\sum_t\chi((s+t)(t\pm2))=-1+p\,\mathbf 1_{s=\pm2}\). Since
\(\sum_s\chi(s^2+32)=-1\) and \(\chi(36)=1\), the weighted sum equals
\(\chi(r_2)(2p+2)\). For the unweighted trace, the unsigned
\(t\)-multiplicity is \(1+\chi(t^2-4)\), giving \(\chi(r_2)H\) with
\(H=\sum_{s,t}\chi((s^2+32)(t^2-4)(s+t))\). When \(p\equiv7\pmod8\),
\(\chi(-1)=-1\), so negating \((s,t)\) gives \(H=-H=0\). When
\(p\equiv1\pmod8\), the Kummer coordinates and \(2\)-isogeny are defined
over \(\mathbb F_p\); preserving fiberwise cubic character sums (using
\(\sum_{u\ne0}\chi(u+A-2/u)\) and projective cubic counts at the singular
parameters \(h=1,\lambda^{-1}\), where \(\lambda\ne0,1,-1\) via
\(\lambda-1=4r_2 k\) and \(\lambda+1=6k\)) gives
\(H=\sum_{h\ne0}S_h\) and
\[
 \sum_{b\in\mathbb F_p}\chi\bigl(h(hb-1)(hb+1)(b-1)(b-\lambda)\bigr)
 = S_h - \chi(h).
\]
Summing over \(h\in\mathbb F_p^\times\) cancels \(\sum_{h\ne0}\chi(h)=0\)
and substitution \(a=hb\) factors \(H\) as the product of the elliptic
character sums of \(E_0\) and its \(2\)-isogenous curve
\(y^2=b(b-1)(b-\lambda)\), giving \(H=a_p(E_0)^2=4a^2\) (with \(a\) odd
since rational \(2\)-torsion forces \(a_p(E_0)\equiv2\pmod4\)), while
\(\chi(r_2)=(2/p)_4\). \(\square\)

### Effective Kummer twist variation on \((u,v)=(\alpha^n,\beta^n)\)

**Proposition (Twist Separation and Effective Escape of Odd Valuations).**
Work over \(F=\mathbb Q(2^{1/4},i,\sqrt5)\). At an odd square index
\(a_n=x_n^2\), the normalized quotient coordinate \(\xi=r\,a_n\) and
\(B=Q_n\) satisfy \((\xi-A)^2+8=2L_n^2+8=10F_n^2\), so
\(\xi((\xi-A)^2+8)=10r(x_nF_n)^2\) is a square in \(F\) (since \(2,5,r\in F^{\times2}\)).
The induced Kummer twist \(\delta_n=a(a^2-1)\) in
\(W_2^2=\delta_n a_2(a_2^2-1)\) is given by
\[
 a = \frac{\xi+C_n}{\xi-C_n},\qquad C_n = Q_n-3i,\qquad
 \delta_n = \frac{4\xi C_n(\xi^2-C_n^2)}{(\xi-C_n)^4},
\]
whose square class in \(F^\times/(F^\times)^2\) for \(x_n\ne0\) is
represented by \(C_n(\xi^2-C_n^2)\).
1. At the signed square indices \(n=-3,3\), \(Q_{-3}=-7\) (\(a_{-3}=1\))
   and \(Q_3=7\) (\(a_3=9\)) yield
   \(\tfrac12(\xi^2-C_{-3}^2)=-19-21i\) (Gaussian norm \(2\cdot401\))
   and \(\tfrac12(\xi^2-C_3^2)=61+21i=(1+i)(41-20i)\) (Gaussian norm
   \(2\cdot2081\)), separated by odd valuation above \(2081\) (which is
   unramified in \(F\)). The anchor \(n=-1\) gives the branch point \(a=-1\), \(W_2=0\).
2. For any fixed finite set of rational primes \(S_0\) containing \(2,3,5\)
   (and the ramified primes of any fixed finite extension of \(F\)), for
   every sufficiently large positive odd square index \(a_n=x_n^2\),
   \(\delta_n\) acquires an odd-valuation prime ideal outside \(S_0\).

Indeed, \(N_{\mathbb Q(i)/\mathbb Q}(Q_n-3i)=Q_n^2+9=2(P_n^2+4)\), and
\(\gcd(Q_n+3i,Q_n-3i)\) divides \(6\); hence any odd prime \(p\notin S_0\)
with odd valuation in \(P_n^2+4\) transfers odd valuation to a prime
of \(F\) above \(C_n\), while \(v(\xi)\) is even at \(a_n=x_n^2\), so
\(v(\xi^2-C_n^2)\) is even and \(v(\delta_n)\) is odd. If all primes of
odd valuation in \(P_n^2+4\) lay in \(S_0\), then \(P_n^2+4=dz^2\) for
one of finitely many squarefree \(d\) supported on \(S_0\), making
\((P_n,dzQ_n)\) an integral point on the squarefree quartic
\(W^2=d(T^2+4)(2T^2-1)\), bounded effectively by Theorem~2.2 of
Bérczes–Evertse–Győry.

### Non-abelian \(D_4\) norm obstruction and exact active-prime overlap

Starting from Family 2 (\(\beta^{-1}w_-^2=\sqrt2 P_n-1\),
\(\beta w_+^2=\sqrt2 P_n+1\), \(w_+ w_-=(-1)^{(n-1)/2}Q_n\), with
\(\gcd(w_+,w_-)=1\) in \(\mathbb Z[\sqrt2]\) because
\(\beta w_+^2-\beta^{-1}w_-^2=2\) and \(Q_n\) is odd), every odd square
solution \(a_n=x^2\) satisfies
\[
 (\beta w_+)^2 - \sqrt2\,(w_- x)^2 = -\beta\,\gamma_n,
\]
where
\[
 \gamma_n = (2P_n^2+2L_n P_n-1)-(2P_n+L_n)\sqrt2
 = 2\,N_{K/\mathbb Q(\sqrt2)}\!\left(\alpha^n+P_n-\frac{1}{\sqrt2}\right)
 \in \mathbb Z[\sqrt2].
\]
At any odd prime ideal \(\mathfrak p\) of \(\mathbb Z[\sqrt2]\) with
\((\sqrt2/\mathfrak p)_2=-1\), the quadratic form
\((\beta w_+)^2-\sqrt2(w_-x)^2\) forces
\[
 v_{\mathfrak p}(\gamma_n)=2\min\bigl(v_{\mathfrak p}(w_+),\,v_p(x)\bigr),
\]
which is always even; furthermore \(\mathfrak p\mid\gamma_n\) forces
\(\mathfrak p\mid w_+\mid Q_n\) (so \(p\mid Q_n\)) and \(p\mid x\).
On the other hand, \(Q_n=(\beta^n-\beta^{-n})/2\) for odd \(n\) is
coprime to every prime \(p\equiv5\pmod8\) (as \(\beta^{p+1}=-1\) and
\((p+1)/2\) is odd, making \(\operatorname{ord}(\beta^2)\) even) and to
every prime \(p\equiv1\pmod{16}\) with \((2/p)_4=-1\) (since
\((2+\sqrt2/\mathfrak p)=+1\) and \((\sqrt2/\mathfrak p)=-1\) give
\((\beta/\mathfrak p)=-1\), forcing \(8\mid\operatorname{ord}_{\mathfrak p}(\beta^2)\));
likewise \(5\nmid N(\gamma_n)\) for all odd \(n\). Calling a prime active
when it divides a norm source at a place with nonsquare twist, the
rational primes \(p>5\) active in the \(D_4\) test on an odd square
index are precisely
\[
 \{p\equiv9\pmod{16}:p\mid T_n\}\ \cup\ \{p\equiv15\pmod{16}:p\mid\gcd(T_n,a_n)\},
\]
with both the active \(D_4\) valuation and the dual Lucas valuation equal
to \(2\min(v_p(Q_n),v_p(x))\) at \(p\equiv9\pmod{16}\) (where \(w_-\) is a unit).
At every split prime \(p\equiv1\pmod{16}\) with \((5/p)=1\) and
\((2/p)_4=-1\)—primes invisible to both \(M_s\) and \(T_n\) because
\(p\equiv1\pmod{16}\)—both \(\mathfrak p\mid p\) satisfy
\((\sqrt2/\mathfrak p)_2=-1\), so \(p\mid N(\gamma_n)\) is excluded on
every odd square index. Using certified primes \(p=16q+1\) with
\(q>10^6\) and \(v_p(N(\gamma_{n_0}))=1\), we exclude three explicit
infinite progressions \(n\equiv n_0\pmod{16q}\) intersecting
\(n\equiv r\pmod{720720}\):

| Branch \(r\bmod 720720\) | Prime \(p=16q+1\) | Quotient \(q\) | Seed \(n_0\) | \((N(\gamma_{n_0})/p)\bmod p\) |
|---:|---:|---:|---:|---:|
| \(3\) | \(16245809\) | \(1015363\) | \(6835011\) | \(10787451\) |
| \(-3\) | \(16016369\) | \(1001023\) | \(1255421\) | \(4880179\) |
| \(-1\) | \(16067729\) | \(1004233\) | \(2629727\) | \(10912313\) |

## Reproduction

Run:

    python3 verify_unified_structure.py
    python3 verify_k3_and_norm_closure.py

The certificates verify all constants for the \(N=6\) Subspace Theorem
reduction, the dual \(\mathbb Z[\sqrt2]\) and mixed-unit norm identities,
every §2 and §3 prime witness, the all-parity Frobenius identity, the
\(p=19,307\) double-root liftings, the 5-adic split linear system, and
the singular CM K3 invariants, Néron–Severi/transcendental lattices,
Kuwata–Shioda Kummer identities, twist separation, Frobenius trace
formulas, 19 terminal-period exclusions, reciprocity laws, extended
Gaussian/rational census, and infinite \(D_4\) progression witnesses.
