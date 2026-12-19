# rattle_regex

Find books that match several topics, then reformat the author with named captures.

```rattle
#![dialect(Rust)]
use rattle_regex::{Error, RegexSet, regex};

fn main() -> Result<(), Error> {
    let topics = RegexSet::new([r"(?i)\bhistory\b", r"(?i)\bpoetry\b"])?;
    let author = regex!(r"^(?<family>[^,]+),\s*(?<given>[^:]+)");
    let record = "Díaz, Ana: A History of Poetry";
    assert!(topics.matches(record).matched_all());
    println!("{}", author.replace(record, "$given $family"));
    Ok(())
}
```

`bazelisk run //lib/regex/examples:catalog` prints `Ana Díaz: A History of Poetry`.
Add `//lib/regex:rattle_regex` and `@rattle//library/std` to your target.

## Compile the user's search

Use `regex!` for fixed patterns. Each call site compiles lazily once. For input
from a search box, `Regex::new(pattern)?` returns a compilation error you can
show to the user. A `RegexBuilder` lets related searches share settings.

```rattle
#![dialect(Rust)]
use rattle_regex::{Error, RegexBuilder};

fn main() -> Result<(), Error> {
    let mut builder = RegexBuilder::new(r"^\w+");
    builder.multi_line(true).case_insensitive(true);
    let first = builder.build()?;
    let surname = builder.build_pattern(r"\bdíaz\b")?;

    let names: Vec<_> = first.find_iter("Ana Díaz\nLee Jin")
        .map(|hit| hit.as_str()).collect();
    assert_eq!(names, ["Ana", "Lee"]);
    assert_eq!(surname.find("Ana Díaz").unwrap().range(), 4..9);
    assert!(builder.build_pattern("[").is_err());
    Ok(())
}
```

Offsets count UTF-8 bytes. The five bytes of `Díaz` include two for `í`.
For individual characters, [resolve a Unicode property](unicode/README.md)
once and reuse it.

## Read records that contain arbitrary bytes

A NUL-separated catalog can contain non-UTF-8 filenames. Use `bytes::Regex`
and turn Unicode off with `(?-u)`. Scope it to just part of a pattern with
`(?-u:...)` when other fields contain text.

```rattle
#![dialect(Rust)]
use rattle_regex::bytes;

fn main() {
    let re = bytes::regex!(r"(?-u)(?<record>[^\x00]+)\x00");
    let mut records = re.captures_iter(b"abc\0\xff123\0");
    assert_eq!(records.next().unwrap()["record"], b"abc");
    assert_eq!(records.next().unwrap()["record"], b"\xff123");
    assert!(records.next().is_none());
}
```

## Stop a scan when the query changes

Keep cancellation distinct from a completed search with no results. A
[cooperative search](guide.md#cancelling-a-search) polls a borrowed callback
even inside a long line. The compiled pattern stays reusable.

```rattle
#![dialect(Rust)]
use rattle_regex::{Cancelled, regex};
use std::sync::atomic::{AtomicBool, Ordering};

fn main() {
    let query = regex!(r"\bpoetry\b");
    let stale = AtomicBool::new(true);
    let search = |text| query.find_at_cancellable(text, 0, || stale.load(Ordering::Relaxed));
    assert_eq!(search("poetry"), Err(Cancelled));

    stale.store(false, Ordering::Relaxed);
    assert_eq!(search("history"), Ok(None));
    assert_eq!(search("modern poetry").unwrap().unwrap().range(), 7..13);
}
```

See the [API and syntax guide](guide.md), [runnable examples](examples/src/main.rt)
and [upstream compatibility tests](corpus/README.md). The target uses the
Rust dialect of Rattle and is tested with `bazelisk test //lib/regex/...`.

The [proved cursor](progress/README.md) bounds one iterator pass over `n`
bytes by `n + 1` matcher calls, even with repeated empty hits. It also checks
that the emitted spans and the gaps between them partition the input.

## Caveats / Unsupported

- This port covers the high-level [Rust regex 1.13.2](https://docs.rs/regex/1.13.2/regex/)
  API. It omits the separate `regex-syntax` and `regex-automata` APIs,
  including overlapping match spans. `RegexSet` reports pattern IDs.
- As in Rust regex, lookaround and backreferences are unsupported.
  Case folding uses Unicode 16 simple folds, so `ß` and `ss` stay distinct.
- In Rattle, `caps["name"]` already returns a borrowed slice. For string
  methods, pass the same input to the adapter, as in `text.find(re.pattern(text))`.
- Nesting defaults to 250 levels and is capped at 2,048. Compiled size
  estimates differ from Rust's. Pure literals can bypass the automaton
  budget, so cap untrusted pattern lengths separately.
- The DFA fast path handles ASCII. Other inputs can fall back to a slower
  matcher. Repeated searches with `find_iter` can take quadratic time.
- Only `find_at_cancellable` and `find_in_cancellable` poll a callback.
  Polling is cooperative, so a deadline has no guaranteed response time.
  Compilation, capture extraction, iteration, replacement and set searches
  have no built-in cancellation.
- The cursor proof assumes each search and callback returns. The hosted
  matcher, cancellation checks and replacement code are tested separately.

See the [regex](LICENSE-MIT), [ripgrep](LICENSE-ripgrep) and
[Unicode data](unicode/README.md) notices.
