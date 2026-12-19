#!/bin/bash
# Recheck isolated mutations of the same code and contracts Serde uses.
set -euo pipefail

checker=$1
scan=$2
presence=$3
reader=$4
spec=$5
original="$TEST_SRCDIR/$TEST_WORKSPACE"
log="$TEST_TMPDIR/check.log"
export RATTLE_DEV_STATE="$TEST_TMPDIR/cache" OMP_THREAD_LIMIT=4

cp -R "$TEST_SRCDIR/." "$TEST_TMPDIR/tree"
cd "$TEST_TMPDIR/tree/$TEST_WORKSPACE"

rewrite() {
    # Replace the runfiles symlink, never its target.
    sed "$2" "$original/$1" > "$TEST_TMPDIR/edit"
    mv -f "$TEST_TMPDIR/edit" "$1"
    if [[ -n "$2" ]] && cmp -s "$1" "$original/$1"; then
        printf 'Mutation no longer matches %s in %s\n' "$2" "$1" >&2
        exit 1
    fi
}

reject() {
    local source=$1 edit=$2 location=$3 reason=$4 contract=$5
    rewrite "$source" "$edit"
    rewrite "$spec" "$contract"
    if "./$checker" > "$log" 2>&1 || ! grep -Fq -- "$location" "$log" || ! grep -Fq -- "$reason" "$log"; then
        cat "$log" >&2
        printf 'Expected %s (%s) for %s\n' "$location" "$reason" "$edit" >&2
        exit 1
    fi
    rewrite "$source" ''
}

"./$checker"

# Each change must fail the implementation's proof for the intended reason.
reject "$scan" 's/return Err(());/return Ok(selected);/' 'proofs/Lib.antt:' '`conflict` lands at index' ''
reject "$scan" 's/return Err(());/return Ok(Some((name, value)));/' 'proofs/Lib.antt:' '`conflict` lands at index' ''
reject "$scan" 's/Ok(selected)/Ok(None)/' 'proofs/Lib.antt:' '`finish` lands at index' ''
reject "$scan" 's/selected = Some((name, value));/selected = None;/' 'proofs/Lib.antt:' 'expected type `Run' ''
reject "$reader" 's/at(name, decode(value))/at(canonical, decode(value))/' 'proofs/Lib.antt:' 'present' ''
reject "$reader" 's/Duplicate(canonical)/Unnamed/' 'proofs/Lib.antt:' 'duplicate' ''
reject "$presence" 's/Some(None) => Self::Null/Some(None) => Self::Missing/' 'from_field` has goals' 'goal returns' ''
reject "$presence" 's/Self::Missing => None/Self::Missing => Some(None)/' 'as_field` has goals' 'goal returns' ''

# Change code and contract together. Independent theorems must still catch
# a first-wins reader, a misattributed error and a writer that drops null.
reject "$scan" 's/return Err(());/return Ok(selected);/' 'proofs/Unique.antt:' 'classify' \
    's/(key ∷ tail) (Err tt)/(key ∷ tail) (Ok (some seen))/'
reject "$reader" 's/at(name, decode(value))/at(canonical, decode(value))/' 'proofs/Dispatch.antt:' 'on_value' \
    's/(at name answer)/(at canonical answer)/'
reject "$presence" 's/Self::Null => Some(None)/Self::Null => None/' 'proofs/Fields.antt:' 'roundtrip' \
    's/encode Presence.Null = some none/encode Presence.Null = none/'
