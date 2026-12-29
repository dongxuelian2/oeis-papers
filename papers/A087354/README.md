# Square concatenations

Qichao Wang (Hebei University of Technology) and Daoyu Dong (University of Electronic Science and Technology of China)

## Length and least values

[Squares Made of Squares](minima.pdf) ([LaTeX](minima.tex)) proves that the decimal length of [A087354](https://oeis.org/A087354) lies between `n` and `floor((5n+118)/4)` for every positive index. Four quintic constructions increase the number of blocks by 16 while adding 20 digits. A cubic covers the short initial range after the table. Equality at the lower end occurs precisely at lengths represented in [A006716](https://oeis.org/A006716).

The paper gives an exact two-sided algorithm using `O(poly(n) 2.59^n)` bit operations and an exact enumeration of the [first 46 minima](b087354.txt). The first failure of the proposed bound of one extra digit occurs at `n = 29`. Both 29 and 32 require two extra digits in this range. In particular,

- `a(35) = 446252329956382407^2 = 199141141991499994991419114419113649`.
- `a(37) = 3382516696181918988^2 = 11441419199949444444491941814194944144`.
- `a(45) = 33378802322731625311713^2 = 1114144444499994144991414991991911144414994369`.
- `a(46) = 118803198376198481079479^2 = 14114199944414369411494491914191119149114911441`.

Each row in the paper specifies the root and every two-digit block start. The remaining digits are single blocks. For rows 1 through 37, [the interval verifier](verify_minima.cpp) checks minimality by testing all shorter feasible lengths and every competing prefix below the proposed bound. It uses integer-corrected square roots and unsigned 128-bit arithmetic.

```sh
g++ -O3 -std=c++17 -Wall -Wextra verify_minima.cpp -o /tmp/verify_minima
/tmp/verify_minima < b087354.txt
/tmp/verify_minima --find 29 30
```

The last command searches all 30-digit squares for a 29-block split. Its output `min=0` denotes an empty set. The fixed-width implementation covers `n <= L <= min(n+2,38)`. The general algorithm is in Section 2.

For rows 38 through 46, the [classification of A006716](../A006716/main.pdf) excludes length `n`. At length `L=n+1` one block has two digits. The [second verifier](verify_extra.cpp) covers the cases with single blocks at the left end by prefix intervals and those with single blocks at the right end by lifting square roots modulo powers of ten. Section 3 gives the coverage argument and independent counts of the lifted residues.

```sh
g++ -O3 -std=c++17 -Wall -Wextra verify_extra.cpp -o /tmp/verify_extra
/tmp/verify_extra < b087354.txt
/tmp/verify_extra --check 46 < b087354.txt
/tmp/verify_extra --find 48
```

Use `--check n` to verify a single row. The tabulated square supplies an inclusive bound on the candidates. The row 46 check returned the tabulated square after testing 50,911,361,584 candidates on the left and 16,019,670,254 on the right. The last command searches all 48-digit squares for 47 blocks.

Section 4 constructs a common prefix made of square blocks for any finite set of equal-width suffixes of width at least three that are 1 modulo 8 and ±1 modulo 5. Each completed word splits into square blocks. This gives arbitrarily long arithmetic progressions of such words with difference `10^h` for each `h >= 3`.

## Increasing square blocks

[Arbitrarily Long Increasing Chains of Squares](main.pdf) ([LaTeX](main.tex)) proves existence for every index of A087354, [A391022](https://oeis.org/A391022) and [A391189](https://oeis.org/A391189). The latter two impose strictly increasing blocks, with A391189 minimizing a bound on their roots.

For a positive square `X^2`, choose integers `u,v` giving `q = 2^u 5^v > 1` so that `1/sqrt(10) < X(q - 1/q)/2 < 1`. Such choices exist by density. For any sufficiently large integer `h`, the numbers `A = X 10^h/q` and `B = X 10^h q` are even integers. Put `Y = (B-A)/2` and `Z = (B+A)/2`. Then `Z^2 = X^2 10^(2h) + Y^2`, and `Y^2` has exactly `2h` digits. Taking larger `h` permits arbitrarily large appended blocks. The construction extends to bases with at least two distinct prime factors.

For example, `1 || 5625 = 125^2`, `4 || 9 = 7^2`, and `4 || 9 || 110327536974370914459228515625 = 7007876107421875^2`. Run `python verify.py` for the [rational identities and partition checks](verify.py), including the eight initial increasing-block examples.

## Suggested OEIS comments

- **A087354.** For every positive n, a(n) has at most floor((5n+118)/4) decimal digits. The first n for which a(n) has more than n + 1 digits is 29. See Wang and Dong, *Squares Made of Squares*, Theorems 1.1 and 3.1.
- **A391022 and A391189.** Each term exists. Every square prefix admits an arbitrarily large square block extending the concatenation to another square. Induction gives strictly increasing blocks of any prescribed count. See Wang and Dong, *Arbitrarily Long Increasing Chains of Squares*.

Compile each LaTeX source twice with `pdflatex -halt-on-error` for the numbered references.
