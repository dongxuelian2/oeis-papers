# Exact local geometry at the square anchors

Write \(a_n=L_n+P_n\), extended to integer indices, and \(M=720720\).
The four-anchor theorem restricts square indices to
\(n\equiv r\pmod M\), where \(r\in\{3,-3,-2,-1\}\).
This note determines the complete local square conditions on these
branches at the six primes dividing \(M\), and gives a limitation
theorem for arbitrary finite sets of local primes.

## 1. Complete local analysis at the six base primes

Let
\[
 T=\operatorname{diag}\left(
 \begin{pmatrix}0&1\\1&1\end{pmatrix},
 \begin{pmatrix}0&1\\1&2\end{pmatrix}\right),\quad
 s=(-1,2,1,0)^{\mathsf T},\quad \ell=(1,0,1,0).
\]
For \(t\ge1\) put \(b(t)=a_{Mt-1}=\ell T^{Mt}s\).
For a nonzero \(p\)-adic number \(z\), write
\(u_p(z)=z/p^{v_p(z)}\).

**Theorem 1.** For \(p=2,3,7,11,13\) and every positive integer \(t\),
\[
 v_p(b(t))=e_p+v_p(t),\qquad
 u_p(b(t))\equiv c_p u_p(t)\pmod{p^{j_p}},
\]
where the exact constants are as follows.

| \(p\) | \(v_p(T^M-I)\) (minimum entry valuation) | \(e_p\) | \(c_p\) | \(j_p\) |
|---:|---:|---:|---:|---:|
| 2 | 4 | 4 | 7 | 3 |
| 3 | 3 | 4 | 2 | 1 |
| 7 | 2 | 2 | 3 | 1 |
| 11 | 2 | 2 | 7 | 1 |
| 13 | 2 | 2 | 5 | 1 |

Hence \(b(t)\) is a square in \(\mathbb Q_2\) precisely when
\(-t\) is a square in \(\mathbb Q_2\). At each of the other
four primes in the table it is a square precisely when
\(v_p(t)\) is even and \(u_p(t)\) is a quadratic nonresidue
modulo \(p\).

**Proof.** The table is certified by modular matrix exponentiation
modulo \(p^{12}\); the companion script checks every entry.
Set \(C=T^M-I\), and let \(d_p=v_p(C)\) denote the minimum
valuation of its entries. Since \(\ell s=0\),
\[
 b(t)=t\,\ell Cs+\sum_{j=2}^{t}\binom tj\ell C^j s.
\]
Using \(j\binom tj=t\binom{t-1}{j-1}\), each term in the sum
has valuation at least \(v_p(t)+j d_p-v_p(j)\).
For each odd prime in the table, \(d_p\ge2\), and for \(j\ge2\)
one has \(j d_p-v_p(j)\ge2d_p\) (use
\(v_p(j)\le j-2\) for odd \(p\) and \(j\ge2\)).
Thus the valuation is at least \(v_p(t)+e_p+1\).
For \(p=2\), \(4j-v_2(j)\ge7\), so the valuation is at least
\(v_2(t)+e_2+3\). The linear term therefore determines the
displayed valuation and leading unit. All \(e_p\) are even,
and \(2,3,7,5\) are nonresidues modulo \(3,7,11,13\),
respectively. The usual local square criteria prove the result. QED.

## 2. Two simple 5-adic roots

**Theorem 2.** There is a unique \(\tau\in1+5\mathbb Z_5\) such that
the analytic interpolation of \(b(t)\) vanishes at \(\tau\).
For all positive integers \(t\) the following formulas hold:
\[
\begin{array}{c|c|c}
t\bmod5 & v_5(b(t)) & u_5(b(t))\bmod5\\ \hline
0 & 3+v_5(t) & 3u_5(t)\\
1 & 3+v_5(t-\tau) & 2u_5(t-\tau)\\
2,3,4 & 3 & 2t(t-1)
\end{array}
\]
In particular \(b(t)\) is a square in \(\mathbb Q_5\) if and only if
one of the following disjoint alternatives holds:
* \(t\equiv0\bmod5\), \(v_5(t)\) is odd, and \(u_5(t)\) is a
  quadratic nonresidue modulo 5;
* \(t\equiv1\bmod5\), \(v_5(t-\tau)\) is odd, and
  \(u_5(t-\tau)\) is a quadratic nonresidue modulo 5.

The second root has the certified approximation
\[
 \tau\equiv9500531834602826\pmod{5^{24}}.
\]

**Proof.** For \(C=T^M-I\) the script verifies
\(v_5(C)=1\), \(v_5(\ell Cs)=5\),
\(\ell C^2s\equiv500\bmod625\), and
\(\ell C^3s\equiv0\bmod625\).
Consider the restricted power series
\[
 F(t)=\frac1{125}\sum_{j\ge1}\binom tj\ell C^j s .
\]
For \(j\ge4\), all polynomial coefficients of the \(j\)-th
summand before division by 125 have valuation at least
\(j-v_5(j!)\ge4\), tending to infinity with \(j\).
The first three summands satisfy the verified stronger
congruences above; \(2!\) and \(3!\) are units modulo 5.
It follows that \(F\in\mathbb Z_5\langle t\rangle\) and
\[
 F(t)\equiv4\binom t2=2t(t-1)\pmod5
\]
as a power series, not merely as a function on residue classes.
The two roots modulo 5 are simple. Hensel's lemma gives exactly
two roots in \(\mathbb Z_5\): zero (since \(F(0)=0\)) and \(\tau\).
For \(t\equiv0\bmod5\), the divided difference \(F(t)/t\)
is congruent to \(-2\) modulo 5. For \(t\equiv1\bmod5\),
\((F(t)-F(\tau))/(t-\tau)\equiv2\bmod5\).
These statements follow by factoring each power-series monomial
difference; the divided differences converge since the coefficients
tend to zero. The valuation and unit formulas now follow from
\(b(t)=125F(t)\). Since 2 and 3 are nonresidues modulo 5,
the local square criteria give the stated alternatives.
The script lifts \(\tau\) one base-5 digit at a time by testing
the congruence \(b(t)\equiv0\bmod 5^{k+3}\) for precision \(5^k\).

The root \(\tau\) is not an ordinary integer. For \(t\ge1\),
\(a_{Mt-1}>0\). For \(t\le-1\), \(Mt-1\) is negative odd and
\(a_{Mt-1}=P_{1-Mt}-L_{1-Mt}>0\):
\(P_3>L_3\), \(P_4>L_4\), and the recurrences preserve this
strict inequality for all later indices. Only \(t=0\) is an
integer root. QED.

## 3. The other three anchors at the base primes

**Theorem 3.** For every integer \(t\), every
\(p\in\{2,3,5,7,11,13\}\), and \(r\in\{3,-3,-2\}\),
\(a_{r+Mt}\) is a nonzero square in \(\mathbb Q_p\).

Indeed \(T^M\equiv I\bmod p\) for the odd primes, and
\(T^M\equiv I\bmod16\) for \(p=2\).
Thus \(a_{r+Mt}\equiv a_r\bmod p\) for each odd prime and
modulo 16 at 2, also for negative \(t\) since \(T\) is
unimodular. The anchor values are 9,1,1. All are nonzero
square residues at the relevant prime, except 9 at \(p=3\).
In that exception the verified matrix depth 3 gives
\(a_{3+Mt}\equiv9\bmod27\), so its valuation is 2 and its
unit is 1 modulo 3. This proves the claim.

## 4. Finite-prime limitation theorem

The earlier obstruction to finite periodic congruence sieves
can be strengthened to allow arbitrarily high powers of any
fixed finite set of primes.

**Theorem 4.** Let \(S\) be any finite set of rational primes,
and \(r\in\{3,-3,-2,-1\}\). There are infinitely many
nonnegative integers \(n\equiv r\bmod M\) such that \(a_n\)
is a square in \(\mathbb Q_p\) for every \(p\in S\).
For \(r=-1,-2,-3\), this statement also holds with squares
replaced by \(k\)-th powers for any fixed integer \(k\ge2\).

**Proof.** Choose a positive multiple \(h\) of \(M\) such that
\(T^h\) is congruent to the identity modulo sufficiently high powers
of every prime in \(S\); this is possible because \(T\) is
invertible modulo all those powers. For the nonzero anchors,
\(a_{r+ht}\) can be kept in an arbitrarily small neighborhood of
\(a_r\) in every \(\mathbb Q_p\), for all integral \(t\).
The nonzero \(k\)-th powers form an open subgroup of
\(\mathbb Q_p^\times\) (for example by Hensel's lemma applied
near 1), and the relevant \(a_r\) is itself a \(k\)-th power.
This proves the statement for these anchors.

For the zero anchor, put
\(\alpha=(1+\sqrt5)/2,\ \beta=1+\sqrt2\) and \(c=1/(2\sqrt2)\).
At any \(p\in S\), choose an embedding of the biquadratic number
field into an algebraic closure of \(\mathbb Q_p\).
By increasing \(h\) by a common multiple if necessary, we may
assume \(\alpha^h,\beta^h\) lie in the disk where the \(p\)-adic
logarithm and exponential are inverse, and \(h\) is even.
The analytic interpolation
\[
 f_p(t)=\ell\exp(t\log(T^h))s\in\mathbb Q_p
\]
near \(t=0\) has \(f_p(0)=0\) and, by the Binet expressions,
\[
 f'_p(0)=\sqrt5\log(\alpha^h)
           -\frac1{\sqrt2}\log(\beta^h).
\]
The two logarithms are linearly independent over \(\mathbb Q\).
A rational relation would yield an integer relation, and applying
the exponential (or injectivity of the logarithm on its disk)
would give a multiplicative dependence of \(\alpha^h,\beta^h\).
Those units are multiplicatively independent: conjugating a
relation in the biquadratic number field by the automorphism
inverting \(\alpha^h\) and fixing \(\beta^h\) forces the first
exponent, and then the second, to be zero.
The Baker–Brumer theorem [1] extends the logarithmic linear
independence from \(\mathbb Q\) to algebraic coefficients.
Consequently \(C_p=f'_p(0)\ne0\).

For all sufficiently small nonzero \(t\) in \(\mathbb Q_p\),
\(f_p(t)/(C_pt)\) lies in the open subgroup of \(k\)-th powers,
because it converges to 1. Choose
\(t_p=C_p^{-1}p^{kN_p}\) with \(N_p\) sufficiently large.
Then \(f_p(t_p)\) is a nonzero \(k\)-th power.
By continuity there is an open neighborhood of \(t_p\) contained
in \(\mathbb Z_p\) on which the same holds. This neighborhood
contains an entire residue class of ordinary integers modulo a
power of \(p\). The Chinese remainder theorem combines these
classes for the primes in \(S\) into one integer arithmetic
progression. Taking its arbitrarily large positive members \(t\)
gives the required indices \(n=-1+ht\). For integral \(t\),
the analytic interpolation agrees with the matrix recurrence.
QED.

The theorem gives arbitrarily large indices satisfying every
local square condition in each fixed finite prime set. For
a congruence-based global classification, the obstructing prime
must depend on the candidate index.

## 5. Uniform interpolation bounds

Let \(h\) be a common period of \(A,B\) modulo \(p\) for
\(p\ge5\), or modulo \(p^4\) for any prime \(p\).
For an integer \(r\), let \(f_r(t)\) interpolate \(a_{r+ht}\).
A scalar multiple of \(f_r\) has integral coefficients with
nonzero reduction of degree at most three. In particular,
\(f_r\) has at most three distinct zeros in \(\mathbb Z_p\).

In a completion of \(K=\mathbb Q(\sqrt2,\sqrt5)\), Binet's
formula gives \(f_r(t)=\sum_{i=1}^4 c_i\exp(\lambda_i t)\),
where \(\lambda_i=\log(\gamma_i^h)\) and \(\gamma_i\) runs
through \(\alpha,-\alpha^{-1},\beta,-\beta^{-1}\).
A matrix congruence to the identity modulo \(p^s\) puts
its eigenvalues in \(1+p^s\mathcal O_K\) at the chosen place:
the eigenvalues of the difference divided by \(p^s\)
are integral by its characteristic polynomial. The four
logarithms are distinct by injectivity on the indicated disks
and by the distinct real absolute values of the \(\gamma_i\).
Local Galois invariance gives coefficients in \(\mathbb Q_p\).

Write \(\mu_j=\sum_i c_i\lambda_i^j\), let
\(d=\min_i v_p(\lambda_i)\), and set
\(w=\min_{0\le j\le3}v_p(\mu_j/j!)\). The Vandermonde
determinant gives finite \(w\). The moments satisfy the
recurrence with characteristic roots \(\lambda_i\), whose
coefficient at lag \(i\) has valuation at least \(id\).
Induction gives \(v_p(\mu_j)\ge w+(j-3)d\) for \(j\ge4\).
For \(p\ge5\), one has \(d\ge1\),
\(v_p(4!)=0\), and \(v_p(j!)\le(j-1)/4<j-3\) for \(j\ge5\).
Under the deeper period condition, \(d\ge4\) and
\(v_p(j!)\le j-1<4(j-3)\) for \(j\ge4\).
Thus \(p^{-w}f_r\) has the stated reduction, and Strassmann's
theorem gives the root bound.

### Cubic reductions on odd residue classes

Assume \(p>5\) and \(r\) is odd. Set \(a=\log(\alpha^h)\),
\(b=\log(\beta^h)\), and \(d=\min(v_p(a),v_p(b))\).
A cubic reduction in the normalization above requires
\(p\mid L_r\) and \(p\mid P_r\). In that case it occurs
exactly when the first three Taylor coefficients have
valuation at least \(3d\).

For this assertion, the coefficients in degrees zero through
three are
\[
 L_r+P_r,qquad
 \mu_1=\sqrt5 F_r a+\frac{Q_r}{\sqrt2}b,qquad
 \frac{L_ra^2+P_rb^2}{2},\qquad
 \frac{\sqrt5 F_ra^3+(Q_r/\sqrt2)b^3}{6}.
\]
Higher coefficients have valuation greater than \(3d\),
using \(jd-v_p(j!)>3d\) for \(j\ge4\).
When \(p\nmid L_r+P_r\), the reduction is constant.
Otherwise \(P_r\equiv-L_r\pmod p\). If \(L_r\) is a unit
and the logarithm valuations differ, the quadratic coefficient
has valuation \(2d\). If the logarithm valuations agree,
either \(v_p(\mu_1)=d\) or the leading terms cancel.
In the latter case \(F_r,Q_r\) are units: simultaneous
vanishing would give \(L_r^2\equiv-4\equiv1/2\pmod p\),
using \(5F_r^2=L_r^2+4\) and \(Q_r^2=2P_r^2-1\).
Cancellation gives \((b/a)^2\equiv10F_r^2/Q_r^2\).
Therefore the quadratic coefficient divided by \(a^2\)
reduces to \(-9L_r/(2Q_r^2)\), a unit.

When \(L_r,P_r\) both vanish modulo \(p\), the same norm
identities make \(F_r,Q_r\) units. A cubic reduction then
requires equal logarithm valuations and cancellation in
\(\mu_1\), since all other cases give \(v_p(\mu_1)=d\).
After cancellation \((b/a)^2\equiv-8\pmod p\), and the
cubic coefficient divided by \(a^3\) reduces to
\(9\sqrt5 F_r/6\), a unit. Its valuation is \(3d\), so
the degree is cubic exactly under the stated test on the
lower coefficients.

For a finite census, \(p\mid L_r,P_r\) implies \((5/p)=1\)
and \(p\equiv1\pmod4\) by the two norm identities. The
cubic cancellation condition \((b/a)^2\equiv -8\pmod p\)
can then be tested using
\[
 a\equiv\sqrt5 F_h/2,\qquad b\equiv\sqrt2 P_h
       \pmod{p^{d+1}}.
\]
These congruences follow by expanding the Binet differences
in \(e^a,e^{-a}\) and \(e^b,e^{-b}\) at the even period \(h\).
Consequently a cubic reduction requires both \(F_h/p^d\)
and \(P_h/p^d\) to be units and
\[
 (P_h/p^d)^2+5(F_h/p^d)^2\equiv0\pmod p.
\]
The [reduction certificate](verify_quadratic_geometry.py)
excludes this congruence at every eligible prime
\(5<p<10^6\) using their exact common periods. For any
multiple of the common period, the Taylor coefficients
in degree \(j\) scale by the multiplier to the power \(j\),
so a reduction of degree at most two retains that bound.
Thus for every odd \(r\) and every such prime, each common-period
interpolation has at most two zeros in \(\mathbb Z_p\).

### Exact slope census at the zero anchor

In the notation above, put \(e=v_p(\sqrt5 a-b/\sqrt2)\).
The [(0,0) phase formula](coupled-norm-descent.md#13-exact-local-square-classes-at-the-zero-anchor-phases)
gives the two cases of the common-period interpolation. The
case \(e<2d\) has a linear reduction after division by
\(p^e\). For \(e\ge2d\),
\[
 f_{-1}(t)=p^{2d}t(t-\tau)U(t),
 \qquad v_p(\tau)=e-2d,
\]
where \(U\) has constant unit character \((10/p)\).
Here \(\tau\) is expressed in the variable \(t\) with
index \(ht-1\).

The case \(e>2d\) and \((10/p)=-1\) gives the divisibility
condition \(p^{e-2d}\mid t\) at a square index: below that
valuation, \(t(t-\tau)\) has the square class of \(t^2\).
The [quadratic certificate](verify_quadratic_geometry.py)
finds precisely two primes with \(e\ge2d\) for the exact
common periods at \(5<p<10^6\). They are \(19,307\), both
with \(e=2d=2\). The certificate obtains the linear coefficient
from \((f_{-1}(1)-f_{-1}(-1))/2\) modulo \(p^{2d+1}\).
The sum of the terms in odd degrees at least three vanishes
at that precision. It also checks the two second roots
through 12 \(p\)-adic digits and pairs their reductions
with the unit characters.

### Density of square multipliers

For \(p>5\) and the common-period interpolation at the zero
anchor, let \(\delta_p\) be the natural density of positive
integers \(t\) with \(f_{-1}(t)\) square in \(\mathbb Q_p\).
In the linear case \(e<2d\),
\[
 \delta_p=
 \begin{cases}
 p/(2(p+1)),& e\equiv0\pmod2,\\
 1/(2(p+1)),& e\equiv1\pmod2.
 \end{cases}
\]
In the quadratic case put \(s=v_p(\tau)\) and
\(\chi=(10/p)\). Then
\[
 \delta_p=\mathbf1_{\chi=1}(1-p^{-s})
       +p^{-s}\left(\frac{p-2-\chi}{2p}+\frac{1}{p(p+1)}\right).
\]

For the linear formula, each admitted valuation \(j\) has
measure \((p-1)/(2p^{j+1})\), and the admissible parities satisfy
\(j\equiv e\pmod2\). For the quadratic formula, the multipliers
with \(v_p(t)<s\) have square class determined by \(\chi\).
On \(p^s\mathbb Z_p\), write \(t=p^s z\) and
\(u=\tau/p^s\). The unit classes away from \(z=0,u\bmod p\)
contribute \((p-2-\chi)/(2p)\) in the variable \(z\).
Indeed, the quadratic character sum of \(z(z-u)\) is \(-1\):
the equation \(y^2=z(z-u)\) is equivalent to
\((2z-u-2y)(2z-u+2y)=u^2\), with \(p-1\) solutions over
\(\mathbb F_p\). Near each root the other factor is a unit,
so the positive even valuations contribute
\(1/(2p(p+1))\). The residue neighborhoods of the finitely
many roots have measures tending to zero, so the same
formulas give natural densities. For a finite set of
primes greater than 5 and a common period at all of them,
the Chinese remainder theorem gives the product of these
densities.

The least possible \(v_p(t)\) among square multipliers is
\(e\bmod2\) in the linear case. In the quadratic case it is
\(s\) when \(\chi=-1\), and zero when \(\chi=1\). In fact
the unit classes off the two roots contribute positive measure
after extracting \(p^s\). This gives the optimal power of \(p\)
forced by all its prime-power conditions on a common-period
progression.

For a period multiplied by an integer of valuation \(v\),
the depths become \(d+v\) and \(e+v\). The slope census has
\(e\le2d\) at every prime in its range, so every quadratic case
on a multiple of an exact period has \(s=0\). Throughout this
prime range, the homogeneous zero-anchor progression advances
by a power of \(p\) exactly in the linear case with odd slope
valuation.

## Verification

Run:

    python3 verify_local_geometry.py

The certificate checks the matrix constants, the 24-digit 5-adic
root, and the valuation and unit formulas on 569 sample indices.
Run `python3 verify_quadratic_geometry.py` to replay the reduction
census and the two quadratic root lifts.

## Reference

[1] A. Brumer, On the units of algebraic number fields,
Mathematika 14 (1967), 121–124.
For a modern statement see S. Dasgupta, Ranks of matrices of
logarithms of algebraic numbers I, Essential Number Theory 2
(2023), Theorem 1.2. https://msp.org/ent/2023/2-1/ent-v2-n1-p05-p.pdf
