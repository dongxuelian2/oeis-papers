# A006716 and A027675 · Decimal squares with digits 1, 4, 9

[Paper](main.pdf) · [LaTeX](main.tex) · [A006716](https://oeis.org/A006716) · [A027675](https://oeis.org/A027675)

The [supplement](weight.pdf) ([LaTeX](weight.tex)) bounds the length by `min(67r^2/63+25r/12, 999r^2/1000+6r)`. Its Theorem 5.1 classifies roots through weight 27, hence all squares through 54 digits. The list still consists of the 17 roots in A027675. Theorem 4.1 bounds the length linearly in the sum of the periods for a fixed number of pieces under a condition on base-ten Wieferich primes. The verified list contains 606 periods, including 1 through 376 and 230 further periods up to 896.

[Theorem 6.1](weight.pdf#page=7) bounds the count of admissible roots through `X` by `O_epsilon(X^((3/4) log_10 3 + epsilon))` for every positive `epsilon`. The proof in [counting.tex](counting.tex) treats triples of roots with a common suffix. [Theorem 7.1](weight.pdf#page=9) in [shared-periods.tex](shared-periods.tex) replaces the restriction on individual periods by one on pairwise gcds, allowing arbitrarily large pairwise coprime periods. Finiteness for unrestricted words remains open.

## Supplement checks

Use Python 3 with [python-flint](https://pypi.org/project/python-flint/) for the last calculation. The first three use the standard library.

```sh
python3 checks/ledger.py
python3 checks/carry_fourier.py
python3 checks/rotation.py
python3 checks/periods.py
```

[The recorded searches](records/) cover weights 24, 26 and 27. The ledger check compares all six branches to the roots, histogram totals and the original weight-24 counts. To repeat the weight-27 enumeration with a C++17 compiler supporting unsigned 128-bit integers and OpenMP, use

```sh
work=$(mktemp -d)
g++ -std=c++17 -O3 -march=native -fopenmp -DLO=18 -DSHARD checks/sparse.cpp -o "$work/sparse"
OMP_NUM_THREADS=6 "$work/sparse" 398217 > "$work/sparse27.txt" 2> "$work/sparse27.progress"
python3 checks/ledger.py "$work/sparse27.txt"
```

The run needs several GB of memory. For 64-bit MinGW GCC the tested extra flags are `-mprefer-vector-width=128 -mstackrealign -mincoming-stack-boundary=4`. For weight 26 use `-DLO=17` and the corresponding output names. For weight 24 use `-DHI=8 -DLO=16 -DOVERLAP=4`. The original weight-26 patch targets the separate verifier below.

## Main paper

If a square uses only the digits 1, 4 and 9, and its positive root has $r$ nonzero digits, then the square has at most $(9r^2+10r)/8$ digits. The carrying argument also bounds the length of every root prefix of weight $j$ by $(9j^2+10j)/8+1$.

Theorem 2.3 classifies all such roots of weight at most 24, allowing zeros in arbitrary positions. The 17 roots are exactly the ones listed in A027675. This covers all squares of up to 48 decimal digits. Finiteness at unrestricted weight remains open. The related [square-block paper](../A087354/minima.pdf) identifies these lengths with the indices where A087354 attains the smallest possible digit count.

Theorem 3.1 gives the asymptotic count of words passing the square test modulo $10^n m$ for $m$ coprime to 10 with $\log m\log\log(3m)=o(n)$. Proposition 4.1 gives an elementary descent excluding every repetition of a single positive square block beyond the first copy.

Theorem 5.1 proves finiteness for any fixed number of periodic pieces with individual periods up to 376. Theorem 5.4 allows arbitrary periods at the two ends. If their periods are sublinear in the length $n$, the pieces together occupy at most $n/2+o(n)$ positions. These two theorems use the [effective Subspace Theorem](https://github.com/lsernau/abc-lean/blob/6b1a33c1a32933e35fb9584b09ac00f74f4eea16/src/Theorems/Subspace.lean). Proposition 5.5 gives an elementary bound for a periodic piece in the root starting $a$ positions from the right. Its length is at most $a+3d+2$ for period $d\le376$.

## Exact enumeration

Build [verify_sparse.cpp](verify_sparse.cpp) with a C++17 compiler supporting unsigned 128-bit integers and the Boost.Multiprecision headers.

```sh
g++ -O3 -std=c++17 -Wall -Wextra verify_sparse.cpp -o verify_sparse
./verify_sparse 0
./verify_sparse
```

The first run counts leading prefixes and their gaps. The second builds a table from 255,029 high prefixes, with 18,599,623 pairs after extending by four digits. It joins this table to 1,618,703,300 low prefixes ending at the sixteenth nonzero digit. Of the 301,225,961,681 pairs passing the two-digit test, 65,864,461 reach the full test after nine digits. Shorter roots are checked on the low recursion itself.

The full run can be divided by units digit. Use `./verify_sparse 1`, then repeat with `2`, `3`, `7`, `8` and `9`. Each branch prints its checkpoints and roots and compares them with the corresponding subset in Theorem 2.3.

## Checking the periods

For [verify_periods.py](verify_periods.py) use Python 3.9 or newer with PARI/GP on the path. The data come from the [Cunningham Project](https://homes.cerias.purdue.edu/~ssw/cun/), including two entries from [Appendix A](https://homes.cerias.purdue.edu/~ssw/cun/appa1126a.txt) recorded in the script.

```sh
curl -fLO https://homes.cerias.purdue.edu/~ssw/cun/pmain1126a.txt
python3 verify_periods.py pmain1126a.txt
```

The verifier reconstructs $\Phi_k(10)$ for every $2\le k\le376$ from the divisor identity for $10^k-1$. It checks distinctness within each row, then uses GP's `polcyclo` and `isprime` to verify all 375 products and their 1,371 prime factors. The optional second argument gives the path to GP.
