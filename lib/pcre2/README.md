# rattle_pcre2

Find consecutive duplicate words with a named capture and backreference. Search byte slices directly, including data with embedded NULs.

```rattle
#![dialect(Rust)]

use rattle_pcre2::{Error, bytes::RegexBuilder};

fn main() -> Result<(), Error> {
    let duplicate = RegexBuilder::new()
        .ucp(true)
        .caseless(true)
        .jit_if_available(true)
        .build(r"\b(?<word>\w+)\s+\k<word>\b")?;

    let text = "The the owl said π π.";
    let mut words = Vec::new();
    for result in duplicate.captures_iter(text.as_bytes()) {
        words.push(result?.name("word").unwrap().as_bytes());
    }
    assert_eq!(words, vec!["The".as_bytes(), "π".as_bytes()]);
    Ok(())
}
```

Add `//lib/pcre2:rattle_pcre2` and `@rattle//library/std` to `deps`. Set `cc_deps = []` and `proved = False` on the host binary. Install the PCRE2 8-bit development library, version 10.34 or newer with Unicode support. Run `bazelisk test //lib/pcre2:all`.

## Resume a search with its original context

A lookbehind can test text that precedes the search start. Keep the original
slice and pass a byte offset to `find_at`. Here the second scan starts at
the value of the second `id` field.

```rattle
#![dialect(Rust)]
use rattle_pcre2::{Error, bytes::Regex};

fn main() -> Result<(), Error> {
    let value = Regex::new(r"(?<=id=)\d+")?;
    let row = b"id=7 id=42";
    let hit = value.find_at(row, 8)?.unwrap();
    assert_eq!(hit.as_bytes(), b"42");
    assert_eq!((hit.start(), hit.end()), (8, 10));
    assert!(value.find(&row[8..])?.is_none());
    Ok(())
}
```

## Extract fields across many records

Allocate capture positions once for a batch. Group zero covers the complete
match. A group that didn't participate has no range. After a miss the
buffer contains no offsets from the previous record.

```rattle
#![dialect(Rust)]
use rattle_pcre2::{Error, bytes::Regex};

fn main() -> Result<(), Error> {
    let field = Regex::new(r"^([a-z]+)(?:=(\d+))?$")?;
    let mut slots = field.capture_locations();
    let mut values = Vec::new();
    for row in [b"port=8080".as_slice(), b"debug", b"bad!"] {
        if field.captures_read(&mut slots, row)?.is_some() {
            values.push(slots.get(2).map(|(lo, hi)| &row[lo..hi]));
        }
    }
    assert_eq!(values, [Some(b"8080".as_slice()), None]);
    assert_eq!(slots.get(0), None);
    Ok(())
}
```

For line numbers, context and replacement templates, reuse a compiled
program with [`rattle_search_pcre2`](../search/pcre2/README.md).

## Choose a matching mode

| Builder | Behavior |
| --- | --- |
| `RegexBuilder::new()` | Raw bytes. `.` consumes one byte except at a line break. |
| `.utf(true)` | UTF-8 code points. An invalid subject returns a match error. |
| `.ucp(true)` | UTF-8 with Unicode classes and boundaries. Invalid sequences separate searchable fragments. |

For a mixed byte stream, choose deliberately whether a damaged byte should
be searchable as data, stop the scan or separate searchable words.

```rattle
#![dialect(Rust)]
use rattle_pcre2::{Error, ErrorKind, bytes::{Regex, RegexBuilder}};

fn main() -> Result<(), Error> {
    let data = b"\xffready";
    assert!(Regex::new(r"\xFF")?.is_match(data)?);

    let strict = RegexBuilder::new().utf(true).build(".")?;
    assert_eq!(strict.find(data).unwrap_err().kind(), &ErrorKind::Match);

    let words = RegexBuilder::new().ucp(true).build(r"\w+")?;
    assert_eq!(words.find(data)?.unwrap().as_bytes(), b"ready");
    Ok(())
}
```

`Regex::new(pattern)` uses the default builder. Use `escape(text)` for a literal in a regular, non-extended pattern. Offsets are always byte positions.

- `find_at(bytes, start)` and `captures_at(bytes, start)` preserve the original context for anchors and lookbehind. An out-of-bounds start returns an error.
- `get(0)` is the whole match. `get(i)` and `name(key)` return `None` for absent groups. A matched empty group has equal start and end. Reuse `capture_locations()` with `captures_read_at` to avoid allocating offsets on each success.
- Clones share immutable compiled code. Concurrent searches use separate workspaces. `jit_if_available(true)` permits fallback and `jit(true)` requires successful JIT compilation.

## Share limits across searches

Use one `MatchBudget` per request when several expressions check its fields.
Each `MeteredRegex` is reusable across requests. Both matches and misses
draw from the caller's allowance.

```rattle
#![dialect(Rust)]
use rattle_pcre2::{Error, MatchBudget, bytes::RegexBuilder};
use std::time::Duration;

fn main() -> Result<(), Error> {
    let mut builder = RegexBuilder::new();
    builder.utf(true)
        .nest_limit(64)
        .compiled_size_limit(64 * 1024)
        .match_limit(100_000)
        .depth_limit(512)
        .heap_limit(1024);
    let item = builder.build_metered(r"^item-[0-9]+$")?;
    let zone = builder.build_metered(r"^[A-Z]{2}$")?;

    let mut batch = MatchBudget::new(2_000_000, Duration::from_millis(100));
    assert!(item.is_match(b"item-42", &mut batch)?);
    assert!(!zone.is_match(b"UK2", &mut batch)?);
    assert!(batch.remaining_callouts() < 2_000_000);
    Ok(())
}
```

`match_limit` resets at each possible start position. A budget counts
automatic PCRE2 callouts across all positions and patterns. PCRE2 can
rule out some subjects without consuming a callout, even when none
remain. Every search still consumes CPU time. The interpreter
checks thread CPU time every 128 callouts and at the end, so this is a
sampled limit. Use `error.is_budget_exhausted()` to distinguish it from
a native match, depth or heap limit. An unavailable CPU clock also
exhausts the budget. `Ok(false)` always means a completed search.

Metered searches use the interpreter and private temporary storage.
`jit_if_available(true)` falls back, while `jit(true)` fails at build time.
`compiled_size_limit` checks the resulting program size before JIT.
Bound the source separately before compilation.

## Caveats / Unsupported

- The binding exposes the 8-bit matcher. Patterns must be `&str`, even in byte mode. Use a pattern such as `r"\xFF"` to match a non-UTF-8 byte in that mode. The API omits partial matching, substitution and user-supplied callout handlers.
- `javascript_escapes(true)` accepts `\uFFFF` and `\u{1F333}`. Combine it with `utf(true)` for non-ASCII code points. `allow_empty_class`, `match_unset_backref`, `dollar_endonly` and `never_backslash_c` are independent switches. These options alone do not implement JavaScript regular expressions. [JSON Schema](../jsonschema/guide.md#patterns-and-limits) also translates character classes and line terminators.
- `find_iter` and `captures_iter` return non-overlapping matches. After an empty match they advance one byte in raw mode or one character in UTF mode. A match error ends iteration after yielding the error.
- `match_limit(n)` bounds work per candidate starting position. `depth_limit(n)` and `heap_limit(kib)` apply to interpretation. `max_jit_stack_size(Some(bytes))` bounds the JIT stack. None imposes an elapsed-time deadline.
- A compiled JIT pattern can still use the interpreter. In UCP mode the wrapper forces this fallback when the subject ends with a malformed UTF-8 sequence.

See the [PCRE2 API](https://www.pcre.org/current/doc/html/pcre2api.html), [JIT semantics](https://www.pcre.org/current/doc/html/pcre2jit.html) and [Unicode modes](https://www.pcre.org/current/doc/html/pcre2unicode.html). The API adapts [rust-pcre2](https://github.com/BurntSushi/rust-pcre2) under its [MIT license](LICENSE-MIT).
