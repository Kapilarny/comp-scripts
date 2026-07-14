#!/bin/bash
# gen_tests.sh
# Usage: ./gen_tests_inter.sh <gen.cpp> <tests_dir> [num_tests]

if [ "$#" -lt 2 ]; then
    echo "Usage: gen_tests_inter <gen.cpp> <tests_dir> [num_tests]"
    exit 1
fi

GEN_SRC="$1"
TESTS_DIR="$2"
NUM_TESTS="${3:-100}"

mkdir -p "$TESTS_DIR"

GEN_BIN=$(mktemp /tmp/gen_XXXXXX)
g++ -O2 -o "$GEN_BIN" "$GEN_SRC" || exit 1
trap 'rm -f "$GEN_BIN"' EXIT

for i in $(seq 1 "$NUM_TESTS"); do
    infile="$TESTS_DIR/$i.in"
    echo "$i" | "$GEN_BIN" > "$infile"
    
    echo "Generated $i.in"
done

echo "Done: $NUM_TESTS test cases in $TESTS_DIR"

rm -f "$GEN_BIN"
