#!/bin/bash
# run_tests.sh
# Usage: ./run_tests.sh <solution.cpp> <tests_dir>

if [ "$#" -lt 2 ]; then
    echo "Usage: run_tests <solution.cpp> <tests_dir>"
    exit 1
fi

SOL_SRC="$1"
TESTS_DIR="$2"

BIN=$(mktemp /tmp/sol_XXXXXX)
g++ -O2 -o "$BIN" "$SOL_SRC" || exit 1

WORKDIR=$(mktemp -d)
trap 'rm -rf "$WORKDIR" "$BIN"' EXIT

pass=0
fail=0

for infile in "$TESTS_DIR"/*.in; do
    name=$(basename "$infile" .in)
    expected="$TESTS_DIR/$name.out"

    [ -f "$expected" ] || { echo "SKIP $name (no .out)"; continue; }

    "$BIN" < "$infile" > "$WORKDIR/actual.out"
    status=$?

    if [ "$status" -ne 0 ]; then
        echo "FAIL $name (non-zero exit code: $status)"
        fail=$((fail+1))
        continue
    fi

    if diff -q -w "$expected" "$WORKDIR/actual.out" > /dev/null; then
        echo "PASS $name"
        pass=$((pass+1))
    else
        echo "FAIL $name"
        echo "  --- expected ---"
        sed 's/^/  /' "$expected"
        echo "  --- actual ---"
        sed 's/^/  /' "$WORKDIR/actual.out"
        fail=$((fail+1))
    fi
done

echo ""
echo "Results: $pass passed, $fail failed"
[ "$fail" -eq 0 ]

rm -f "$BIN"
