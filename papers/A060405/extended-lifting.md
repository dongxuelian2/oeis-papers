# Square-index exclusion through \(10^{1200}\)

**Theorem.** For \(0\le n\le10^{1200}\), \(L_n+P_n\) is a square
exactly when \(n=3\), and \(L_3+P_3=9\).

**Proof.** The [four-anchor theorem](anchor-forcing.md) gives
\(n\equiv r\pmod{720720}\) with \(r\in\{3,-3,-2,-1\}\).
The [norm descent](norm-descent.md) excludes \(r=-2\) at every
nonnegative index.

Use the [composite-period propagation](period-and-gap.md) on the
three odd classes. Start from \(D=720720\) for \(r=3,-3\) and
from the [3230-digit divisor](extension.md) for \(r=-1\).
The test set consists of the 78,495 primes \(5<q<10^6\).
For each recurrence matrix modulo \(q\), the eigenvalues have
order dividing \(q-1\) in the split case. In the inert case
each eigenvalue \(\lambda\) satisfies \(\lambda^{q+1}=-1\)
because Frobenius swaps the two roots and the determinant is
\(-1\). Thus \(2(q+1)\) is a period in this case. Trial removal
of prime factors, with modular matrix exponentiation, gives
the matrix orders, and their least common multiple is a period
for \(a_n\bmod q\).

In each round, retain every relation with residual period
\(2\le h_q/\gcd(h_q,D)\le2000\), including residual periods
represented by a single prime. Each eliminated residue is excluded
by Euler's criterion or by projection to a prime-power component
of a certified relation. The verifier obtains these divisor lengths.

| Anchor | Starting digits | After round 1 | After round 2 | After round 3 |
|---:|---:|---:|---:|---:|
| \(3\) | 6 | 455 | 897 | 903 |
| \(-3\) | 6 | 451 | 901 | 904 |
| \(-1\) | 3230 | 3760 | 3777 | 3777 |

Write \(D_r\) for the final divisor. The verifier checks
\(v_2(D_r)=14\) for each odd anchor. The
[dyadic certificate](shifted-dyadic-descent.md#exclusion-of-every-offset-valuation-from-14-through-1000)
excludes every offset valuation from 14 through 1000.
On the \(-1\) branch the offset valuation is even.
Thus for any square index \(n\ne r\), the nonzero offset \(n-r\)
is divisible by
\[
 E_r=\operatorname{lcm}(D_r,2^{e_r}),\qquad
 e_3=e_{-3}=1001,\quad e_{-1}=1002.
\]
Every such offset is positive for \(n\ge0\): for negative anchors this
is immediate, and for \(r=3\) a negative offset would give
\(n\le3-E_3<0\). The verifier checks
\(\min_r(r+E_r-1)\ge10^{1200}\) by exact integer arithmetic.
In the stated interval only \(n=r=3\) is therefore possible, and
\(L_3+P_3=4+5=9\). \(\square\)

## An odd-cofactor restriction at all remaining depths

Write a nonzero candidate offset as
\(n-r=2^a D_r^{\mathrm{odd}}j\) with \(j>0\) odd and
\(D_r^{\mathrm{odd}}=D_r/2^{14}\). The following residue classes
of \(j\) are excluded for every allowed valuation \(a\).

| Anchor \(r\) | Witness prime \(p\) | Modulus \(f\) | Excluded \(j\bmod f\) |
|---:|---:|---:|:---|
| \(3\) | 193549 | 127 | \(1,2,4,8,16,32,64\) |
| \(-3\) | 297911 | 31 | \(1,2,4,8,16\) |
| \(-1\) | 196831 | 3 | \(1\) |

For the common period \(h\) at the witness prime, put
\(b=2^{e_r}D_r^{\mathrm{odd}}\bmod h\) and
\(f=h/\gcd(b,h)\). Since \(a\ge e_r\), the index modulo \(h\)
is \(r+bjt\) with \(t=2^{a-e_r}\bmod f\). On the zero anchor
the depths are even and \(t\) ranges over the powers of 4
starting at 1. Each \(f\) is odd. The subgroup generated
by 2 or 4 therefore gives the entire orbit of \(t\) by a finite
calculation. For each prohibited \(j\), the verifier checks
that \(a_{(r+bjt)\bmod h}\) is a quadratic nonresidue
modulo \(p\) for every \(t\) in the orbit. In particular \(j=1\)
is excluded on all three branches.

Run `python3 verify_extended_lifting.py` from this directory to verify
the recurrence periods, forced divisors, dyadic witnesses, combined
interval, and odd-cofactor restrictions. The remaining global problem
concerns offsets above this interval in the surviving cofactor classes.

## A deeper exclusion on the zero anchor

Every zero-anchor square index satisfies \(n>10^{433219}\).
To start the descent, put \(t=(n+1)/M\) with \(M=720720\).
Using the notation above, \(t=(E_{-1}/M)2^{a-1002}j\).
The verifier checks that \(E_{-1}/M\) has valuations \(6,4,3\)
at \(3,5,11\), and that its unit part at 3 is 2 modulo 3.
If \(3\nmid j\), the exact 3-adic condition in the
[local geometry](local-geometry.md#1-complete-local-analysis-at-the-six-base-primes)
requires \(j\equiv1\pmod3\), since \(a\) is even. The odd-cofactor
restriction excludes that residue. Evenness of \(v_3(t)\) then
gives \(9\mid j\). The exact 5-adic and 11-adic conditions
require \(v_5(t)\) odd and \(v_{11}(t)\) even, respectively,
so \(55\mid j\). Start with the strengthened divisor
\(D=495E_{-1}\) of \(n+1\).

For an odd test prime \(p\) with \(h_p\mid D\), write \(T\)
for the block recurrence matrix and put \(C=T^D-I\).
Let \(d\) be the minimum valuation of its entries at \(p\)
and \(e=v_p(a_{D-1})\). If \(e<2d\), then for every
positive integer \(k\),
\[
                         v_p(a_{Dk-1})=e+v_p(k).
\]
Indeed the initial state at \(-1\) has sum zero. The linear
term in \((I+C)^k\) contributes \(k a_{D-1}\), and term
number \(j\ge2\) has valuation at least
\(v_p(k)+jd-v_p(j)\ge v_p(k)+2d\).
Thus an odd \(e<2d\) forces \(p\mid k\) at a square index.

Process the 78,495 test primes in increasing order. Every prime
factor of the period \(h_p\) is less than \(p\), since \(h_p\) divides
\(\operatorname{lcm}(p-1,2(p+1))\) and \(p>5\). Hence the earlier
steps determine whether \(h_p\) divides the current divisor \(D\).
If it does, use the smaller shift \(H=h_p p^{v_p(D)}\) in the
valuation test. It divides \(D\) and has the same valuation as
\(D\) at \(p\). When the test succeeds for \(H\) and
\(n+1=Hk\), it forces \(v_p(n+1)>v_p(D)\), so \(D\) can
be multiplied by \(p\). The exact certificate lifts \(h_p\)
to \(h_p p^{b-1}\) modulo \(p^b\) by the binomial formula.
The first increasing pass forces 77,309 prime factors. Applying
the [composite-period propagation](period-and-gap.md#2-composite-period-constraint-propagation)
to the resulting divisor with residual periods at most 2,000
then multiplies it by \(113\cdot131\). These two factors supply
periods that activate a second increasing pass. Together the
steps force 77,345 additional prime factors counted with
multiplicity. The resulting divisor of \(n+1\) has 1,438,722
bits and exceeds \(10^{433090}+1\). Run
`python3 verify_extended_lifting.py --zero-branch` from this directory
to verify the result.

At this divisor, denoted by \(D_2\), the linear valuations are even at
all 78,330 primes where the linear term controls the class.
The [slope census](local-geometry.md#exact-slope-census-at-the-zero-anchor)
gives the complete homogeneous prime-power forcing rule in
this prime range. There are 132 remaining eligible periods
with residual size at most 2,000. A further composite-period
pass returns multiplier 1.

## Combining unit characters with residual periods

Write \(n+1=D_2t\). For a prime \(q\) whose common period
divides \(D_2\), suppose the linear valuation is even.
For a unit multiplier \(t\) at \(q\), the leading unit of \(a_{D_2t-1}\) is
\(c_qt\bmod q\), where \(c_q=u_q(a_{D_2-1})\).
The square condition requires \((c_qt/q)=1\). At a prime
\(p\) of residual period \(q\), the condition modulo \(p\)
also restricts \(t\bmod q\). Retain zero values of the
sequence in this residue test.

The certificate checks all 165 remaining periods and groups
those with prime residual period \(q\). Three intersections
force \(q\mid t\), as follows. The unit residue in the third
column survives every test modulo the primes of that residual
period. In each row its product with \(c_q\) is a nonresidue
modulo \(q\).

| \(q\) | \(c_q\) | Surviving unit residue of \(t\) |
|---:|---:|---:|
| 13 | 3 | 11 |
| 97 | 73 | 58 |
| 107 | 57 | 98 |

The same linear valuation formula requires \(v_q(t)\) even.
Consequently each of \(13^2,97^2,107^2\) divides \(t\).
An increasing pass from \(13^2\cdot97^2\cdot107^2D_2\)
then forces 20 more prime factors. The combined descent
forces 77,371 additional prime factors counted with
multiplicity. Its final divisor of \(n+1\) has 1,439,126 bits
and exceeds \(10^{433219}+1\). At the 145 remaining periods,
a repeat of the unit-character test returns multiplier 1.

## Exact saturation of the local prime panel

Let \(D_*\) be the final divisor. There are infinitely many
positive integers \(t\) coprime to every prime below \(10^6\)
such that \(a_{D_*t-1}\) is a nonzero square in every
\(\mathbb Q_p\) for \(p<10^6\). The gcd of the offsets \(D_*t\)
passing these local square tests is exactly \(D_*\).

For each of the 145 primes whose common period \(h_p\) fails
to divide \(D_*\), put \(f_p=h_p/\gcd(h_p,D_*)\). Let \(R\) be
the least common multiple of these residual periods. The
verifier gives a residue \(t_0\bmod R\) coprime to \(R\). At
every one of the 145 primes, \(a_{D_*t_0-1}\) is a nonzero
square modulo \(p\). This condition persists for all
\(t\equiv t_0\pmod R\).

For the other primes greater than 5, the interpolation on
the final progression has even linear valuation. At 19 and
307 the valuation of \(D_*\) is 4 and 2 respectively, so the
linear term controls both classes. If a linear prime divides
\(R\), the certificate checks the unit character at \(t_0\).
Otherwise either unit character can be realized by a choice
modulo that prime. The base prime formulas give unit classes
at 2 and 3 independently of \(R\). At 5, the checked residue
modulo \(R\) already satisfies the unit criterion on the
branch through zero.

The Chinese remainder theorem now gives a positive arithmetic
progression of unit multipliers passing all the tests. Its
modulus has prime factors below \(10^6\). For any further prime
\(q\), one may impose \(t\equiv1\pmod q\) by the same theorem.
Thus for each prime \(q\) there is an admitted multiplier
coprime to \(q\), giving the stated gcd.

## A large prime in the squarefree part of the zero-anchor offset

Every zero-anchor square index has a prime \(q>1{,}050{,}000\) with
\(v_q(n+1)\) odd. To obtain this restriction, keep the unit in the
valuation descent as well as its parity. If \(k=n+1\) and the
test at \(p\) succeeds with shift \(H\), the same binomial formula
gives
\[
 a_{k-1}\in\mathbb Q_p^{\times2}
 \quad\Longleftrightarrow\quad (a_{H-1}/H)k\in\mathbb Q_p^{\times2}.
\]
The leading term and the exact value have the same valuation and
the same unit modulo the odd prime \(p\).

At the final divisor, the linear term determines the local
square class at 78,330 primes, including primes where its
valuation is even. Let \(S\) be this set and let \(E\) be the
product of primes in \(S\) where \(k\) must have odd valuation. Write
\(k=E d y^2\) with positive squarefree \(d\) coprime to \(S\).
At each \(p\in S\), the Legendre symbols of the prime factors of
\(d\) must multiply to the product of the unit symbols of
\(a_{H-1}/H\) and \(E\). If all prime factors of \(d\) were
at most \(1{,}050{,}000\), this would give a binary linear system on the
3,804 eligible outside primes. The verifier reduces the first
3,806 equations and finds coefficient rank 3,804 and an inconsistent
row. This proves the claim for every zero-anchor square index,
independently of its size.


The same computation gives \(E\equiv29\pmod{120}\).
The base-prime conditions put even valuations at \(2,3,5\)
in \(k\). At 5 this uses \(5\mid t\), where
\(t=k/720720\), from the starting divisor. The unit of \(k\)
at 2 is 3 modulo 8 because \(-t\) is a 2-adic square
and the odd part of \(720720\) is 5 modulo 8.
The unit of \(720720\) at 3 is 1 modulo 3, and its
unit at 5 is 4 modulo 5. Hence the unit of \(k\) is
2 modulo 3 and a nonresidue modulo 5, by the exact local
conditions on \(t\). Substituting \(k=Edy^2\) into these
four unit characters gives \(d\equiv7\) or
\(103\pmod{120}\).
