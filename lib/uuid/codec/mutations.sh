#!/bin/bash
# Check the real implementation and then change code and contracts in isolation.
set -euo pipefail

checker=$1
codec=$2
alphabet=$3
generator=$4
transition=$5
original="$TEST_SRCDIR/$TEST_WORKSPACE"
log="$TEST_TMPDIR/check.log"
export RATTLE_DEV_STATE="$TEST_TMPDIR/cache" OMP_THREAD_LIMIT=4
cp -R "$TEST_SRCDIR/." "$TEST_TMPDIR/tree"
cd "$TEST_TMPDIR/tree/$TEST_WORKSPACE"

rewrite() {
    # Replace the private runfiles symlink itself.
    sed "$2" "$original/$1" > "$TEST_TMPDIR/edit"
    mv -f "$TEST_TMPDIR/edit" "$1"
    if [[ -n "$2" ]] && cmp -s "$1" "$original/$1"; then
        printf 'Mutation no longer applies to %s\n' "$1" >&2
        exit 1
    fi
}

reject() {
    local location=$1 reason=$2 source=$3 change=$4 spec=$5 alter=$6
    rewrite "$source" "$change"
    rewrite "$spec" "$alter"
    if "./$checker" > "$log" 2>&1 || ! grep -Fq "$location" "$log" || ! grep -Fq "$reason" "$log"; then
        cat "$log" >&2
        printf 'Expected %s to reject %s\n' "$location" "$change" >&2
        exit 1
    fi
    rewrite "$source" ''
    rewrite "$spec" ''
}

"./$checker"

# Reject writing at the wrong position and silently truncating malformed text.
reject 'proofs/Lib.antt:' 'set it.loop-index.bytes 0' "$codec" \
    's/bytes\[index\] = byte;/bytes[0] = byte;/' "$alphabet" ''
reject 'proofs/Lib.antt:' 'Err (InvalidByte' "$codec" \
    's/let mut index = 0;/let mut index = 0usize;/;s/return Err(Error::InvalidByte(index));/return Ok(value);/' "$alphabet" ''

# A different alphabet can round-trip while breaking bytewise order.
reject 'proofs/Order.antt:' 'ascii_order' "$codec" \
    "s/b'A' + (d - 10)/b'a' + (d - 10)/;s/b'a' + (d - 36)/b'A' + (d - 36)/;s/byte - b'A' + 10/byte - b'A' + 36/;s/byte - b'a' + 36/byte - b'a' + 10/" \
    "$alphabet" 's/(d + 55) (d + 61)/(d + 87) (d + 29)/;s/(b - 55)/(b - 29)/;s/(b - 61)/(b - 87)/'

# A weakened contract must still fail the independent sequence and layout laws.
reject 'proofs/V7.antt:' 'advances success' "$generator" \
    's/^    Ok(next)$/    Ok(last)/' "$transition" 's/(last + 1 + seed) (last + 1)/(last + 1 + seed) last/'
reject 'proofs/V7.antt:' 'version stamp entropy' "$generator" \
    's/0x7000/0x6000/' "$transition" 's/+ 7 \* 2 \^ 76/+ 6 * 2 ^ 76/'
