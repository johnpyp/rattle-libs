# rattle_search_regex

Shorten ticket references while scanning a log. Smart case lets
a lowercase query match `TICKET-42`. The named group supplies the numeric ID.

```rattle
#![dialect(Rust)]
use rattle_search::{Matcher, Searcher, sinks};
use rattle_search_regex::RegexMatcherBuilder;

fn main() {
    let find = RegexMatcherBuilder::new()
        .case_smart(true)
        .word(true)
        .line_terminator(Some(b'\n'))
        .build(r"ticket-(?P<id>\d+)").unwrap();
    let input = b"skip\nTICKET-42\n";
    let mut sink = sinks::Bytes(|line: u64, bytes: &[u8]| {
        assert_eq!(line, 2);
        assert_eq!(find.replace_all(bytes, b"#$id").unwrap(), b"#42\n");
        Ok(true)
    });
    let stats = Searcher::new().search_slice(&find, input, &mut sink).unwrap();
    assert_eq!(stats.matches, 1);
}
```

Add `//lib/search/regex:rattle_search_regex`, [`//lib/search:rattle_search`](../README.md)
and `@rattle//library/std` to your target. The adapter uses [native Rattle regex](../../regex/README.md).

## Search names literally

Build one matcher from a list of package names. Here the dot and brackets
are literal characters, and the whole line must match. Use `build_many`
instead when each supplied string is a regular expression.

```rattle
#![dialect(Rust)]
use rattle_search::{Options, search_slice};
use rattle_search_regex::RegexMatcherBuilder;

fn main() {
    let names = RegexMatcherBuilder::new()
        .whole_line(true)
        .line_terminator(Some(b'\n'))
        .build_literals(&["serve.dev", "build[0]"]).unwrap();
    let data = b"serveXdev\nserve.dev\nbuild0\nbuild[0]\n";
    let mut lines = Vec::new();
    search_slice(&names, data, &Options::default(), |record| {
        lines.push(record.line_number);
        Ok(true)
    }).unwrap();
    assert_eq!(lines, [2, 4]);
}
```

## Find a block spanning two lines

The matcher controls how `^` and `$` work. The searcher separately decides
whether a hit may cross records. Here the explicit newline in the pattern
joins a failed job to its preceding identifier.

```rattle
#![dialect(Rust)]
use rattle_search::{Options, search_slice};
use rattle_search_regex::RegexMatcherBuilder;

fn main() {
    let failed = RegexMatcherBuilder::new()
        .multi_line(true)
        .build(r"^job=(\d+)\nstate=failed$").unwrap();
    let options = Options { multiline: true, ..Options::default() };
    let log = b"job=1\nstate=ok\njob=2\nstate=failed\n";
    let stats = search_slice(&failed, log, &options, |row| {
        assert_eq!((row.line_number, row.line_count), (3, 2));
        assert_eq!(row.bytes, b"job=2\nstate=failed\n");
        Ok(true)
    }).unwrap();
    assert_eq!((stats.matches, stats.matched_lines), (1, 2));
}
```

## Set record boundaries

`RegexMatcher::new` accepts any supported regex. `new_line_matcher` forbids
literal LF and removes it from classes. Use `multi_line(true)` for line
anchors. `crlf(true)` changes how anchors and dot handle line breaks.
Choose which record separators to exclude independently, in either order.

| Records | Matcher setting |
| --- | --- |
| LF | `line_terminator(Some(b'\n'))` |
| CRLF | `exclude_line_terminator(LineTerminator::crlf())` |
| NUL | `line_terminator(Some(0))` |
| Cross-record | `line_terminator(None)` (default) |

If you already have search options, pass `options.line_terminator()` to
`exclude_line_terminator`. For cross-record matching also enable
`SearcherBuilder::multi_line(true)`.

`build_many` scopes inline flags to each alternative. `build_literals` quotes
metacharacters. `word(true)` excludes adjacent word characters even for a
pattern like `-2`. `whole_line(true)` takes precedence. Empty lists match
nothing. `RegexMatcher::from_regex` reuses a compiled byte regex and
`with_captures(false)` skips group allocation. See [builder options](src/lib.rt)
and [tests](src/tests.rt).

## Caveats / Unsupported

- The [native engine](../../regex/README.md#caveats--unsupported) omits
  backreferences and lookaround. Use the [PCRE2 adapter](../pcre2/README.md)
  for those constructs.
- Line exclusion supports ASCII delimiters. A fixed separator must agree
  with the searcher's `LineTerminator`. Excluding CRLF forbids both bytes,
  including a lone CR. To search CRLF text inside NUL-delimited records,
  combine `crlf(true)` with `line_terminator(Some(0))`.
- In cross-record searches, a NUL record boundary does not create a new
  `^` or `$` position for an LF-anchored pattern. With a match limit,
  [selection and capture reporting](src/tests.rt) can see different
  anchor positions because selection resumes on the remaining suffix.
- Smart case examines the combined expression. An uppercase literal in
  any alternative disables automatic case folding across the alternatives.
  Explicit case settings and inline flags still apply.
