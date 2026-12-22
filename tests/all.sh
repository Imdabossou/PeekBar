#!/bin/bash
# Runs every test at the same time, each in its own private session, and prints the ones that fail.
# Usage: tests/all.sh [folder with peekbar and peekbar.desktop]
B=$(realpath "${1:-$(dirname "$0")/../build}"); failed=$(mktemp)
cd "$(dirname "$0")" || exit 1
for s in steps steps-options steps-many steps-screens steps-drag steps-theme steps-desktops steps-attention steps-empty; do
    LIMIT=150 ./test.sh $s "$B" >/dev/null && echo "pass  $s" || { echo "FAIL  $s"; echo "$s" >>"$failed"; grep -v "^ok\|^shot" out-$s/result.log; } &
done
wait
[ ! -s "$failed" ]; result=$?; rm -f "$failed"; exit $result
