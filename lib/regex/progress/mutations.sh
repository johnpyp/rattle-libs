#!/bin/bash
# Each rejection runs the actual Rattle checker with one independent change.
set -euo pipefail

checker=$1
body=$2
spec=$3
original="$TEST_SRCDIR/$TEST_WORKSPACE"
log="$TEST_TMPDIR/check.log"
export RATTLE_DEV_STATE="$TEST_TMPDIR/cache" OMP_THREAD_LIMIT=4

cp -R "$TEST_SRCDIR/." "$TEST_TMPDIR/tree"
cd "$TEST_TMPDIR/tree/$TEST_WORKSPACE"

rewrite() {
    # Replace a symlink inside the temporary tree without editing its target.
    sed "$2" "$original/$1" > "$TEST_TMPDIR/edit"
    mv -f "$TEST_TMPDIR/edit" "$1"
}

reject() {
    local expected=$1
    rewrite "$body" "$2"
    rewrite "$spec" "${3:-}"
    if "./$checker" > "$log" 2>&1 || ! grep -Fq -- "$expected" "$log"; then
        cat "$log" >&2
        printf 'Expected rejection %s for %s\n' "$expected" "$2" >&2
        exit 1
    fi
}

reject_body() {
    reject "\`$1\` has goals" "$2"
}

reject_proof() {
    reject "proofs/$1.antt:" "$2" "$3"
    if grep -Fq 'has goals' "$log" || ! grep -Eq 'the goal (does not follow|fails)|`grind` found no proof of `⊥`' "$log"; then
        cat "$log" >&2
        exit 1
    fi
}

"./$checker"

reject_body valid 's/at <= start && //'
reject_body valid 's/start <= end && //'
reject_body valid 's/end <= limit/end < limit/'
reject_body bytes 's/(emit, Some(end + 1))/(emit, Some(end))/'
reject_body bytes 's/let emit = previous != Some(end);/let emit = true;/'
reject_body text '/|| !hay.is_char_boundary(start)/d'
reject_body text '/|| !hay.is_char_boundary(end)/d'
reject_body text 's/hay.ceil_char_boundary(end + 1)/end + 1/'

reject_body impl-Cursor-advance 's/self.at = step.1;/self.at = Some(end);/'
reject_body impl-Cursor-advance 's/self.previous = Some(end);/self.previous = None;/'
reject_body impl-Cursor-miss 's/self.at = None;/self.at = Some(0);/'
reject_body impl-Cursor-text 's/self.at else { return false;/self.at else { return true;/'

# Change the code and its contract together. A weakened contract must
# still fail a separate inductive property over the same transitions.
reject_proof History 's/(emit, Some(end + 1))/(emit, Some(end))/' \
    's/end < next/end ≤ next/'
reject_proof History 's/let emit = previous != Some(end);/let emit = true;/' \
    's/previous ≢ some end/previous ≡ previous/'
reject_proof History 's/unwrap_or(0) <= at/unwrap_or(0) <= end/;s/return (true, Some(end))/return (previous != Some(end), Some(end))/' \
    's/last ≤ at/last ≤ end/'
reject_proof Empty 's/end <= limit/end < limit/' 's/end ≤ limit/end < limit/'
