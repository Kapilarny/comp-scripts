#!/bin/bash
# gen_tests.sh
# Usage: ./gen_tests.sh <gen.cpp> <brute.cpp> <tests_dir> [num_tests]

if [ "$#" -lt 3 ]; then
    echo "Usage: gen_tests <gen.cpp> <brute.cpp> <tests_dir> [num_tests]"
    exit 1
fi

GEN_SRC="$1"
BRUTE_SRC="$2"
TESTS_DIR="$3"
NUM_TESTS="${4:-100}"

mkdir -p "$TESTS_DIR"

GEN_BIN=$(mktemp /tmp/gen_XXXXXX)
BRUTE_BIN=$(mktemp /tmp/brute_XXXXXX)
g++ -O2 -o "$GEN_BIN" "$GEN_SRC" || exit 1
g++ -O2 -o "$BRUTE_BIN" "$BRUTE_SRC" || exit 1
trap 'rm -f "$GEN_BIN" "$BRUTE_BIN"' EXIT

for i in $(seq 1 "$NUM_TESTS"); do
    infile="$TESTS_DIR/$i.in"
    outfile="$TESTS_DIR/$i.out"
    echo "$i" | "$GEN_BIN" > "$infile"
    "$BRUTE_BIN" < "$infile" > "$outfile"

    echo "Generated $i.in / $i.out"
done

echo "Done: $NUM_TESTS test cases in $TESTS_DIR"

rm -f "$GEN_BIN" "$BRUTE_BIN"
