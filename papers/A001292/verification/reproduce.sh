#!/usr/bin/env bash
# Run from a clean copy. Outputs overwrite only files in the selected directory.
set -euo pipefail
cd "$(dirname "$0")"
mode=${1:-proof}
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
case "$mode" in
  quick)
    run rational python3 rational.py
    run moments python3 moments.py
    run example python3 witness.py --example
    run tail python3 tail.py
    python3 verify.py proof records
    python3 verify.py million million/logs
    python3 verify.py audit million/logs
    exit 0 ;;
  sage)
    sage_bin=$(command -v "${SAGE:-sage}")
    export PATH="$(dirname "$sage_bin"):$PATH"
    "$sage_bin" -c 'from profiles import generate; print(generate(),end="")' > "$out/sage.txt"
    diff profiles.txt "$out/sage.txt"
    exit 0 ;;
  basic) flags=() ;;
  proof) flags=(-DRECHECK) ;;
  checked) flags=(-DRECHECK -fsanitize=undefined,float-cast-overflow -fno-sanitize-recover=all -D_GLIBCXX_ASSERTIONS) ;;
  *) echo 'Modes: quick | proof | basic | checked | sage' >&2; exit 2 ;;
esac
run rational python3 rational.py
run moments python3 moments.py
run example python3 witness.py --example
run tail python3 tail.py
for target in tables bridge cover finite low high modcheck; do
    bash build "${flags[@]}" "$target.cpp" -o "$out/$target"
done
"$out/tables" > "$out/tables.log"
python3 tables.py "$out/tables.log"
run bridge "$out/bridge"
run short-cuts "$out/cover" 7 38 0 4 37 6000 20
run odd "$out/cover" 7 8 7 0 3 100000 24
run fifth "$out/cover" 9 11 5 0 3 150000 24
run f7 "$out/finite" 7 0 3 5 10000 15
run f8 "$out/finite" 8 0 3 5 43000 18
run f9 "$out/finite" 9 0 3 3 180000 20
run f10 "$out/finite" 10 0 3 3 1250000 23
run f11 "$out/finite" 11 0 3 3 2500000 24
run modcheck "$out/modcheck"
run low "$out/low"
run high "$out/high"
run uniform "$out/cover" 12 38 0 0 3 30000000 34
python3 verify.py "$mode" "$out"
