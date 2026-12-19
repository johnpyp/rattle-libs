# Using rattle_search

## Implement a matcher

The only required operation is `find`. Return the leftmost match at or after
`start` using byte offsets into the complete input. The searcher validates
the ranges and handles repeated empty matches.

```rattle
#![dialect(Rust)]
use rattle_search::{Match, Matcher, Replacement};

struct Tag;

impl Matcher for Tag {
    fn find(&self, bytes: &[u8], start: usize) -> Result<Option<Match>, String> {
        let Some(rest) = bytes.get(start..) else { return Ok(None) };
        let Some(i) = rest.windows(2).position(|w| w[0] == b'#' && w[1].is_ascii_digit()) else {
            return Ok(None)
        };
        let at = start + i;
        Ok(Match::from_captures(2, |group| Some((at + group, at + 2))))
    }

    fn capture_count(&self) -> usize { 2 }
    fn capture_index(&self, name: &str) -> Option<usize> {
        (name == "digit").then_some(1)
    }
}

fn main() -> Result<(), String> {
    let source = b"#2 and #7";
    let rename = Replacement::new(b"task-$digit", &Tag);
    let hits = Tag.matches(source).collect::<Result<Vec<_>, _>>()?;
    let (text, updated) = rename.replace(source, &hits)?;
    assert_eq!(text, b"task-2 and task-7");
    assert_eq!(updated[1].bytes(&text), Some(b"task-7".as_slice()));
    Ok(())
}
```

- `Match::new(start, end)` suffices for a matcher with no extra groups.
  `get(0)` always denotes the whole match. Unmatched groups have no range.
- `matches_at`, `find_iter`, `try_find_iter`, `replace` and `replace_all` all
  share the same nonoverlapping cursor. Override `next_empty` if a byte step
  could put the next search inside a character.
- `Replacement` compiles `$1`, `$name`, `${braced}` and `$$`. Unknown names
  and absent captures expand to empty bytes. Use `replace` for text and
  updated spans, or `expand` to append a single replacement to a buffer.
- For faster scanning, declare an exact `line_terminator` or a conservative
  `non_matching_bytes` set. `line_independent` must also account for anchors
  and lookarounds. A `LineMatchKind::Candidate` is checked against its line.
  A `Confirmed` location guarantees a positive line. Neither may skip an
  earlier matching line. [Matcher contracts](src/matcher.rt) have details.

## Handle typed events

A sink can preserve its own error type, request an early stop and observe the
final counts. `begin` sees the effective options. The searcher calls `finish`
after normal completion or a requested stop. Errors propagate immediately.

```rattle
#![dialect(Rust)]
use rattle_search::{Literal, Record, SearcherBuilder, Sink, Stats};

#[derive(Default)]
struct First {
    offset: Option<u64>,
    finished: bool,
}

impl Sink for First {
    type Error = &'static str;

    fn matched(&mut self, r: Record<'_>) -> Result<bool, Self::Error> {
        let hit = r.matches.first().ok_or("enable match collection")?;
        self.offset = Some(r.offset + hit.start as u64);
        Ok(false)
    }

    fn finish(&mut self, stats: &Stats) -> Result<(), Self::Error> {
        self.finished = stats.stopped;
        Ok(())
    }
}

fn main() {
    let mut sink = First::default();
    let mut search = SearcherBuilder::new().line_number(false).build();
    search.search_reader(&Literal(b"!"), &b"abc\nx!\n"[..], &mut sink).unwrap();
    assert_eq!(sink.offset, Some(5));
    assert!(sink.finished);
}
```

`SearchError` separates `Config`, `Io`, `Matcher` and `Sink` failures. Reuse a
`Searcher` per worker. Clones copy configuration and start with empty buffers.
Call `release_buffers()` after a particularly large input.

## Selection and limits

| Setting | Behavior |
| --- | --- |
| `line_terminator` | LF by default. `LineTerminator::crlf()` accepts bare LF too. `LineTerminator::byte(0)` handles NUL-separated data. A matcher with a different fixed separator is rejected. |
| `before_context`, `after_context` | Overlapping windows emit each line once. `context_break` and `record.gap` identify separate windows. `passthru` delivers every other record as context. |
| `multi_line` | A hit spanning lines selects every touched line. Overlapping and adjacent selections coalesce. Independent patterns can use the streaming line path. |
| `invert_match` | Select the complementary lines. A selected line has no hits. Positive context can still have highlights. |
| `max_matches` | Counts selected lines in line mode and qualifying matches in multiline mode. Trailing context can contain additional matches. |
| `collect_matches(false)` | Count selected records and lines without recovering spans. `stats.matches` remains zero. |
| `max_bytes` | Limit source bytes before transcoding. Positions refer to bytes actually searched. |
| `heap_limit` | Bound retained input for split records and pending context. A multiline reader needs space for its entire bounded input. Capture storage and caller-owned sink memory are separate. |

The fast inverted path finds a whole run up to the next positive delimiter.
As in grep-searcher, `stop_on_nonmatch` switches to individual tests **after**
that delimiter. A before-context window can still be owed there after the
match limit. In multiline mode an empty match at the end of a terminated
input can produce before-context on its own, with zero matched lines. These edge cases and `bytes_searched` can depend on read
boundaries. See [streaming examples](src/tests/streaming.rt).

## Input contracts

Readers retry interruptions and deliver complete lines without waiting for
EOF. `Binary::Quit(byte)` stops at the first read containing a marker.
`Binary::Convert(byte)` records the first marker offset and replaces every
marker in streamed data with the terminator. Borrowed slices and buffered
multiline inputs remain unchanged. They check the first 64 KiB and each
delivered record. Choose a streaming reader to check every chunk.

`Record::number()` returns `None` with line numbering disabled. In line mode
a context-sensitive matcher can inspect the preceding read window to recover
capture offsets. In multiline mode, offsets stay relative to each emitted
block, and groups outside that block are unavailable.

## Relationship to ripgrep 16

This port combines [grep-matcher](https://github.com/BurntSushi/ripgrep/tree/16.0.0/crates/matcher)
and [grep-searcher](https://github.com/BurntSushi/ripgrep/tree/16.0.0/crates/searcher)
in one byte-oriented library. It returns capture slots with each `Match`,
uses a single borrowed `Record` for matches and context, and returns `Stats`
directly. Matcher errors carry text. Sink errors remain typed. The separate
[IO adapter](io/README.md) owns text decoding and file mapping. The
[regex adapter](regex/README.md) provides both linear and bounded matching.
You can also use the searcher with a byte literal or your own matcher.
The Rattle APIs have their own signatures and buffer management.
Adapted code carries the upstream [MIT license](LICENSE-MIT).
