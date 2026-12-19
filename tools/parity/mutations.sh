#!/bin/bash
# Replace only the copied runfile symlinks. Each row is an independent
# mutation and must fail at the named checker site, never at a syntax error.
set -euo pipefail

checker=$1
body=$2
spec=$3
cases=$4
original="$TEST_SRCDIR/$TEST_WORKSPACE"
log="$TEST_TMPDIR/verdict"
export RATTLE_DEV_STATE="$TEST_TMPDIR/cache" OMP_THREAD_LIMIT=4

cp -R "$TEST_SRCDIR/." "$TEST_TMPDIR/tree"
cd "$TEST_TMPDIR/tree/$TEST_WORKSPACE"

rewrite() {
    sed "$2" "$original/$1" > "$TEST_TMPDIR/edited"
    if [[ -n $2 ]] && cmp -s "$original/$1" "$TEST_TMPDIR/edited"; then
        echo "Mutation no longer matches $1: $2" >&2
        exit 1
    fi
    mv -f "$TEST_TMPDIR/edited" "$1"
}

"./$checker"
count=0
while IFS=$'\t' read -r reason change weaken; do
    [[ -z $reason || $reason == '#'* ]] && continue
    rewrite "$body" "$change"
    rewrite "$spec" "$weaken"
    if "./$checker" > "$log" 2>&1 || ! grep -Fq -- "$reason" "$log"; then
        echo "Expected $reason for $change $weaken" >&2
        cat "$log" >&2
        exit 1
    fi
    if [[ $reason == proofs/* ]] && ! grep -Eq 'the goal (does not follow|fails)|found no proof of|expected type' "$log"; then
        cat "$log" >&2
        exit 1
    fi
    count=$((count + 1))
done < "$cases"
echo "Rejected $count specified mutations."
test "$count" -gt 0
