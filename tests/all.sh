#!/bin/bash
# Runs every test at the same time, each in its own private session, and prints the ones that fail.
cd "$(dirname "$0")" || exit 1
for s in steps steps-options steps-many steps-screens steps-drag; do
    LIMIT=150 ./test.sh $s >/dev/null && echo "pass  $s" || { echo "FAIL  $s"; grep -v "^ok\|^shot" out-$s/result.log; } &
done
wait
