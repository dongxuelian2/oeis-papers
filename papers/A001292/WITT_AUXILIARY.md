# A Witt auxiliary polynomial and a four-term square family

Complement to [Effective finiteness](effective_finiteness.pdf). The question here is whether a shorter description of a *single* candidate can exclude all integer powers. The four-term family below shows exactly which information a proposed test loses. The proof of effective finiteness uses the separated decimal-width transitions independently.

## 1. A test case for compression

For any positive even integer $b$, put $t=10^{b/2}$ and $x=t^2$. Set

$$
P(X)=X^{128}-2(t-1)X^{64}+X+1-2t.
$$

This monic polynomial has four terms, two gaps of lengths 64 and 63 between successive exponents, and coefficient maximum $2\sqrt{x}-1$. Its constant term is negative and congruent to 2 modulo 3. It is squarefree over the rationals, since its reduction modulo 2 has the same degree and derivative 1. Yet

$$
P(X)=(X^{64}-t+1)^2+(X-x),
\qquad P(x)=(x^{64}-t+1)^2.
$$

The coefficients depend on the evaluation point. A claim excluding square values from these properties alone would fail for every even $b$. The same identity works with 64 replaced by any integer $n\ge 2$ and 128 by $2n$.

A second way to see the loss is to start with any integer polynomial $F$ of degree $D\ge 2$ with $F(x)\ne0$. Among $F(X)+c(X-x)$ for $c=0,\ldots,D$, at least one is squarefree. A repeated root $r$ must satisfy

$$
(r-x)F'(r)-F(r)=0,\qquad c=-F'(r).
$$

The first equation has degree $D$. Hence at most $D$ choices fail, while all choices preserve the integer value. This observation applies equally to the base-$x$ expansion of an arbitrary integer.

## 2. A nonvanishing lemma in characteristic p

Fix a squarefree $P\in\mathbb Z[X]$ of degree $D\ge 2$, an integer $x$ with $P(x)\ne0$, and a real $0<\alpha<1$. For each sufficiently large prime $p$, use the same letters for reduction modulo $p$. We require preservation of the degree, squarefreeness and $P(x)\ne0$. Define

$$
A(X)=\frac{P(X^p)-P(X)^p}{p}\pmod p,\qquad
P_1=A+P'(X)^p X_1.
$$

The division takes place over the integers, before reduction. The formula for $P_1$ follows from the second ghost component $X^p+pX_1$ of length-two Witt vectors. Give $X,X_1$ weights $1,p$. For an integer $n$, its two coordinates are $n\bmod p$ and $(n-n^p)/p\bmod p$.

**Lemma.** Put $a=\lceil\alpha p\rceil$. For each $x_1\in\mathbb F_p$ there exists $Q=g_0(X)+g_1(X)X_1$ over $\mathbb F_p$ satisfying

$$
Q\in(P^a,P_1),\qquad Q(x,x_1)\ne0,\qquad
\deg_w Q\le \left\lfloor\frac{D(a+D)+p}{2}\right\rfloor .
$$

**Proof.** For $\alpha D\le1$ take $Q=P^a$. Otherwise write $m=a+D$ and $N=\lfloor(Dm+p)/2\rfloor$. For sufficiently large $p$ we have $m<p$ and $p\le N<Dm$. Solve

$$
g_0P'^p\equiv g_1 A\pmod {P^m},
\qquad \deg g_0\le N,\quad \deg g_1\le N-p.
$$

There are $2N-p+2>Dm$ unknown coefficients and at most $Dm$ linear constraints. In a nonzero solution $g_1\ne0$, since $P'$ is invertible modulo $P^m$. This invertibility also gives $Q\in(P^m,P_1)$. Cancel all common factors $X-x$ of $g_0,g_1$, which are units modulo $P^m$.

Use the derivation $\partial=\partial_X-X^{p-1}\partial_{X_1}$. Differentiating over the integers before reduction gives

$$
A'=X^{p-1}P'^p-P^{p-1}P',\qquad
\partial P_1=-P^{p-1}P'.
$$

Thus $\partial$ sends $(P^j,P_1)$ into $(P^{j-1},P_1)$ for $1\le j\le m$. Form

$$
B=g_1\partial Q-g_1'Q
  =g_0'g_1-g_0g_1'-X^{p-1}g_1^2.
$$

This polynomial lies in $(P^{m-1},P_1)\cap\mathbb F_p[X]=(P^{m-1})$, by substituting $X_1=-A/P'^p$ modulo $P^{m-1}$. It is nonzero. Otherwise $(g_0/g_1)'=X^{p-1}$, whereas the coefficient of $X^{p-1}$ in the Laurent derivative of any rational function at zero is zero in characteristic $p$. The degree bound gives

$$
\deg B\le 2N-p-1\le Dm-1,\qquad
B=P^{m-1}R,\qquad \deg R\le D-1.
$$

Consequently $\operatorname{ord}_x B\le D-1$. If $\partial^j Q(x,x_1)=0$ for $0\le j\le D$, the product rule would force $B^{(j)}(x)=0$ for every $j<D$. This contradicts the order bound since $p>D$. Select a nonvanishing derivative. It remains linear in $X_1$, has weighted degree at most $N$, and belongs to $(P^a,P_1)$. This proves the lemma.

## 3. What the local divisibility gives

For $D=128$ and $\alpha=9/16$ the bound is strictly below $37p$ for sufficiently large $p$. Take the integer Witt coordinates of $x$ for the target. On the Witt equation $P(X)=U^2Z$, the identities in the two slots are

$$
P(X_0)=U_0^2Z_0,\qquad
P_1(X_0,X_1)=2U_0^p Z_0^p U_1+U_0^{2p}Z_1 .
$$

Hence the image of $Q$ in the coordinate ring is divisible by $U_0^p$, since $2a\ge p$. The same reasoning extends to an extra variable $W$ and the equation $WP(X)=U^2Z$. The product rule gives

$$
W_0^p P_1=2U_0^p Z_0^p U_1+U_0^{2p}Z_1-P(X_0)^p W_1.
$$

After multiplication by $W_0^p$ the last term is divisible by $U_0^p$ as well. Thus $W_0^{2p}Q$ has this divisibility on the extended equation, with its target value preserved at $W=1$.

There are also elementary integer auxiliary points. Given $P(x)=u^2 z$ and a prime $\ell\nmid u$, take $x',u',v$ congruent to $x,u,u^{-2}$ modulo $\ell^2$. Put $w'=u'^2v$ and $z'=vP(x')$. Then $w'P(x')=u'^2z'$ and $(x',u',w',z')$ is congruent to $(x,u,1,z)$ modulo $\ell^2$.

All of these assertions apply to the family in Section 1 with $u=x^{64}-t+1$ and $z=1$. In particular $u>x^{42}$ and $x^{36}<u$. Divisibility in the Witt coordinate ring and the displayed size comparison coexist with exact squares. A global exclusion requires further hypotheses. The single-target obstruction in [Vojta's conjecture and strong Bombieri–Lang, Theorem 3.1 and Lemma 5.4](https://mathcommunity.github.io/oai-math-revised/papers/Vojtas-conjecture-and-strong-Bombieri-Lang-December-11-2026/paper.pdf) imposes quantitative conditions on heights, simultaneous simulation and jets. The calculations here concern a weaker proposed test.

## 4. Information retained by the rotation problem

Write $D(n)$ for the length of the word from 1 through $n$, $H=D(m)$ and $s=D(k)$. For an internal width transition at $w$, its exponent and coefficient satisfy

$$
t_w\equiv s-D(10^w-1)\pmod H,\qquad
A_{t_w}=f_{w+1}(10^w)-f_w(10^w),
\qquad f_w(u)=\frac{u(10^w-1)+1}{(10^w-1)^2}.
$$

Here $0<t_w<H$. The residue zero belongs to the cut. The successive unrotated positions differ by $9w10^{w-1}$. These relations couple coefficients and positions at every width. Section 2 of the [finiteness proof](effective_finiteness.pdf) uses them to rule out a uniformly short power sum at large endpoints. The square family in Section 1 tests the compressed polynomial criterion. The open question for A001292 concerns exact words with all of the width and seam constraints.

### An exact restriction at every run

Let $u,\ldots,v$ be consecutive $w$-digit blocks inside an actual word $R=R_{m,k}$. Let $q$ be the number of digits after this run, $S$ the integer in that suffix (zero for an empty suffix), $g=w(v-u+1)$ and $c=10^w-1$. Telescoping the run gives

$$
c^2R\equiv B\pmod{10^{q+g}},\qquad
B=c^2S-10^q((v+1)c+1).
$$

**Claim.** For every integer $e\ge2$, the rational number $B/c^2$ lies outside $\mathbb Q^e$. In particular, if $R=y^e$ and integers $h,j$ with $h\ne0$ satisfy $hy\equiv j\pmod{10^{q+g}}$, then

$$
\max(|h|,|j|)^e>\tfrac12 10^{g-2w}.
$$

**Proof.** Since $B\equiv-10^q\pmod c$, the fraction is reduced. For even $e$, the congruence $B\equiv2\pmod3$ excludes a square numerator. For odd $e$, take a prime $r\mid e$. An $r$-th power denominator would force $c=z^r$ for a positive integer $z$. Then $z$ is odd and at least 3. The odd integer

$$
M=\frac{z^r+1}{z+1}
$$

divides $10^w$ and is at least $z^2-z+1\ge7$, so $5\mid M$. From $z^r\equiv-1\pmod 5$ and $\gcd(r,4)=1$ we get $z\equiv-1\pmod5$. Lifting the exponent at 5 gives $v_5(M)=v_5(r)\le1$, contradicting $M\ge7$ since its sole possible prime divisor is 5.

Finally $c^2j^e-Bh^e$ is a nonzero multiple of $10^{q+g}$. The bounds $c^2<10^{2w}$ and $|B|<10^{q+2w}$ give the claimed estimate. This controls a rational approximation to the root at a specified run. The lower bound depends on the run length $g$.
