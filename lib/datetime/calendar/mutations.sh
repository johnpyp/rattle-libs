#!/bin/bash
# Run malformed variants against the same checker, without touching the source tree.
set -euo pipefail

check=$1
body=$2
spec=$3
original="$TEST_SRCDIR/$TEST_WORKSPACE"
log="$TEST_TMPDIR/trial.log"
export RATTLE_DEV_STATE="$TEST_TMPDIR/cache" OMP_THREAD_LIMIT=4
cp -R "$TEST_SRCDIR/." "$TEST_TMPDIR/tree"
cd "$TEST_TMPDIR/tree/$TEST_WORKSPACE"

rewrite() {
    # Replace each runfile symlink with a file local to this test.
    sed "$2" "$original/$1" > "$TEST_TMPDIR/edit"
    mv -f "$TEST_TMPDIR/edit" "$1"
}

reject() {
    local reason=$1
    rewrite "$body" "$2"
    rewrite "$spec" "${3:-}"
    if "./$check" > "$log" 2>&1 || ! grep -Fq -- "$reason" "$log"; then
        cat "$log" >&2
        printf 'Expected the mutation %s to fail at %s\n' "$2" "$reason" >&2
        exit 1
    fi
}

reject_body() {
    reject "\`$1\` has goals" "$2"
}

reject_identity() {
    reject 'goal does not follow' "$2" "$3"
    grep -Fq "| $1 " "$log" || { cat "$log" >&2; exit 1; }
}

"./$check"
reject_body is_leap_year 's/year % 400 == 0/year % 400 != 0/'
reject_body is_valid_date 's/day >= 1/day >= 0/'
reject_body is_valid_date 's/day <= days_in_month/day < days_in_month/'
reject_body epoch_day 's/{ y - 1 }/{ y }/'
reject_body march_year 's|d / 146096|d / 146097|'
reject_body from_epoch_day 's/epoch < MIN_EPOCH_DAY/epoch <= MIN_EPOCH_DAY/'
reject_body from_epoch_day 's/epoch > MAX_EPOCH_DAY/epoch >= MAX_EPOCH_DAY/'

# Change the specified function and the implementation together. The
# independent interval, leap-year and origin proofs must still reject them.
reject_identity month_cover 's/5 \* ordinal + 2/5 * ordinal + 1/' 's/n \* 5 + 2/n * 5 + 1/'
reject_identity year_length 's/year % 400 == 0/year % 400 != 0/' 's/|| eqb (y % 400) 0/|| not (eqb (y % 400) 0)/'
reject_identity unix_epoch 's/719_468/719_467/' 's/4371893/4371892/g'
