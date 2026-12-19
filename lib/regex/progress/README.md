# rattle_regex_progress

A matcher proposes a range. The cursor decides whether to emit it and
where to search next. A duplicate empty hit after `a` is skipped here,
and the next position lands after both UTF-8 bytes of `é`.

```rattle
#![dialect(Rust)]
use rattle_regex_progress::Cursor;

fn main() {
    let text = "aé";
    let mut cursor = Cursor::new();
    assert!(cursor.text(text, 0, 1));
    assert!(!cursor.text(text, 1, 1));
    assert_eq!(cursor.position(), Some(3));
    assert!(cursor.text(text, 3, 3));
    assert_eq!(cursor.position(), None);
}
```

Add `//lib/regex/progress:rattle_regex_progress` and `@rattle//library/std`
to your target. For ordinary regex iteration, [`rattle_regex`](../README.md)
already uses this cursor in finding, capturing, splitting and replacing.

## Drive a custom search loop

Use `position()` as the next lower bound. A false result from `text` means
skip the candidate. Keep going until the cursor is exhausted. On a completed
search with no hit, call `miss()`.

This example adds `//lib/regex:rattle_regex`. The pattern can match an
empty run of digits. After matching `12` it proposes an empty span at
byte 2, then the cursor moves past `é` to find `34`.

```rattle
#![dialect(Rust)]
use rattle_regex::regex;
use rattle_regex_progress::Cursor;

fn main() {
    let input = "12é34";
    let digits = regex!(r"[0-9]*");
    let mut cursor = Cursor::new();
    let mut ranges = Vec::new();
    while let Some(at) = cursor.position() {
        let Some(hit) = digits.find_at(input, at) else {
            cursor.miss();
            break
        };
        if cursor.text(input, hit.start(), hit.end()) {
            ranges.push(hit.range());
        }
    }
    assert_eq!(ranges, [0..2, 4..6]);
}
```

## Visit byte boundaries in binary input

Use `bytes` instead of `text` for raw data. A matcher that proposes only
empty spans reaches every position, including the end of the buffer, once.

```rattle
#![dialect(Rust)]
use rattle_regex_progress::Cursor;

fn main() {
    let raw = b"\xffA";
    let mut cursor = Cursor::new();
    let mut positions = Vec::new();
    while let Some(at) = cursor.position() {
        if cursor.bytes(raw, at, at) {
            positions.push(at);
        }
    }
    assert_eq!(positions, [0, 1, 2]);
}
```

## What Rattle checks

The [total functions](src/lib.rt) and AnTT histories share the
[transition and state predicates](specs/Lib.antt). The proofs apply to
arbitrary finite histories, including repeated empty or malformed proposals.

- [Progress](proofs/History.antt) bounds each pass over `n` bytes by
  `n + 1` matcher calls, including suppressed hits and a final miss. Every
  continuation advances to a higher byte offset. An empty text span resumes
  at the first later UTF-8 scalar boundary.
- [Ordering](proofs/History.antt) shows that emitted ranges are in bounds
  and disjoint, with strictly increasing ends. Text endpoints are character
  boundaries. Only an empty hit at the previous end can be suppressed
  among valid candidates.
- [Reconstruction](proofs/Partition.antt) proves that alternating untouched
  gaps and matched slices, then adding the suffix, recovers the exact input.
- [Tightness](proofs/Empty.antt) constructs a valid byte run emitting an
  empty match at all `n + 1` positions, including the end.

```sh
bazelisk test //lib/regex/progress:progress_test //lib/regex/progress:mutations_test
```

The [mutation tests](mutations.sh) check that Rattle rejects broken
implementations. They also weaken the code and contract together to
exercise the independent history proofs.

## Caveats / Unsupported

A pass uses one fixed input and mode. The host must search at the given
position, report each result once and stop when exhausted. The call bound
assumes each search and user callback returns. It gives no elapsed-time
bound. The proofs cover the native cursor and modeled range partition.
The parser, matcher, subgroup accuracy, replacement code and optimized
hosted binary are tested separately.

A cancelled search has no match decision. If you drive this cursor with
[`find_at_cancellable`](../guide.md#cancelling-a-search), handle
`Err(Cancelled)` separately. Calling `miss()` permanently ends the pass.
The proof gives no bound on cancellation latency or retries.
