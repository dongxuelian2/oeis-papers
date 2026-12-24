#!/usr/bin/env bash
# Direct modular verification of every endpoint through one million.
set -euo pipefail
cd "$(dirname "$0")"
mode=${1:-auto}
out=${2:-run-$mode}
export OMP_NUM_THREADS=${OMP_NUM_THREADS:-6}
export LC_ALL=C
mkdir -p "$out"
run() {
    local name=$1
    shift
    printf 'Running %s\n' "$name"
    "$@" >"$out/$name.log"
    tail -n 1 "$out/$name.log"
}
if [[ "$mode" = audit ]]; then
    # The optional third argument names a directory of primary logs.
    primary=${3:-logs}
    for target in lines shortcheck tinycheck; do
        "${CXX:-g++}" -std=c++20 -fopenmp -O3 -Wall "$target.cpp" -o "$out/$target"
    done
    bash ../build ../low.cpp -o "$out/periodic"
    run valuationcheck python3 valuationcheck.py
    run baselog python3 baselog.py
    run tinycheck "$out/tinycheck" < "$out/baselog.log"
    run last python3 last.py
    run periodic "$out/periodic"
    run lines "$out/lines" 1000000 11 2000
    run shortcheck "$out/shortcheck"
    python3 ../verify.py audit "$out" "$primary"
    exit 0
fi
if [[ "$mode" = lines ]]; then
    # Give the directory of a previous million run for the count comparison.
    "${CXX:-g++}" -std=c++20 -fopenmp -O3 -Wall lines.cpp -o "$out/lines"
    run lines "$out/lines" 1000000 11 2000
    python3 ../verify.py lines "$out"
    exit 0
fi
if [[ "$mode" = compare ]]; then
    # Optional. Requires the non-public __gmpn_broot symbol of GMP 6.3.0.
    bash ../build suffix.cpp -o "$out/suffix"
    run suffix "$out/suffix" 1000000 1 1000000
    python3 ../verify.py million "$out"
    exit 0
fi
flags=()
if [[ "$mode" = scalar ]] || { [[ "$mode" = auto ]] && ! grep -qw avx512f /proc/cpuinfo; }; then
    flags=(-DSIMPLE -DDIRECT)
elif [[ "$mode" != auto ]]; then
    echo 'Modes: auto | scalar | audit | lines | compare (give an existing output directory)' >&2
    exit 2
fi
for target in valuation small short tiny portable; do
    bash ../build "${flags[@]}" "$target.cpp" -o "$out/$target"
done
run valuation "$out/valuation" 1000000
run tiny "$out/tiny" 1000000
run low "$out/small" 1000000 2 23
run small "$out/small" 1000000 29 2000
run short "$out/short" 1000000 2001 2000000
run portable "$out/portable" 1000000 1 1000000
python3 ../verify.py million "$out"
