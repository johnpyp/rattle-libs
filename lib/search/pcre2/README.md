# rattle_search_pcre2

Remove a repeated word only when the pair ends in an exclamation mark.
The backreference checks the second word and the lookahead keeps the
punctuation outside the replacement.

```rattle
#![dialect(Rust)]
use rattle_search::Matcher;
use rattle_search_pcre2::RegexMatcherBuilder;

fn main() {
    let repeated = RegexMatcherBuilder::new()
        .ucp(true)
        .jit_if_available(true)
        .match_limit(100_000)
        .build(r"(?P<word>\w+)\s+\1(?=!)").unwrap();
    let output = repeated.replace_all(b"go go! go home!", b"$word").unwrap();
    assert_eq!(output, b"go! go home!");
}
```

Add `//lib/search/pcre2:rattle_search_pcre2`, [`//lib/search:rattle_search`](../README.md)
and `@rattle//library/std` to your target. Set `cc_deps = []` and `proved = False`
on the hosted executable and install the [PCRE2 8-bit library](../../pcre2/README.md).

## Select a line by checking the next one

List the service names immediately followed by a failure. The matcher
uses multiline anchors and a lookahead. The searcher allows the matcher
to inspect the whole input, while only the line containing the name
becomes a selected record.

```rattle
#![dialect(Rust)]
use rattle_search::{Options, search_slice};
use rattle_search_pcre2::RegexMatcherBuilder;

fn main() {
    let failed = RegexMatcherBuilder::new()
        .multi_line(true)
        .build(r"^service=\w+(?=\nstate=down$)").unwrap();
    let log = b"service=api\nstate=up\nservice=cache\nstate=down\n";
    let options = Options { multiline: true, ..Options::default() };
    let stats = search_slice(&failed, log, &options, |row| {
        assert_eq!(row.line_number, 3);
        assert_eq!(row.bytes, b"service=cache\n");
        Ok(true)
    }).unwrap();
    assert_eq!(stats.matched_lines, 1);
}
```

## Keep matcher failures distinct from empty results

Reuse an existing [compiled program](../../pcre2/README.md) by passing it
to `RegexMatcher::from_regex`. Add `//lib/pcre2:rattle_pcre2` for this
example. A strict UTF-8 matcher rejects malformed input. A valid line
with no match simply yields zero hits.

```rattle
#![dialect(Rust)]
use rattle_pcre2::bytes::RegexBuilder;
use rattle_search::{Options, SearchError, search_slice};
use rattle_search_pcre2::RegexMatcher;

fn main() {
    let program = RegexBuilder::new().utf(true).build(r"\d+").unwrap();
    let matcher = RegexMatcher::from_regex(program).with_captures(false);
    let scan = |data: &[u8]| search_slice(&matcher, data, &Options::default(), |_| Ok(true));
    assert_eq!(scan(b"none\n").unwrap().matches, 0);
    assert!(matches!(scan(b"\xff\n"), Err(SearchError::Matcher(_))));
    assert_eq!(scan(b"job=12\n").unwrap().matches, 1);
}
```

## Tune the matcher

`build_many` scopes each alternative. `build_literals` quotes metacharacters.
Use `case_insensitive(true)` to fold case or `case_smart(true)` to recognize
unescaped uppercase characters. `crlf(true)` changes the engine's line breaks.
Use `dot_matches_new_line(true)` to match those breaks with dot. The searcher
selects record boundaries. `whole_line` takes priority over `word`.
`RegexMatcher::from_regex` reuses compiled PCRE2 programs, including those
with leading engine directives. Set
`with_captures(false)` when only whole-match offsets matter.

Byte mode is the default. `utf(true)` enables strict UTF-8, and `ucp(true)`
enables Unicode properties and tolerant matching around malformed bytes.
Offsets remain byte offsets. Empty matches advance by one scalar in UTF mode
by default. Use `with_byte_step(true)` for grep-style byte offsets in tolerant
UCP mode. Interior offsets in strict UTF mode can yield a matcher error.
Keep `jit_if_available(true)` for fallback, or use `jit(true)` to require JIT.
The [builder](src/lib.rt) also accepts stack, nesting, match, heap and depth
limits. Runtime failures propagate through the searcher's matcher error.

## Caveats / Unsupported

- PCRE2 is a system dependency. JIT availability and behavior can vary
  with the linked version. The [binding](../../pcre2/README.md) uses the
  interpreter when tolerant UTF input ends on a malformed scalar. For
  example, a word-bounded `o?` on `b"a\xff"` can give different results
  from JIT-enabled ripgrep at the final byte.
- Multiline searches with this adapter buffer the entire reader through
  EOF or the configured byte limit, even for simple patterns. Nested
  backtracking can be costly. PCRE2 resource limits provide no time limit.
- The API has no unchecked UTF mode. Search reports runtime failures as
  `SearchError::Matcher(String)`. For the underlying PCRE2 error, use
  `matcher.as_regex().find_at(bytes, start)`.
