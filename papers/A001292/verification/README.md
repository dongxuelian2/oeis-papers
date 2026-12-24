# Verifying the arithmetic

Run the commands below from `papers/A001292/verification`. Python 3.10 or later suffices for the short checks. Keep assertions enabled. The full runs use Linux or WSL, Bash, a C++20 compiler with OpenMP, GMP with its C++ headers, 64-bit words, the LP64 data model and `__int128`. The reference runs used GCC 15.2 and GMP 6.3.0. Regenerating the profile table also requires SageMath.

## Short checks

```sh
python3 -B quick.py
python3 -B witness.py --example
python3 -B witness.py 1234567890123 567890123456
```

[quick.py](quick.py) recomputes the rational bounds for 43 profiles, the large-width subdivision and the example in Section 5.4. It checks the parameter ranges, coverage and counts in the [main records](records/) and the [million-endpoint records](million/logs/). The full runs below regenerate the underlying evidence.

[witness.py](witness.py) accepts $m\ge10^4$ and $0\le k<m$. Use `--degree N` for a specified degree, `--cap N` to bound the search, or `--row i` to select a profile by its one-based index. The default tests all prime exponents. With `--min-prime 7` the certificate applies to primes at least seven. A successful certificate invokes Proposition 5.2 and its spectral hypothesis. An inconclusive result records exhaustion of the specified search range.

## Theorem 1.1

Use a fresh working directory on a Linux filesystem. Set `GMP_PREFIX` to the directory containing `include/gmpxx.h` and `lib` for a custom GMP installation. The [build script](build) also checks `CONDA_PREFIX` and `$HOME/miniforge3/envs/sage`.

```sh
export PYTHONDONTWRITEBYTECODE=1
export OMP_NUM_THREADS=6
work=$(mktemp -d)
bash reproduce.sh proof "$work/proof"
```

The `proof` mode enables `RECHECK`. For each removed rectangle the checker recomputes labels at all four corners, rounds upwards on a finer grid and bounds the area by dynamic programming on paths. It also checks interval updates and the endpoints of the remaining integer ranges. The `checked` mode adds undefined-behavior checks, float-to-integer conversion checks and standard library assertions. The `basic` mode runs the original search alone.

| Paper | Computation | Reference result |
| --- | --- | --- |
| Sections 5 and 6 | [profiles.py](profiles.py), [rational.py](rational.py), [moments.py](moments.py) | 43 rows, with independent rational enclosures |
| Section 7 | [tail.py](tail.py) | 9 volume tests and 520 boxes, maximum degree 300 |
| Section 8.2 | [tables.cpp](tables.cpp), [tables.py](tables.py) | 1,720 rows for 40 width and exponent combinations |
| Table 1 | [bridge.cpp](bridge.cpp), [cover.cpp](cover.cpp) | 3 initial domains and 720 bands covered in full |
| Table 2 | [finite.cpp](finite.cpp), [finite.hpp](finite.hpp) | 4 bands per width from 7 through 11, with all remaining pairs excluded |
| Section 8.5 | [proofcheck.hpp](proofcheck.hpp) | 1,183,219,728 rectangles rechecked |
| Section 9 | [low.cpp](low.cpp), [high.cpp](high.cpp), [modcheck.cpp](modcheck.cpp) | 499,999,499,999 pairs per small exponent, 8,270 higher primes, 1,768 periodic tables and 2,591,139,999 stored bits |

[verify.py](verify.py) reconstructs the domains and verifies each count. Run `python3 -B verify.py proof records` to check the bundled records. The script applies the same tests to the newly generated output. Timing and parallel output order depend on the machine. The rectangle and visit counts identify the search path. Degree selection uses floating-point estimates, and integer or rational calculations decide every exclusion.

To regenerate [profiles.txt](profiles.txt) with 128-bit real intervals in SageMath 10.10 and compare all rows, run the following command with the same `work` variable. Set `SAGE` to the path of the executable if needed.

```sh
bash reproduce.sh sage "$work/sage"
```

## Proposition A.1

The independent calculation covers every rotation through $m=10^6$ by modular tests. A full run can take several hours. The script writes executables and records into the chosen output directories.

```sh
export PYTHONDONTWRITEBYTECODE=1
export OMP_NUM_THREADS=6
work=$(mktemp -d)
bash million/run.sh auto "$work/million"
bash million/run.sh audit "$work/audit" "$work/million"
```

The default implementation uses the public GMP interface. The `auto` mode uses a vectorized preliminary filter when AVX-512F is available and a scalar calculation otherwise. Passing `scalar` selects the scalar route explicitly.

| Range | First calculation | Cross-check |
| --- | --- | --- |
| Valuations at 2, 3 and 5 | [valuation.cpp](million/valuation.cpp) | [valuationcheck.py](million/valuationcheck.py) uses literal suffixes and reverses the 3-adic search |
| $p=2,3,5,7$ | [small.cpp](million/small.cpp) | [low.cpp](low.cpp) and [last.py](million/last.py) split at $m=10^6$ |
| $11\le p\le2000$ | [small.cpp](million/small.cpp) | [lines.cpp](million/lines.cpp) groups rows by projective direction for all 299 primes |
| $p>2000$, $y<1000$ | [tiny.cpp](million/tiny.cpp) | [baselog.py](million/baselog.py) and [tinycheck.cpp](million/tinycheck.cpp) recover endpoints from the decimal length |
| $p>2000$, $y\ge1000$, short suffix | [short.cpp](million/short.cpp) | [shortcheck.cpp](million/shortcheck.cpp) builds the first prefixes sequentially and checks 40 checkpoints |
| $p>2000$, $y\ge1000$, long suffix | [portable.cpp](million/portable.cpp) | Direct powering checks each root, with a further comparison against [suffix.cpp](million/suffix.cpp) at 245 checkpoints |

The long and short suffixes account for 58,433,682,531 and 3,517,469 pairs $(k,p)$ respectively, summing to $400000\cdot146093$. Of the binary roots, 177,327 satisfy the size test. The congruence modulo $5^{27}$ excludes all of them.

For the optional comparison on a GMP build exporting `__gmpn_broot`, reuse the main output directory.

```sh
bash million/run.sh compare "$work/million"
```
