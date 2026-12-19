# Searching with rattle_regex

## Choose the result you need

The same operations work with `Regex` over `&str` and `bytes::Regex` over
`&[u8]`. Both use `&str` patterns. All positions are **byte offsets** and
all ranges have an exclusive end.

```rust
use rattle_regex::regex;

let name = regex!(r"(?<family>\pL+),\s*(?<given>\pL+)");
let input = "Díaz, Ana / Kim, Min";
for caps in name.captures_iter(input) {
    let (full, [family, given]) = caps.extract();
    println!("{full} -> {given} {family}");
}
```

| Goal | API |
| --- | --- |
| Parse once | `Regex::new`, `RegexBuilder::new`, `FromStr`, `TryFrom`, `regex!`, `bytes::regex!` |
| Quote a literal for use in a pattern | `escape` |
| Test existence | `is_match`, `is_match_at` |
| Stop as soon as success is known | `shortest_match`, `shortest_match_at` |
| Locate a match | `find`, `find_at`, `find_in`, `find_iter` → `Match` or `Matches` |
| Cancel an ongoing search | `find_at_cancellable`, `find_in_cancellable` → `Result<Option<Match>, Cancelled>` |
| Read groups | `captures`, `captures_at`, `captures_in`, `captures_iter` → `Captures` or `CaptureMatches` |
| Record group offsets | `capture_locations`, `captures_read`, `captures_read_at` → `CaptureLocations` |
| Inspect a pattern | `as_str`, `capture_names` → `CaptureNames`, `captures_len`, `static_captures_len` |
| Tokenize | `split`, `splitn` → `Split`, `SplitN` |
| Transform | `replace`, `replace_all`, `replacen` → `Cow` |
| Classify | `RegexSet`, `RegexSetBuilder` → `SetMatches` |

`find` uses leftmost-first priority. In `a|ab` the first alternative wins
on `ab`. A greedy quantifier tries to continue before stopping. A lazy
one tries to stop first. `shortest_match` may finish before the preferred
match has been decided. Use `find` if its exact endpoint matters.

`find_at(text, start)` keeps earlier input visible to assertions.
`find_in(text, start..end)` also bounds consumption while preserving context
on both sides. For example `r"\bcat"` fails in `"bobcat"` even when starting
at byte 3. Slicing the haystack first changes that answer.

Iterators yield non-overlapping matches and advance past empty matches.
The [checked cursor](progress/README.md) suppresses an empty match at the
end of a previously emitted span. It counts every search, including skipped
hits and misses, in its bound of one more call than the input byte length.
Text matches always start and end on scalar boundaries. Bytes searches can
return empty matches inside a multi-byte encoding. `splitn(hay, 0)` yields
no fields. `replacen(hay, 0, template)` replaces all occurrences.

## Cancelling a search

Both text and byte regexes can poll a borrowed callback while searching
one large input. Return `true` to stop. A deadline needs no helper thread.

```rust
use rattle_regex::{bytes, Cancelled};
use std::time::{Duration, Instant};

let log = b"successful build\n".repeat(50_000);
let deadline = Instant::now() + Duration::from_millis(25);
let re = bytes::regex!(r"(?m)^ERROR:");
match re.find_at_cancellable(&log, 0, || Instant::now() >= deadline) {
    Ok(Some(hit)) => println!("First error at byte {}", hit.start()),
    Ok(None) => println!("No errors"),
    Err(Cancelled) => println!("Search interrupted"),
}
```

Use `find_in_cancellable(hay, start..end, cancelled)` to limit the range.
Polling retains the whole input for anchors, word boundaries and matches
spanning multiple checks. Cancellation discards tentative matches and
leaves the compiled regex reusable.

The callback runs synchronously on entry and after batches of scan or
automaton work. Keep it quick. Poll frequency is an implementation detail,
so a deadline cannot guarantee an exact return time. These two methods
cover a single search. Compilation, iterators, replacements and regex sets
have no built-in cancellation callback.

## Captures and replacement

`Match` exposes `start`, `end`, `range`, `len`, `is_empty` and `as_str`
(or `as_bytes`). Each match borrows its input. `Captures::get_match()`
returns group 0. `get(index)` and `name(key)` return `None` for missing
and nonparticipating groups. `iter()` returns a `SubCaptureMatches`
including group 0, with one optional entry per group.

Use `caps[1]` or `caps["name"]` for required groups. Rattle indexing returns
a borrowed slice directly. It panics if the group is absent.
`extract::<N>()` requires `static_captures_len() == Some(N + 1)`. This
counts participating groups even when different alternatives fill different
group numbers. Optional captures can make the number variable.

```rust
use rattle_regex::{regex, Captures, NoExpand};

let re = regex!(r"(?<amount>\d+) USD");
assert_eq!(re.replace("42 USD", "$$$amount").as_ref(), "$42");
assert_eq!(re.replace("42 USD", NoExpand("$0")).as_ref(), "$0");
let label = |caps: &Captures<'_>| format!("USD {}", caps["amount"]);
assert_eq!(re.replace_all("42 USD", label).as_ref(), "USD 42");
```

`$0`, `$1` and `$name` interpolate groups. `$$` emits a dollar sign.
A bare reference consumes the longest ASCII alphanumeric or underscore
name. Write `${name}` before adjacent text. Missing groups expand to empty
text. `Captures::expand` appends to a `String` or `Vec<u8>`. A `Replacer`
may implement `replace_append` and optionally `no_expansion`. Use
`by_ref()` to wrap stateful implementations in `ReplacerRef` for reuse.

## Pattern sets

```rust
use rattle_regex::RegexSet;

let topics = RegexSet::new(["history", "poetry", "art"])?;
let hits = topics.matches("poetry and history");
assert!(hits.matched(1));
assert_eq!(hits.iter().collect::<Vec<_>>(), vec![0, 1]);
```

`RegexSet::new` accepts any iterator of patterns. `empty`, `len`, `is_empty`
and `patterns` describe the set. `is_match` and `is_match_at` allow early
exit. `matches` and `matches_at` identify every matching pattern, including
overlapping or identical ones. `matches_read_at` sets matching entries in
a caller-supplied boolean slice. Clear it for a fresh result.

`SetMatches::matched_any`, `matched_all` and `matched(index)` test membership.
`len` counts all patterns in the set. `iter()` and `into_iter()` return
`SetMatchesIter` and `SetMatchesIntoIter` in declaration order. Both can
be reversed.

## Syntax and options

| Construct | Meaning |
| --- | --- |
| `.`, `[a-z]`, `[^a]`, `[[:alpha:]]` | One scalar, range, negation, ASCII class |
| `[\pL&&\p{Greek}]`, `[a-z--aeiou]`, `[a-c~~b-d]` | Class intersection, difference, symmetric difference |
| `\w`, `\d`, `\s`, `\p{Script=Greek}`, `\P{Letter}` | Unicode classes and negation |
| `\xHH`, `\x{...}`, `\uHHHH`, `\UHHHHHHHH` | Hexadecimal escapes |
| `^`, `$`, `\A`, `\z` | Start and end, with absolute variants |
| `\b`, `\B`, `\<`, `\>` | Word boundary, its inverse, word start and end |
| `\b{start}`, `\b{end}`, `\b{start-half}`, `\b{end-half}` | Directional and one-sided assertions |
| `(x)`, `(?<name>x)`, `(?P<name>x)`, `(?:x)` | Numbered, named and noncapturing groups |
| `x*`, `x+`, `x?`, `x{n}`, `x{n,}`, `x{n,m}` | Repetitions, with trailing `?` to flip greed |

`RegexBuilder` and `RegexSetBuilder` accept the same options. Inline flags
can be scoped, combined and disabled, as in `(?im-s:...)`.

| Flag | Builder option |
| --- | --- |
| `i` | `case_insensitive` using simple case folding |
| `m` | `multi_line` affecting `^` and `$` |
| `s` | `dot_matches_new_line` |
| `R` | `crlf` treating CR and LF as line breaks and preserving CRLF pairs |
| `U` | `swap_greed` |
| `x` | `ignore_whitespace` and `#` comments |
| `u` | `unicode`, enabled by default |

`line_terminator` defaults to LF. `octal(true)` opts into octal escapes.
Lookaround and backreferences are outside the Rust regex syntax.
Text mode rejects expressions that can match invalid UTF-8. Use
`bytes::Regex` with Unicode disabled for arbitrary bytes. Unicode mode uses
the bundled [Unicode 16 tables](unicode/README.md).

## Compatibility and limits

The port targets the high-level public API of Rust regex 1.13.2, including
the legacy `Locations`, `locations`, `pos`, `read_captures_at` and
`read_matches_at` aliases. Text and bytes share offset and membership
types. The lower-level regex-syntax and regex-automata APIs have separate
upstream packages.

- Rattle's string `Pattern` API receives input fragments. Use
  `text.match_indices(re.pattern(text))` with the **same slice** to
  preserve surrounding context. `into_searcher(text)` exposes a
  `RegexSearcher` yielding `SearchStep::Match`, `Reject` and `Done`.
- `RegexBuilder::build_pattern` reuses settings with a new expression.
  Record-oriented extensions include `case_smart`, `dot_terminator`,
  `exclude_line_terminator` and `ban_byte`. The last rejects explicit
  singleton matches. `exclude_crlf(false)` keeps exclusions limited to
  the configured separator even with CRLF-aware anchors, useful for
  NUL-delimited records containing text lines.
  `has_haystack_anchor`, `has_line_anchor` and
  `can_consume` support conservative search planning.
- A malformed pattern yields `Error::Syntax`, including a diagnostic.
  The default `nest_limit` is 250. A hard ceiling of 2,048 protects
  recursive compiler passes. `size_limit` defaults to 10 MiB for compiled
  automata. Exceeding it returns `Error::CompiledTooBig`. The estimate
  includes a UTF-8 byte transition budget for each Unicode class range.
  Exact thresholds can differ between implementations. A pure literal can
  bypass automaton construction. Limit the pattern input size separately
  for untrusted input.
- A prioritized Thompson machine handles general patterns. It merges
  threads at each input position and only tracks captures on request.
  Single searches take linear time in input length for a fixed pattern.
  An iterator can repeat scans of a long suffix and take quadratic time.
  Literal scans use SIMD candidate detection and a linear prefix-table
  fallback. A bounded ASCII DFA accelerates eligible patterns. Its
  `dfa_size_limit` defaults to 2 MiB. Setting it to zero disables the DFA.
  All engines are implemented in Rattle. Clones share immutable compiled
  programs and concurrent searches use independent scratch storage.
