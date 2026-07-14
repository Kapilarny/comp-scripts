#!/bin/bash
# Usage: run_tests_inter.sh solution.cpp judge.cpp tests_dir

if [ "$#" -lt 3 ]; then
    echo "Usage: run_tests_inter.sh <solution.cpp> <judge.cpp> <tests_dir>"
    exit 1
fi

SOL_SRC="$1"
JUDGE_SRC="$2"
TESTS_DIR="$3"

# timeout in seconds for each interactive process; can be overridden by env var
INTERACTIVE_TIMEOUT="${INTERACTIVE_TIMEOUT:-5}"

SOL_BIN=$(mktemp /tmp/sol_XXXXXX)
JUDGE_BIN=$(mktemp /tmp/judge_XXXXXX)
g++ -O2 -o "$SOL_BIN" "$SOL_SRC" || exit 1
g++ -O2 -o "$JUDGE_BIN" "$JUDGE_SRC" || {
    rm -f "$SOL_BIN"
    exit 1
}

WORKDIR=$(mktemp -d)
trap 'rm -rf "$WORKDIR" "$SOL_BIN" "$JUDGE_BIN"' EXIT

pass=0
fail=0

for infile in "$TESTS_DIR"/*.in; do
    name=$(basename "$infile" .in)
    judge_to_sol="$WORKDIR/$name.judge_to_sol"
    sol_to_judge="$WORKDIR/$name.sol_to_judge"
    sol_log="$WORKDIR/$name.sol.err"
    judge_log="$WORKDIR/$name.judge.err"

    mkfifo "$sol_to_judge" "$judge_to_sol"

    (cat "$infile"; cat "$sol_to_judge") | timeout "${INTERACTIVE_TIMEOUT}s" "$JUDGE_BIN" > "$judge_to_sol" 2> "$judge_log" &
    judge_pid=$!
    timeout "${INTERACTIVE_TIMEOUT}s" "$SOL_BIN" < "$judge_to_sol" > "$sol_to_judge" 2> "$sol_log" &
    sol_pid=$!

    wait "$sol_pid"
    sol_status=$?
    wait "$judge_pid"
    judge_status=$?

    rm -f "$sol_to_judge" "$judge_to_sol"

    if [ "$sol_status" -ne 0 ] || [ "$judge_status" -ne 0 ]; then
        if [ "$sol_status" -eq 124 ] || [ "$judge_status" -eq 124 ]; then
            echo "FAIL $name (timeout after ${INTERACTIVE_TIMEOUT}s)"
        else
            echo "FAIL $name (solution=$sol_status, judge=$judge_status)"
        fi
        if [ -s "$sol_log" ]; then
            echo "  --- solution stderr ---"
            sed 's/^/  /' "$sol_log"
        fi
        if [ -s "$judge_log" ]; then
            echo "  --- judge stderr ---"
            sed 's/^/  /' "$judge_log"
        fi
        fail=$((fail+1))
        continue
    fi

    echo "PASS $name"
    pass=$((pass+1))
done

echo ""
echo "Results: $pass passed, $fail failed"
[ "$fail" -eq 0 ]