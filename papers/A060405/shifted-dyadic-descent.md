# Dyadic factors at a fixed valuation of the index offset

Let \(n_0\in\{3,-3,-1\}\), write \(n=n_0+k\) with
\(k=2^a m\), and suppose \(a\ge4\) and \(m\) is odd.
The [extended lifting certificate](extended-lifting.md) gives
\(a\ge14\) for a square index \(n\) with \(k>0\).
Use \(\alpha=(1+\sqrt5)/2\), \(\beta=1+\sqrt2\),
\(\eta=\beta/\alpha^2\), and \(\xi=\beta\alpha^2\).
For \(j\ge1\), set
\[
 d=2^j,\qquad C_j=L_{2d}+2Q_d.
\]

## Mixed and companion dyadic factors

The conjugates of \(\eta^d\) are
\(\eta^d,\xi^d,\eta^{-d},\xi^{-d}\). Pairing each with its
inverse gives
\[
 N_{\mathbb Q(\sqrt2,\sqrt5)/\mathbb Q}(\eta^d+1)
 =\big(\beta^d+\beta^{-d}+\alpha^{2d}+\alpha^{-2d}\big)^2
 = C_j^2.
\]
For \(j=0\), the norm of \(\eta+1\) is \(-1\) by the odd norm
formula in [coupled norm descent](coupled-norm-descent.md) §6.
The Lucas and Pell companion factors at \(j=0\) are both 1.

**Splitting lemma.** For \(j\ge3\), every prime divisor \(p\)
of \(C_j\) splits completely in \(\mathbb Q(\sqrt2,\sqrt5)\)
and satisfies \(p\equiv1\pmod{2^{j+1}}\).

Indeed \(C_1=13\), \(C_2=81\), and Lucas and Pell doubling show
\(C_j\) is odd and \(C_j\equiv1\pmod5\) for \(j\ge2\).
At an ideal above any \(p\mid C_j\), the order of \(\eta\)
is \(2^{j+1}\). If \((2/p)=-1\), the residue degree is two
and \(v_2(p^2-1)=3\), which precludes \(j\ge3\).
If \((2/p)=1\) and \((5/p)=-1\), Frobenius exchanges
\(\eta,\xi\), giving \(\eta^d=\xi^d=-1\). Hence
\(\beta^{2d}=\alpha^{4d}=1\). For \(p\equiv7\pmod8\),
this gives \(\beta=\pm1\) in \(\mathbb F_p\), incompatible
with \(\beta=1+\sqrt2\) at odd \(p\). For \(p\equiv1\pmod8\),
the identities \(\alpha^{p+1}=-1\) and \(\alpha^{4d}=1\)
give order four for \(\alpha\). Both elements of order four
lie in \(\mathbb F_p\), contradicting \((5/p)=-1\).
Thus the residue field is \(\mathbb F_p\), where the order
of \(\eta\) divides \(p-1\). In particular every prime of
\(C_j\) for \(j\ge3\) has character \(+1\) under the mod-16
character used in [rational norm descent](coupled-norm-descent.md).

Let \(p\mid C_j\) with \(j<a\), and choose a prime ideal
over \(p\) where \(\eta^d=-1\). The order of \(\eta\) is
\(2d\), so \(\eta^k=1\). Put \(t=\alpha^k\),
\(b=\alpha^{n_0}\), and \(c=\beta^{n_0}\) in this residue field.
Then \(\beta^k=t^2\) and
\[
 t^2 a_n=\frac{c t^4+c^{-1}}{2\sqrt2}+b t^3-b^{-1}t.
\]
The shifted square equation becomes
\[
 t^2(x^2-a_{n_0})=(t-1)
 \left(\frac{(t+1)(c t^2-c^{-1})}{2\sqrt2}+b t^2+b^{-1}t\right).
\]
In the signed identities of [coupled norm descent](coupled-norm-descent.md) §2,
the product on the right reduces to
\((\eta^{n_0}-\sigma)(\xi^{n_0}t^4-\sigma)\).
The factor \(\eta^{n_0}-\sigma\) is a unit because \(n_0\)
is odd and \(2d\ge4\). The two companion factors
\(L_d,Q_d\) correspond to \(\alpha^{2d}=-1,\beta^{2d}=-1\),
respectively, giving exact order \(4d\) for the indicated unit.

## A criterion for simultaneous square residues

For an odd prime \(p\ne5\), let \(e_p\) be the maximum of the
two valuations at 2 of the orders of the Lucas and Pell
recurrence matrices modulo \(p\).

**Proposition.** Fix \(a\ge4\). Consider any finite collection
of moduli \(p^h\), where every \(p\) divides \(C_jL_{2^j}Q_{2^j}\)
for some \(1\le j<a\), or divides \(C_a\).
Suppose \(e_p\le a+1\) for each \(p\)
that splits completely in \(\mathbb Q(\sqrt2,\sqrt5)\).
For each anchor \(n_0\), infinitely many positive \(n\) satisfy
\(v_2(n-n_0)=a\) and make \(a_n\) a square modulo every chosen
prime power. The offsets can also be taken divisible by any
prescribed odd integer.

**Proof.** The terms \(L_{2^j}\) and \(Q_{2^j}\) are odd.
The initial values \(L_2=Q_2=3\) and the doubling formulas
\(L_{2d}=L_d^2-2\), \(Q_{2d}=2Q_d^2-1\) show that
these terms and \(C_j\) are coprime to 5. For the latter
claim, \(C_1=13\), and for \(j\ge2\) one has \(L_{2d}\equiv
Q_d\equiv2\pmod5\).

It suffices to prove \(e_p\le a+1\) at the primes that
have residue degree two. If 2 is a nonsquare modulo \(p\),
then \(p\equiv3,5\pmod8\) and \(v_2(p^2-1)=3\). Both
recurrence matrices diagonalize over \(\mathbb F_{p^2}\).
If 2 is a square and 5 a nonsquare, then
\(\beta\in\mathbb F_p^\times\) and
\(\alpha^{p+1}=-1\) in \(\mathbb F_{p^2}\).
For \(p\equiv1\pmod8\), the order of \(\alpha\) has
valuation 2 at 2. For \(p\equiv7\pmod8\), the order of
\(\beta\) has valuation at most 1 at 2.
The splitting lemma and the values \(C_1=13,C_2=81\)
cover the mixed factors.
At a prime dividing \(L_d\) or \(Q_d\), the order of
the indicated unit is \(4d\). If \(p\equiv1\pmod8\),
only \(Q_d\) can vanish, and if \(p\equiv7\pmod8\),
only \(L_d\) can vanish. In both cases \(e_p\le j+2\).
The conjugate of each unit is its negative inverse, which
preserves these upper bounds on the valuations at 2.

Choose \(m\) divisible by the odd parts of the matrix orders
modulo all the chosen prime powers and by the prescribed odd
integer. The reduction kernels from modulus \(p^h\) to \(p\)
are \(p\)-groups, so the valuations at 2 of the orders are
unchanged. For such an odd \(m\), each matrix raised to
\(k=2^a m\) has order dividing two modulo \(p^h\).
Its eigenvalues modulo \(p\) are equal signs, because the
original eigenvalues are negative inverses and \(k\) is even.
The matrix is therefore that scalar sign modulo \(p\), and
the reduction kernel of odd order gives the same sign modulo
\(p^h\). Write the two signs as \(\delta_L,\delta_P\).
It follows that
\(a_n\equiv\delta_L L_{n_0}+\delta_P P_{n_0}\pmod{p^h}\).

If both signs are positive, this is \(a_{n_0}\).
A negative sign requires \(2\) to be a square modulo \(p\),
since otherwise \(e_p\le3\). If just the Lucas sign is
negative, the value is \(a_{-n_0}\in\{1,9,2\}\), a square
modulo every power of such a \(p\).
If the Pell sign is negative, the order of \(\beta\) has
valuation \(a+1\) at 2 and \(\beta\in\mathbb F_p^\times\).
Thus \(p\equiv1\pmod{2^{a+1}}\), and \(-1\) and 2 are
squares modulo every power of \(p\). The resulting values
\(-a_{n_0}\) or \(-a_{-n_0}\) are squares as well.
All positive odd multiples of the resulting odd modulus for
\(m\) are admissible. \(\square\)

## Exact range of the prime test

**Corollary.** For every fixed \(a\ge14\) the preceding proposition
applies to all primes \(p\le10^8\) from the layers \(1\le j<a\)
and from \(C_a\).
In particular, the prescribed odd integer can be
\(720720/16\), or the odd part of the larger forced divisor for
the chosen anchor.

The [certificate](verify_shifted_dyadic.py) checks this as follows.
A possible exception must split completely and satisfy
\(p\equiv1\pmod{2^{16}}\). For each such prime up to \(10^8\),
it computes \(e_p\) by removing the odd part of \(p-1\) from
the matrix orders. An exception would have \(14\le a\le e_p-2\)
and consequently \(1\le j\le e_p-3\) for the companion factors
and \(1\le j\le e_p-2\) for the mixed factor. The certificate
tests these ranges by doubling modulo \(p\). It finds zero
exceptions among the 80 primes tested.

The local coverage question for this approach is whether
the deeper order condition \(e_p\ge a+2\) can supply
obstructions uniformly in \(a\ge14\). For the families above,
this condition confines the search to completely split primes
with \(p\equiv1\pmod{2^{a+2}}\).

## A reciprocity character on the mixed factors

For \(j\ge3\) and \(p\mid C_j\), define
\(\chi_\alpha(p)=(\alpha\bmod p\,/\,p)\) by choosing either
root of \(X^2-X-1\) over \(\mathbb F_p\). The splitting lemma
gives \(p\equiv1\pmod{16}\), and the two roots are negative
inverses, so their quadratic characters agree.

**Theorem.** For every \(j\ge3\),
\[
 \prod_{p\mid C_j}\chi_\alpha(p)^{v_p(C_j)}=-1.
\]
In particular \(C_j\) has a prime of odd valuation at which
\(\alpha\) has the full 2-primary order available in
\(\mathbb F_p^\times\).

**Proof.** In \(J=\mathbb Q(\sqrt{-5})\), set
\[
 w_j=2Q_{2^{j-1}}+F_{2^j}\sqrt{-5}.
\]
Lucas and Pell doubling give
\[
 C_j=4Q_{2^{j-1}}^2+5F_{2^j}^2=N_{J/\mathbb Q}(w_j).
\]
Indeed for \(d=2^j\) one has \(L_{2d}=5F_d^2+2\)
and \(2Q_d=4Q_{d/2}^2-2\).

Let \(E=J(i)=\mathbb Q(i,\sqrt5)\) and
\(W=E(\sqrt\alpha)\). The nontrivial automorphism of \(E/J\)
sends \(i\) to \(-i\) and \(\alpha\) to \(-\alpha^{-1}\).
Sending \(\sqrt\alpha\) to \(i/\sqrt\alpha\) gives a lift
whose square sends \(\sqrt\alpha\) to \(-\sqrt\alpha\).
The same computation with either possible sign shows that
\(\sqrt\alpha\) cannot already belong to \(E\).
Thus \(W/J\) is cyclic of degree four. The two quadratic
steps use units \(-1,\alpha\), so their defining
discriminants are units away from 2. The extension \(W/J\)
is therefore unramified at every odd prime.

Each rational \(p\mid C_j\) splits completely in \(E\).
At a prime of \(J\) above such a \(p\), its Frobenius in
\(\operatorname{Gal}(W/J)\) is in the order-two subgroup
fixing \(E\). Identify the identity and nonidentity there
with \(+1,-1\), respectively. In this identification the
Frobenius equals \(\chi_\alpha(p)\), by reduction of
\(X^2-\alpha\). The Artin symbol of \((w_j)\) is consequently
\(\prod_{p\mid C_j}\chi_\alpha(p)^{v_p(C_j)}\).
The same symbol is obtained from \((\overline{w_j})\).

By [Artin reciprocity](https://www.jmilne.org/math/CourseNotes/CFT.pdf),
this ideal symbol is the inverse of the local symbol of
\(w_j\) at the unique prime of \(J\) over 2. Indeed \(w_j\)
has odd norm, every other finite place is unramified,
and the archimedean place is complex.
In the dyadic completion \(J_2\), an element of
\(1+32\mathcal O_{J_2}\) is a fourth power: with
\(v(2)=2\), the polynomial \(X^4-u\) at \(X=1\) has
\(v(1-u)\ge10>2v(4)=8\). Hence the local symbol of a
unit depends only on its residue modulo 32.

For \(j\ge4\), the identities
\(Q_{2d}=2Q_d^2-1\), \(L_{2d}=L_d^2-2\), and
\(F_{2d}=F_d L_d\) give
\[
 Q_{2^{j-1}}\equiv1\pmod{16},\qquad
 L_{2^j}\equiv-1\pmod{32},\qquad
 F_{2^j}\equiv(-1)^{j-4}F_{16}\pmod{32}.
\]
The starting residues are \(Q_8=577\), \(L_{16}=2207\),
and \(F_{16}=987\). Thus \(w_j\) is congruent to \(w_4\)
or \(\overline{w_4}\) modulo 32, and both give the same
Artin symbol. Finally \(C_3=3361\) and \(C_4=6202561\)
are primes, with \(\chi_\alpha(C_3)=\chi_\alpha(C_4)=-1\)
by the [exact certificate](verify_shifted_dyadic.py). \(\square\)

There is also a character \(\chi_5(p)=(\sqrt5\bmod p\,/\,p)\)
on the same primes. Pair the root choices by \(\sqrt5=2\alpha-1\),
and let \(i\in\mathbb F_p\) be a square root of \(-1\).
Choose a primitive fifth root \(\zeta\)
with \(\zeta+\zeta^{-1}=\alpha^{-1}\) in
\(\overline{\mathbb F}_p\). Then
\(((\zeta-\zeta^{-1})/i)^2=\alpha\sqrt5\).
Frobenius acts on this square root by \(+1\) when
\(p\equiv1\pmod5\) and by \(-1\) when \(p\equiv-1\pmod5\).
The recurrence gives \(Q_{2^{j-1}}\equiv Q_4\equiv2\pmod5\),
so \(C_j\equiv4Q_{2^{j-1}}^2\equiv1\pmod5\). Multiplying over its prime
factors gives
\(\prod_{p\mid C_j}\chi_5(p)^{v_p(C_j)}=-1\) as well.

For \(p\mid C_j\), put \(e=v_2(p-1)\) and
\(\chi_\beta(p)=(\beta\bmod p\,/\,p)\).
Since \(\eta=\beta/\alpha^2\) has order \(2^{j+1}\) at a
prime above \(p\), \(\chi_\beta(p)=-1\) precisely when
\(e=j+1\). For \(j\ge2\), doubling from \(L_4=7,Q_4=17\)
gives \(v_2(L_{2^{j+1}}+1)=j+2\) and
\(v_2(Q_{2^j}-1)=2j\), so \(v_2(C_j-1)=j+2\).
For \(j\ge3\), reducing the prime factorization of \(C_j\)
modulo \(2^{j+2}\) now shows
\[
 \sum_{\substack{p\mid C_j\\ v_2(p-1)=j+1}}v_p(C_j)
 \equiv0\pmod2.
\]
Thus \(\prod_{p\mid C_j}\chi_\beta(p)^{v_p(C_j)}=1\),
while the product for \(\chi_\alpha\) is \(-1\).

## Prime moduli with fourth-root phases

Consider any prime \(p=1+2^{a+2}\ell\) with \(a\ge4\), \(\ell\)
odd and \(p\equiv\pm1\pmod5\). Write \(t=\alpha^{2^a m}\)
and \(v=\beta^{2^a m}\) for odd \(m\) divisible by the odd
parts of both orders. In particular \(\ell\mid m\) suffices.
The values \(t,v\) are fourth roots of unity. They have
order four precisely when \(\chi_\alpha(p)=-1\) and
\(\chi_\beta(p)=-1\), respectively. All fourth roots
are squares in \(\mathbb F_p\).

For \(n_0=\pm3\), the square class of \(a_{n_0+2^a m}\)
is independent of the signs of these phases:

| \(\chi_\alpha(p)\) | \(\chi_\beta(p)\) | Quadratic character of the shifted term |
|:---:|:---:|:---:|
| \(+1\) | \(+1\) | \(+1\) |
| \(-1\) | \(+1\) | \(\chi_5(p)\) |
| \(+1\) | \(-1\) | \(-1\) |
| \(-1\) | \(-1\) | \(-1\) |

When both phases are signs, the values are \(\pm1,\pm9\).
For \(t\) of order four and \(v\) a sign, put \(z=t/v\).
The value is \(v(5+2z\sqrt5)\), and
\(5+2z\sqrt5=\sqrt5(\alpha+z\alpha^{-1})^2\).
For \(v\) of order four and \(t\) a sign, put \(z=v/t\).
After scaling by \(\pm t/\sqrt2\), the relevant value is
\(4\sqrt2+7z=z(2\sqrt2-z)^2\), so its character is
\((\sqrt2/p)=\chi_\beta(p)\). When both phases have order
four, the same character follows from
\((\sqrt5\pm\sqrt2)^2=7\pm2\sqrt{10}\).

For \(n_0=-1\), the corresponding four exact characters are
\[
 \begin{array}{c|c|c}
 \chi_\alpha & \chi_\beta & (a_{-1+2^a m}/p)\\ \hline
 +1 & +1 & 0\text{ or }1\\
 -1 & +1 & (\,1+(t/v)\sqrt5\,/\,p)\\
 +1 & -1 & -(\,\sqrt2+v/t\,/\,p)\\
 -1 & -1 & -1 .
 \end{array}
\]
The first row gives \(0,\pm2\). The middle rows follow
from \(L_{-1}=-1\), \(P_{-1}=1\), \(Q_{-1}=-1\),
and \(F_{-1}=1\). In the last row the identity
\[
 (\sqrt{10}+1)\alpha\beta
 =\left(\frac{\beta^2+\sqrt5}{2}\right)^2
\]
and \((\sqrt{10}+1)(\sqrt{10}-1)=9\) give the character
\(\chi_\alpha(p)=-1\).

For the same anchor there is an exact valuation formula.
Writing \(n=2b-1\), addition gives
\[
 a_{2b-1}=5F_bF_{b-1}+2P_bQ_{b-1}.
\]
For \(b=2^{a-1}m\) with \(3\mid m\), \(m\) odd and \(a\ge2\),
the two summands have valuations \(a+1\) and \(a\).
Indeed, the Fibonacci and Lucas recurrences modulo \(4\)
and \(8\) give \(v_2(F_c)=1\), \(v_2(L_c)=2\) for odd
multiples \(c\) of 3, and \(v_2(L_c)=1\) for even
multiples of 3. Iterating \(F_{2c}=F_cL_c\) gives
\(v_2(F_b)=v_2(b)+2\) and \(F_{b-1}\) is odd.
The identities \(P_{2c}=2P_cQ_c\) and \(2\nmid Q_c\)
give \(v_2(P_b)=v_2(b)\). Thus \(v_2(a_{2b-1})=a\).

## A square obstruction one layer above the offset valuation

Suppose \(a\ge4\), and let \(p\mid C_{a+1}\) satisfy
\(v_2(p-1)=a+2\) and \(\chi_\alpha(p)=-1\).
Choose the prime above \(p\) at which \(\eta\) has order
\(2^{a+2}\), and let \(h\) be the odd part of the order of
\(\alpha\) there. Then for all odd \(m\) divisible by \(h\),
\(a_{n_0+2^a m}\) is a quadratic nonresidue modulo \(p\) for
each of the three anchors \(n_0\).

Indeed, put \(t=\alpha^{2^a m}\) and \(v=\beta^{2^a m}\)
in \(\mathbb F_p\). Both are fourth roots of unity of order
four. For \(t\), this follows from \(\chi_\alpha(p)=-1\)
and \(h\mid m\). For \(v\), use
\(v=\eta^{2^a m}t^2=-\eta^{2^a m}\).
Writing \(\varepsilon=v/t\in\{1,-1\}\), the Binet expressions
give
\[
 a_{n_0+2^a m}=\frac{t}{\sqrt2}
   \left(\sqrt{10}F_{n_0}+\varepsilon Q_{n_0}\right)
 \quad\text{in }\mathbb F_p.
\]
Here \(t\) and \(-1\) are squares since \(p\equiv1\pmod{16}\).
Moreover \(\sqrt2\beta=2+\sqrt2\) is a square by reduction of
the sixteenth-root identity in
[rational norm descent](coupled-norm-descent.md) §6. Thus
\(\sqrt2\) has the square class of \(\beta\), which is
nonsquare since \(\beta/\alpha^2=\eta\) has full 2-primary order.

For \(n_0=\pm3\), \(F_{n_0}=2\), \(Q_{n_0}=\pm7\), and the
parenthesized expression is \(2\sqrt{10}\pm7\), with square
class \(1\) by the identities
\((\sqrt5\pm\sqrt2)^2=7\pm2\sqrt{10}\).
For \(n_0=-1\), \(F_{n_0}=1\) and \(Q_{n_0}=-1\).
The two values \(\sqrt{10}\pm1\) have the same square class
because their product is \(9\), and
\[
 (\sqrt{10}+1)\alpha\beta
    =\left(\frac{\beta^2+\sqrt5}{2}\right)^2.
\]
Thus the full value has the square class of \(\alpha\)
on the \(-1\) branch and of \(\beta\) on the other two.
Both classes are nonsquare.

For instance, \(p=590232001\) divides \(C_5\), has
\(v_2(p-1)=6\), and has \(\chi_\alpha(p)=-1\). Here
\(a=4\) and the odd part of \(p-1\) is \(9222375\).
The [certificate](verify_shifted_dyadic.py) checks this prime
and the three nonresidues for \(m=9222375\).
For \(a=23\), the prime \(167772161=5\cdot2^{25}+1\)
divides \(C_{24}\). At this prime \(\alpha\) has exact
order \(2^{25}\), so \(h=1\). The proposition excludes
every offset with \(v_2(n-n_0)=23\) on each of the
three branches.

A second direct test treats \(a=20\) on the two branches
\(n_0=\pm3\). Their allowed offsets are divisible by
\(720720\), hence \(11\mid m\). Modulo \(p=230686721\),
the Lucas and Pell matrices both have period dividing
\(44\cdot2^{20}\). The only multiplier residues to check
are therefore \(m=11,33\pmod{44}\). The certificate
checks a nonresidue at both offsets for both anchors.

The uniform application of the one-layer obstruction
requires a prime with the stated valuation at 2 and
with odd order divisor \(h\mid m\) for each candidate.

## Exclusion of every offset valuation from 14 through 1000

For \(n_0=\pm3\), any nonzero offset at a square index satisfies
\(v_2(n-n_0)\ge1001\). On the zero-anchor branch it satisfies
\(v_2(n+1)\ge1002\) and \(v_2(n+1)\) is even.

Let \(D\) be the final divisor for the anchor in the
[extended lifting certificate](extended-lifting.md).
For \(a=v_2(n-n_0)\ge14\) and an odd divisor \(\ell\) of \(D\),
one has \(\ell\mid m\). For a fixed odd residue \(c=m\bmod4\),
put \(m_0=\ell(c\ell\bmod4)\) and \(p=1+2^{a+2}\ell\).
If \(p\) is prime and \(p\equiv\pm1\pmod5\), both matrices
split over \(\mathbb F_p\), and their periods divide \(p-1\).
Since \(m,m_0\) agree modulo \(4\ell\), the recurrence gives
\[
 a_{n_0+2^a m}\equiv a_{n_0+2^a m_0}\pmod p.
\]

For \(0<\ell<2^{a+2}\), the witness is the congruence
\(b^{(p-1)/2}\equiv-1\pmod p\) with \(b=a_{n_0+2^a m_0}\bmod p\).
This equation certifies primality at the same time.
At every prime divisor \(q\) of \(p\), the order of \(b\)
has valuation \(a+2\) at 2. Thus \(q\equiv1\pmod{2^{a+2}}\),
and \(q\ge2^{a+2}+1>\sqrt p\) because \(\ell<2^{a+2}\).
It follows that \(p\) is prime and \(b\) is a nonresidue.

For \(n_0=-1\), the [exact 2-adic condition](local-geometry.md)
says that \(-2^{a-4}m/(720720/16)\) is a square in
\(\mathbb Q_2\). It gives \(a\) even and \(m\equiv3\pmod8\),
using \(720720/16\equiv5\pmod8\). Hence only \(c=3\) is needed
on this branch, while both \(c=1,3\) are checked on the other
two. Through depth 200 the verifier searches odd \(\ell<12000\)
dividing \(D\). For depths 201 through 1000 it replays the
[table of coefficients](dyadic-witnesses.tsv). To reconstruct an entry,
search odd divisors \(\ell<10^6\) of the corresponding \(D\) in
increasing order and take the first coefficient passing the congruence.
Each witness applies to every index with the specified depth and
multiplier residue.

**Limit of fixed coefficients.** For any finite set of positive
odd coefficients \(\ell\), there is an infinite arithmetic
progression of valuations \(a\) on which every integer
\(1+2^{a+2}\ell\) in that family is composite. In particular,
using the odd divisors of a fixed \(D\) leaves valuations
for which this family supplies no prime witness.

Fix \(a_0\ge14\) and put \(d_\ell=1+2^{a_0+2}\ell\).
Each \(d_\ell\) is odd, so 2 has a multiplicative order
modulo it. Choose a common positive multiple \(T\) of
these orders. For every \(a=a_0+kT\) with \(k>0\),
\(1+2^{a+2}\ell\) is divisible by \(d_\ell\) and strictly
larger than \(d_\ell\). For the zero-anchor branch, taking
\(a_0\) and \(T\) even restricts the progression to even
valuations. The same argument covers a finite set of
offsets of the exponent \(a+2\) by starting with \(a_0\)
large enough for every exponent to be positive.

## The odd part of the mixed residue period

Let \(j\ge3\) and \(p\mid C_j\). At the chosen
prime above \(p\), use the definitions of \(t,b,c\) above and
set \(\lambda=\eta^{2^a m}\). This phase is 1 for \(j<a\),
\(-1\) for \(j=a\), and a root of unity of order
\(2^{j+1-a}\) for \(j>a\). Then \(\beta^k=\lambda t^2\).
The square test
is governed by the quadratic character of
\[
 G_\lambda(t)=\frac{\lambda c t^4+\lambda^{-1}c^{-1}}{2\sqrt2}
      +b t^3-b^{-1}t.
\]
This quartic has an odd-multiplicity root over
\(\overline{\mathbb F}_p\). Otherwise it would be a square
\((u t^2+\mu t+\nu)^2\) over that field. Comparing the
cubic and linear coefficients gives \(\nu/u=-b^{-2}\).
The leading and constant coefficients then give
\((\lambda c)^{-2}=b^{-4}\), or \(\eta^{n_0+k}=\lambda c/b^2=\pm1\),
impossible because \(\eta\) has order \(2^{j+1}\) and \(n_0+k\)
is odd.
The nonzero constant coefficient shows that every root is
nonzero.

Fix an odd divisor \(D_0\) required to divide \(m\), and let
\(h\) be the odd part of the order of \(\alpha\) modulo \(p\).
The relation \(\beta=\eta\alpha^2\) shows that \(\beta\) has
the same odd order part. Fix an odd residue class of \(m\)
modulo a power of 2 large enough to determine both \(\lambda\)
and the 2-primary part of \(t\). As the remaining residue
of \(m\) varies subject to \(D_0\mid m\), the possible values
of \(t\) form a coset of a subgroup of size \(h/\gcd(h,D_0)\).

For any coset \(J\) of a subgroup of \(\mathbb F_p^\times\),
the classical multiplicative Weil bound gives
\[
 \left|\sum_{t\in J}\left(\frac{G_\lambda(t)}p\right)\right|\le4\sqrt p.
\]
Indeed, express the coset indicator as the average of the
characters trivial on the subgroup, multiplied by their
values at a representative. With \(\omega\) a character of
order \(p-1\), each complete sum over \(\mathbb F_p^\times\)
has summand \(\omega(t^i G_\lambda(t)^{(p-1)/2})\) for
\(0\le i<p-1\). At the odd-multiplicity nonzero root,
the multiplicity of this polynomial is nonzero modulo
\(p-1\), so the Weil bound for order \(p-1\) applies.
The polynomial has at most five distinct roots,
including a possible root at zero. If \(i>0\), the term at
zero vanishes. If \(i=0\), at most four roots occur and
removing the term at zero gives the bound \(3\sqrt p+1\).
Both bounds give the displayed estimate.

If \(h/\gcd(h,D_0)>4\sqrt p\), some \(m\) in each fixed
2-primary residue class gives \(a_n\) square modulo \(p\).
The stronger inequality \(h/\gcd(h,D_0)>4\sqrt p+4\)
ensures a nonzero square because \(G_\lambda\) has at most
four roots. Such a residue gives a square in \(\mathbb Q_p\)
by Hensel's lemma.

For a finite set of these primes, fix a common odd phase
modulo a sufficiently large power of 2. If
\(h_p/\gcd(h_p,D_0)\) are pairwise coprime and each local
coset admits a square, the Chinese remainder theorem on
\(m/D_0\) realizes the square residues simultaneously.
Shared factors of the reduced odd orders therefore matter
when individual cosets all admit squares.

The multiplicative estimate is due to [André Weil, *On Some Exponential Sums*](https://doi.org/10.1073/pnas.34.5.204).

## A simultaneous solution for the small boundary family

At \(a=4\) and \(n_0=-1\), the full family of primes dividing
\(\prod_{j=1}^4 L_{2^j}Q_{2^j}C_j\) admits simultaneous square
residues, even with any prescribed odd divisor of \(m\).
The primes are
\[
 3,7,13,17,47,577,2207,3361,665857,6202561.
\]
Let \(H\) be the least common multiple of \(45045\) and
the odd parts of \(p^2-1\) at the displayed primes.
The certificate checks both matrix periods at \(16\cdot32H\)
and verifies square residues at all ten primes for
\(m\equiv3\pmod{32}\), \(H\mid m\). The Chinese remainder
theorem permits any further odd divisibility condition.
The residue is zero at \(3,7,13,17\) and is a nonzero square
at each of the other six primes.
Also \(m\equiv3\pmod8\), which gives a square in \(\mathbb Q_2\)
on this branch by the exact 2-adic condition.

This tests the boundary family at a small valuation. The
unbounded classification now concerns valuations above
1000, and a uniform bound or a candidate-dependent witness
is still required there.

## Jacobi symbols at the companion boundary

Fix \(a\ge4\), \(d=2^a\), \(t=d/2\), and odd \(m\). Put
\(\delta=(-1)^{(m-1)/2}\). If the Pell matrix raised to
\(dm\) is the identity modulo \(L_d\), then
\[
 \left(\frac{a_{n_0+dm}}{L_d}\right)=
 \begin{cases}
 \delta(-1)^{a+1},&n_0=\pm3,\\
 1,&n_0=-1.
 \end{cases}
\]
If the Lucas matrix raised to \(dm\) is the identity modulo
\(Q_d\), then
\[
 \left(\frac{a_{n_0+dm}}{Q_d}\right)=1
 \qquad(n_0=3,-3,-1).
\]
The parentheses in these two displays are Jacobi symbols.

Modulo \(L_d\) one has \(\alpha^d=F_d\sqrt5/2\) and
\(\alpha^{2d}=-1\). Thus the Lucas term of \(a_{n_0+dm}\)
is \(\delta\,5F_dF_{n_0}/2\) and the assumed Pell term is
\(P_{n_0}\). In particular, for \(n_0=\pm3\) the two symbols
are \(\left(\frac{5(1\pm F_d)}{L_d}\right)\).
Since \(L_d\equiv7\pmod8\), a power of 2 in the numerator
has character \(+1\). The identities
\[
 F_d+1=F_{t-1}L_{t+1},\quad
 L_d+3=5F_{t-1}F_{t+1},\quad
 L_d-3=L_{t-1}L_{t+1}
\]
give
\[
 \left(\frac{1+F_d}{L_d}\right)
 =\left(\frac3{F_{t-1}^{\mathrm{odd}}}\right)
  \left(\frac{-3}{L_{t+1}^{\mathrm{odd}}}\right).
\]
Here the superscript denotes the odd part, and the formula
uses reciprocity with \(L_d\equiv3\pmod4\).
The second character is \(+1\) because \(t\equiv0\pmod8\),
\(L_{t+1}\equiv1\pmod3\), and its 2-adic valuation is 0 or 2.
For the first, \(t-1\equiv7,15\pmod{24}\) as \(a\) is even
or odd. The Fibonacci period modulo 24 divides 24.
The odd parts in the two cases are \(1,5\pmod{12}\), respectively.
Thus the first character is \((-1)^a\). Now \(L_d\equiv2\pmod5\)
gives \((5/L_d)=-1\), and the product of the two signed
symbols is \((45/L_d)=-1\) by \(5F_d^2\equiv-4\pmod{L_d}\).
This proves both signs for \(n_0=\pm3\).

For \(n_0=-1\), use \(z=\sqrt{-5}\) in \(J=\mathbb Q(z)\).
The element \(w=L_t+F_t z\) has norm \(2L_d\).
At every odd prime \(p\mid L_d\), exactly one prime above \(p\)
divides \(w\). Indeed \(L_t,F_t\) are coprime at odd primes
by their norm equation, which forces the splitting and uniqueness.
At that prime \(z=-L_t/F_t=5F_d/2\).
The Jacobi symbol for \(\delta=1\) is the product of the
quadratic norm characters of \(w\) for \(J(\sqrt{1+z})/J\)
over the odd places away from 3. The element \(1+z\) has norm 6,
so the only other places to consider lie above 2 and 3.
At 3 only the prime with \(z\equiv-1\) can have nontrivial
character, and \(w\equiv L_t-F_t\equiv2\pmod3\) there.
At 2 the unique prime has \(v_{\mathfrak p}(w)=1\).
The Lucas and Fibonacci period modulo 8 divides 12, so
\(w\bmod8\) depends only on the parity of \(a\).
Two such elements in the same class have a quotient
congruent to 1 modulo \(\mathfrak p^5\), hence a square
in \(J_{\mathfrak p}\). Thus the dyadic norm character is
constant in each parity class. Hilbert reciprocity reduces
the Jacobi symbol to the bases \(a=4,5\), where
\[
 \left(\frac{2+5F_{16}}{L_{16}}\right)
 =\left(\frac{2+5F_{32}}{L_{32}}\right)=1.
\]
The other sign has the same character since the product is
\((6/L_d)=1\), using \(L_d\equiv11\pmod{12}\) and \(L_d\equiv7\pmod8\).

Modulo \(Q_d\) one has \(\beta^d=\sqrt2 P_d\) and
\(\beta^{2d}=-1\), so the Pell term is \(\delta P_dQ_{n_0}\).
All primes dividing \(Q_d\) are \(1\bmod8\): they split
in \(\mathbb Q(\sqrt2)\) by the 2-part of the order of \(\beta\),
and the exact order there is \(4d\). For \(n_0=\pm3\),
the change of sign of \(L_{n_0}\) contributes a square class.
The identity \(4+7P_d=2P_d(2-P_d)^2\bmod Q_d\) follows from
\(2P_d^2=-1\bmod Q_d\). Its conjugate treats \(4-7P_d\).
Neither square factor vanishes, since \(Q_d\) is coprime to 3.
The symbol is \((P_d/Q_d)=1\), by \(P_d=2P_tQ_t\) and
\(Q_d=4P_t^2+1=2Q_t^2-1\). Reciprocity reduces the
two odd parts to \((1/P_t^{\mathrm{odd}})\) and
\((-1/Q_t)\), both \(+1\).

For \(n_0=-1\) use \(z'=\sqrt{-2}\) in \(J'=\mathbb Q(z')\)
and \(w'=Q_t+P_t z'\), of norm \(Q_d\).
At the unique prime above \(p\mid Q_d\) that divides \(w'\),
one has \(z'=2P_d\). The elements \(z'-2\) and \(-z'-2\)
both have norm 6. For either quadratic twist, the local
character of \(w'\) is trivial at 2 because \(w'\equiv1\pmod8\),
and trivial at 3 because \(Q_t\equiv1\) and \(P_t\equiv0\bmod3\).
Hilbert reciprocity gives both symbols \(+1\).

Thus in these companion tests a negative total symbol occurs
at the Lucas boundary for one class of \(m\bmod4\) on the
two nonzero anchors, subject to the specified Pell period.
The [unified verifier](verify_unified_structure.py) checks
the base Jacobi symbols for both companion factors.

## Exact zero-anchor exclusion through depth 2000

Replaying the 500 even depths \(1002\le j\le 2000\) against the
3230-digit forced divisor \(D\) from [extension](extension.md) via
\(p=1+2^{j+2}\ell\), \(m_0=\ell(3\ell\bmod4)\), and
\(b=a_{2^j m_0-1}\bmod p\) (recorded in
[dyadic-even-depths-2000.tsv](dyadic-even-depths-2000.tsv) and
[verify_zero_even_depths.py](verify_zero_even_depths.py)) checks
\(p\equiv\pm1\pmod5\) and \(b^{(p-1)/2}\equiv-1\pmod p\) at every row.
For every prime \(q\mid p\), the congruence gives
\(v_2(\operatorname{ord}_q(b))=j+2\), so \(q\ge 2^{j+2}+1>\sqrt p\),
proving primality of \(p\) and nonresiduosity of \(b\). Thus every odd
square index on \(n\equiv-1\pmod{720720}\) satisfies
\(v_2(n+1)\ge 2002\); combining with the final divisor \(D_*\) of
[verify_zero_branch_descent.py](verify_zero_branch_descent.py)
(\(v_2(D_*)=1002\), bit length \(1{,}439{,}126\)) forces
\(2^{1000}D_*\mid n+1\), hence \(n\ge 2^{1{,}440{,}125}-1>10^{433520}\).

## A sharp finite-panel obstruction

Let \(h_p\) be the common period of the Lucas and Pell transition
matrices modulo an odd prime \(p\).

**Theorem (Sharp Finite-Panel Obstruction).** *Fix an even integer
\(j\ge14\), any finite set \(S\) of odd primes satisfying
\(v_2(h_p)\le j+1\) for every \(p\in S\), any odd integer \(D_0\), and
any bound \(B\). There exist infinitely many positive integers \(n\) such
that:*
1. \(n+1=2^j m\) *with \(m\equiv3\pmod8\), \(720720\mid n+1\), and \(D_0\mid n+1\);*
2. \(n-2=3q\) *for a prime \(q\equiv-1\pmod5\) with \(v_3(n-2)=1\);*
3. *some prime \(R>B\) divides \(n+1\) to exact exponent \(1\); and*
4. \(a_n\in\mathbb Q_p^{\times2}\) *for every \(p\in S\cup\{2\}\), with a common local root realizing every locally tested tangent, Gaussian, rational, dual Lucas, and \(D_4\) norm condition at all primes of \(S\).*

*Proof.* Choose an odd integer \(H\) divisible by the product
\((720720/16)D_0\) and by the odd part of every \(h_p\) (\(p\in S\)),
and set \(A=2^j H\). For \(n=At-1\) with odd \(t\), the two
transition matrices raised to \(At\) reduce modulo \(p\in S\) to scalar
signs \(\delta_L,\delta_P\in\{\pm1\}\) (at \(p=3\) both signs are
\(+1\); at \(p=5\) the periods divide \(20\) and \(12\), so both signs
are \(+1\); for \(p>5\) away from \(5\), eigenvalues in each block are
negative inverses, leaving order at most \(2\)). When
\(\delta_P\ne\delta_L\), \(a_n\equiv\delta_P-\delta_L=\pm2\pmod p\):
a negative sign forces \(2\) to split (as inert \(2\) gives
\(v_2(p^2-1)=3\), killing both \(2\)-primary orders), and
\(\delta_P=-1\) forces \(2^{j+1}\mid\operatorname{ord}_{\mathbb F_p^\times}(\beta)\)
and hence \((-1/p)=1\), so \(\pm2\) is a nonzero square modulo \(p\).
When \(\delta_P=\delta_L=\delta\), set \(u=\delta\alpha^A\) and
\(v=\delta\beta^A\) inside the \(p\)-adic logarithm disk (where
\(e_5\le2\)). On odd \(t\), Binet interpolates \(a_{At-1}\) by a
\(\mathbb Q_p\)-analytic function vanishing at \(0\) with derivative
\[
 c_p = \delta\left(\sqrt5\log_p u - \frac{\log_p v}{\sqrt2}\right).
\]
Conjugating independently in the two quadratic fields proves
multiplicative independence of \(u,v\), so injectivity of \(\log_p\)
and Brumer's \(p\)-adic Baker theorem give \(c_p\ne0\). Selecting an open
\(p\)-adic residue class \(t\equiv c_p^{-1}p^{2N}\pmod{p^{2N+1}}\) for
large \(N\) (after multiplying \(H\) by a power of \(p\) if needed so
\(2N>v_p(c_p)\)) forces \(a_{At-1}\in\mathbb Q_p^{\times2}\) throughout
the class, and the Chinese remainder theorem provides a simultaneous root
to arbitrary finite precision on \(S\).

Choose a prime \(R>B\) outside \(S\) and prime divisors of \(2H\), and
combine the odd-prime congruences on \(t\) with \(t\equiv R\pmod{R^2}\)
and \(Ht\equiv3\pmod8\) (matching the exact \(2\)-adic square criterion).
Writing the intersection progression as \(t=t_0+Wb\), one verifies
\(\gcd((A/3)t_0-1,(A/3)W)=1\) (every prime dividing \(A/3\) makes
\(q\equiv-1\), and every other prime dividing \(W\)—including \(R\) and
the panel primes with \(t_0\equiv0\)—gives \(t_0\equiv0\)). Since
\(15\mid A/3\), Dirichlet's theorem supplies infinitely many primes
\(q=(A/3)t-1\equiv-1\pmod5\). The depth threshold \(j+1\) is sharp
because the witnesses above use \(v_2(h_p)=j+2\); furthermore, since
\(C_3=3361<2^{12}\) and \(C_{i+1}<C_i^2\) give \(C_i<2^{3\cdot2^{i-1}}\),
every layer \(i\) with \(3\cdot2^{i-1}\le j\) (layers \(3\) through
\(9\) at \(j=1002\)) satisfies \(v_2(h_p)\le j+1\) and is included
simultaneously. \(\square\)

## Fixed aggregate Artin obstructions on \(C_i\), \(L_{2^j}\), and \(Q_{2^j}\)

Over \(J=\mathbb Q(\sqrt{-5})\), put
\(w_i=2Q_{2^{i-1}}+F_{2^i}\sqrt{-5}\) (\(N_{J/\mathbb Q}(w_i)=C_i\)).
Doubling gives \(C_i-1=(L_{2^{i+1}}+1)+2(Q_{2^i}-1)\) whose terms
have dyadic valuations \(i+2\) and \(2i+1\), so \(v_2(C_i-1)=i+2\) for
all \(i\ge3\). Let \(B_4=\mathbb Q(\zeta_8,\beta^{1/4})\): it is
Galois of degree \(16\) unramified outside \(2\), and intersects the
dyadic cyclotomic tower precisely in \(\mathbb Q(\zeta_8)\) (as both
\(\sqrt2\) and \(\beta\) are nonsquare in \(\mathbb Q(\zeta_8)\) and
the next cyclotomic step adjoins \(\sqrt{\sqrt2\,\beta}\) rather than
\(\sqrt\beta\)). For any fixed finite abelian extension \(E/J\)
containing \(J(i,\sqrt\alpha)\), \(J(\sqrt2)\), and \(J(\zeta_5)\),
and any fixed \(N\ge i+3\) with \(i\) sufficiently large, the identity on
\(B_4\) and \(\zeta_{2^N}\mapsto\zeta_{2^N}^{C_i}\) glue via
\(J\cap B_4\mathbb Q(\zeta_{2^N})=\mathbb Q\) and Kronecker–Weber
with \(\operatorname{Art}_{E/J}((w_i))\) (since every prime of
\(C_i\) is \(1\pmod{2^u}\) on \(E\cap J\mathbb Q(\zeta_{2^\infty})\));
Chebotarev then produces infinitely many degree-\(1\) primes \(p\) of
\(J\) satisfying
\[
 \operatorname{Frob}_{\mathfrak p}(E/J)=\operatorname{Art}_{E/J}((w_i)),
 \qquad p\equiv C_i\pmod{2^N},
 \qquad \beta\in\mathbb F_p^{\times4},
\]
so \(\chi_\alpha(p)=-1\), \(v_2(p-1)=i+2\), and
\(v_2(\operatorname{ord}_p(\eta))=i+1\). Thus every fixed collection of
aggregate Artin symbols on \(C_i\) is compatible with the entire
contribution at depth \(i+2\).

The exact same gluing argument applies to both companion factors:
* **Lucas companion \(L_{2^j}\):** Using the odd part of
  \((L_{2^{j-1}}+F_{2^{j-1}}\sqrt{-5})\) over \(J\), for any fixed
  abelian \(E/J\) containing \(\zeta_5\) and \(\sqrt{1\pm\sqrt{-5}}\)
  and \(N\ge j+2\) with large \(j\), Chebotarev realizes its Artin
  symbol at degree-\(1\) primes \(p\equiv L_{2^j}\pmod{5\cdot2^N}\),
  giving \(p\equiv2\pmod5\), \(v_2(p+1)=j+1\), Lucas order depth
  \(j+2\), Pell order depth \(\le1\), and square shifted values
  \(1\pm\sqrt{-5}\).
* **Pell companion \(Q_{2^j}\):** Over \(J'=\mathbb Q(\sqrt{-2})\),
  using the moving Kummer extension \(\mathbb Q(\zeta_{2^N},\beta^{1/2^{j-1}})\)
  (\(N\ge 2j+1\), combining \(\zeta_{2^N}\mapsto\zeta_{2^N}^{Q_{2^j}}\)
  with negation of \(\beta^{1/2^{j-1}}\)) forces
  \(\beta^{(p-1)/2^{j-1}}\equiv-1\pmod p\) (Pell order depth \(j+2\),
  resolving the \(v_2(Q_{2^j}-1)=2j\) gap), while agreeing with
  \(\operatorname{Art}_{E'/J'}((w'))\) for \(w'=Q_{2^{j-1}}+P_{2^{j-1}}\sqrt{-2}\)
  on every fixed abelian \(E'/J'\) containing \(\zeta_5\) and
  \(\sqrt{-2\pm\sqrt{-2}}\), giving \(p\equiv2\pmod5\) and square
  Jacobi phases.

In all three families, actual divisors of \(C_i\), \(L_{2^j}\), or
\(Q_{2^j}\) retain additional arithmetic structure (such as full odd-part
orders) beyond any fixed aggregate Artin collection.

## Reproduction

Run `python3 verify_shifted_dyadic.py` and `python3 verify_zero_even_depths.py`
from this directory.
