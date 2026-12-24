# Reproducing the A001292 finite exclusion

The [paper](../effective_finiteness.pdf) gives the sieve argument in Section 6. The verified domain consists of every endpoint from 2 through 65,535 and all whole-block cuts, including the unrotated word. It contains 2,147,450,879 pairs.

Run the commands in this directory on a 64-bit system with C++17, unsigned 128-bit integer support, a 64-bit unsigned long, OpenMP, and GMP with its C++ bindings. Keep assertions enabled. The full run uses several GB of RAM. The reference environment used five threads and GMP 6.3.0.

## Full range

```sh
g++ -std=c++17 -O3 -fopenmp a001292_sieve.cpp -lgmpxx -lgmp -o sieve
export OMP_NUM_THREADS=5
./sieve 65535 > full.txt
sed -E 's/ seconds=[^ ]+//g' full.txt | diff -u expected_65535.txt -
```

The program takes an endpoint from 2 through 65,535. A hit prints its endpoint, cut and exponent and aborts. The reference [counts](expected_65535.txt) omit elapsed times. The first line records the thread count and GMP version, which may differ on another machine. The valuation classes partition the pairs. The suffix and exponent trial counts measure work within the remaining cases.

## Cross-checks

```sh
g++ -std=c++17 -O2 -fopenmp audit_sieve.cpp -lgmpxx -lgmp -o audit
./audit
g++ -std=c++17 -O2 -fopenmp -fsanitize=undefined -fno-sanitize-recover=undefined audit_sieve.cpp -lgmpxx -lgmp -o audit_ubsan
./audit_ubsan
g++ -std=c++17 -O3 -fopenmp -DDIRECT_MOD a001292_sieve.cpp -lgmpxx -lgmp -o direct
OMP_NUM_THREADS=5 ./sieve 10000 > fast.txt
OMP_NUM_THREADS=5 ./direct 10000 > direct.txt
sed -E 's/ seconds=[^ ]+//g' fast.txt > fast-counts.txt
sed -E 's/ seconds=[^ ]+//g' direct.txt | diff -u fast-counts.txt -
python3 check_jumps.py
```

The audit compares one million reductions with direct remainders, 228 literal words with 16 modular tables each, 161,072 finite-field tests with GMP and 80,528 synthetic odd-power roots at both 64 and 128 bits. The two builds of the sieve agree through endpoint 10,000. The full run also checks every rotation through endpoint 240 with GMP.

The Python 3.11+ script uses exact fractions and the standard library. Its 11,291 words cover 51,221 coefficients and 79,860 partial sums, including cuts near powers of ten. These checks exercise the separated-transition argument independently of the integer search.
