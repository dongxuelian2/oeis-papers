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
the allowed depths are even, so \(t\) instead ranges over the
powers of 4 starting at 1. Each \(f\) is odd. The subgroup generated
by 2 or 4 therefore gives the entire orbit of \(t\) by a finite
calculation. For each prohibited \(j\), the verifier checks
that \(a_{(r+bjt)\bmod h}\) is a quadratic nonresidue
modulo \(p\) for every \(t\) in the orbit. In particular \(j=1\)
is excluded on all three branches.

Run `python3 verify_extended_lifting.py` from this directory to verify
the recurrence periods, forced divisors, dyadic witnesses, combined
interval, and odd-cofactor restrictions. The remaining global problem
concerns offsets above this interval in the surviving cofactor classes.
