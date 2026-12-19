#!/bin/bash
# Run the real Rattle checker on isolated copies. Every variant starts
# from the original source, with exactly one decision changed.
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
    # Replace runfile symlinks without following them into the workspace.
    sed "$2" "$original/$1" > "$TEST_TMPDIR/edit"
    if [[ -n $2 ]] && cmp -s "$original/$1" "$TEST_TMPDIR/edit"; then
        printf 'Mutation no longer changes %s\n' "$1" >&2
        exit 1
    fi
    mv -f "$TEST_TMPDIR/edit" "$1"
}

reject() {
    local reason=$1
    rewrite "$body" "$2"
    rewrite "$spec" "${3:-}"
    if "./$checker" > "$log" 2>&1 || ! grep -Fq -- "$reason" "$log"; then
        cat "$log" >&2
        printf 'Expected rejection %s for %s\n' "$reason" "$2" >&2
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

reject_body resolve 's/before != after/before < after/'
reject_body resolve 's/before != after/before == after/'
reject_body resolve 's/Compatible => before/Compatible => after/'
reject_body resolve '/Earlier =>/s/before < after/before > after/'
reject_body resolve '/Later =>/s/before < after/before > after/'
reject_body project 's/clock as i128 - offset/clock as i128 + offset/'
reject_body project 's/86_400_000_000_000/86_399_000_000_000/'
reject_body project 's/day as i128 \* 86_400_000_000_000/(day * 86400) as i128 * 1_000_000_000/'
reject_body local 's/+ fraction as i128/- fraction as i128/'
reject_body first_local '/let low =/s/before < after/before > after/'
reject_body classify 's/old <= wall/old < wall/'
reject_body classify 's/wall < old/wall <= old/'

# Mutate the code and its local contract together. Each now satisfies
# that contract, but a separate theorem must still reject the behavior.
reject_proof Resolution 's/Compatible => before/Compatible => after/' \
    '/^Compatible before/s/offset ≡ before/offset ≡ offset/'
reject_proof Resolution '/Earlier =>/s/if before < after/if before < before/' \
    's/(after ≤ℤ offset)/(before ≤ℤ offset)/'
reject_proof Resolution 's/+ fraction as i128/- fraction as i128/' \
    's/◌+ℤ◌,/◌+ℤ◌, ◌-ℤ◌,/;s/+ℤ fraction/-ℤ fraction/'
reject_proof Resolution 's/before != after/before < after/' \
    '/^Reject before after (some/s/before ≡ after/before ≡ before/'
reject_proof Transition 's/old <= wall/old < wall/;s/new <= wall/new < wall/' \
    's/low ≤ℤ local/low <ℤ local/'
# Strict rejection can still be correct while a successful request is
# silently projected through UTC. The trace theorem catches that substitution.
reject_proof History 's/^            before$/            0/' \
    '/^Reject before after (some/s/offset ≡ before/offset ≡ offset/'
