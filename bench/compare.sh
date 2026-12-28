#!/usr/bin/env bash
#
# compare.sh: measure alondra against starlark-rust with the files of bench/scripts/.
#
# Usage: bench/compare.sh [<script> ...], such as `bench/compare.sh loop sort`
#
# Each round runs both programs one after the other, so a change in the machine's speed affects both. A
# program parses and runs the file 5 times and reports its shortest time. The table shows the median of
# 5 rounds. The script needs zig, and cargo with access to crates.io.

set -euo pipefail

readonly rounds=5
readonly times=5
# The third of five sorted numbers.
readonly median_line=3

cd "$(dirname "$0")/.."

# Prints the nanoseconds of one program for one file.
measure() {
  "$1" "$2" --times "$times" 2>&1 >/dev/null | awk '/ ns$/ { print $1 }'
}

median() {
  printf '%s\n' "$@" | sort -n | sed -n "${median_line}p"
}

zig build -Doptimize=ReleaseSafe
cargo build --quiet --release --manifest-path bench/starlark_rust/Cargo.toml
readonly alondra="zig-out/bin/run-file"
readonly rust="bench/starlark_rust/target/release/run-rust"

if [[ $# -eq 0 ]]; then
  set -- loop calls lists dicts strings sort nbody declarations texts
fi

printf '%-13s %12s %14s %8s\n' "script" "alondra" "starlark-rust" "ratio"
for script in "$@"; do
  file="bench/scripts/${script}.star"
  ours=()
  theirs=()
  for ((round = 0; round < rounds; round++)); do
    ours+=("$(measure "$alondra" "$file")")
    theirs+=("$(measure "$rust" "$file")")
  done
  awk -v name="$script" -v ours="$(median "${ours[@]}")" -v theirs="$(median "${theirs[@]}")" \
    'BEGIN { printf "%-13s %9.2f ms %11.2f ms %7.2fx\n", name, ours / 1e6, theirs / 1e6, theirs / ours }'
done
