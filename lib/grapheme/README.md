# rattle_grapheme

Split UTF-8 text into graphemes, words or sentences. Add `//lib/grapheme:rattle_grapheme` and `@rattle//library/std` to your Bazel target.

```rattle
#![dialect(Rust)]
use rattle_grapheme::{UnicodeSegmentation, prefix};

fn main() {
    let text = "A\u{301}🇹🇼 can't wait. Go!";
    assert_eq!(prefix(text, 2), "A\u{301}🇹🇼");
    assert_eq!(text.grapheme_indices(true).nth(1), Some((3, "🇹🇼")));
    assert_eq!(text.unicode_word_indices().nth(1), Some((12, "can't")));
    assert_eq!(text.unicode_sentences().last(), Some("Go!"));
}
```

The iterators borrow slices of the original input. Indices are byte offsets. Grapheme and word iterators also run backwards.

- `graphemes(true)` selects extended clusters. Pass `false` for legacy clusters. The free functions `graphemes(text)`, `grapheme_indices(text)`, `prefix` and `is_boundary` use extended clusters.
- `unicode_words()` and `unicode_sentences()` keep segments containing an alphabetic or numeric character. To retain every segment, including punctuation and whitespace, use `split_word_bounds()` and `split_sentence_bounds()`. Their indexed forms are `split_word_bound_indices()` and `split_sentence_bound_indices()`.
- `byte_indices` and `prefix_bytes` accept arbitrary bytes. Each malformed UTF-8 subpart forms its own cluster and keeps its original bytes.

## Read text delivered in fragments

A chunk ending after `👩` may still be followed by a skin tone, joiner and microscope. Keep one `Segmenter` for the entire stream. Emit the previous cluster when the next one starts, then flush the last cluster at end of input.

```rattle
#![dialect(Rust)]
use rattle_grapheme::Segmenter;

fn clusters(parts: &[&str]) -> Vec<String> {
    let mut state = Segmenter::new();
    let mut current = String::new();
    let mut ready = Vec::new();
    for part in parts {
        for ch in part.chars() {
            if state.push(ch) && !current.is_empty() {
                ready.push(std::mem::take(&mut current));
            }
            current.push(ch);
        }
    }
    if !current.is_empty() {
        ready.push(current);
    }
    ready
}

fn main() {
    let parts = ["e", "\u{301}👩", "🏽\u{200d}", "🔬!"];
    assert_eq!(clusters(&parts), ["e\u{301}", "👩🏽\u{200d}🔬", "!"]);
    assert!(clusters(&[]).is_empty());
}
```

## Keep the original bytes of a log excerpt

For a byte stream with malformed UTF-8, preserve the bytes and decode only when building the preview. Offsets still identify locations in the original log.

```rattle
#![dialect(Rust)]
use rattle_grapheme::{byte_indices, prefix_bytes};

fn main() {
    let log = b"e\xcc\x81\xff!";
    let excerpt = prefix_bytes(log, 2);
    assert_eq!(excerpt, b"e\xcc\x81\xff");
    assert_eq!(String::from_utf8_lossy(excerpt), "e\u{301}�");
    let offsets: Vec<_> = byte_indices(log).map(|(at, _)| at).collect();
    assert_eq!(offsets, [0, 3, 4]);
}
```

## Move through a chunked document

For random access, create a `GraphemeCursor::new(offset, total_len, true)` and call `is_boundary`, `next_boundary` or `prev_boundary` with a chunk and its starting byte offset. On `PreContext(end)`, call `provide_context` with a nonempty chunk ending exactly at `end`, then retry. On `NextChunk` or `PrevChunk`, retry with the adjacent chunk.

## Compatibility and tests

The API follows [unicode-segmentation 1.13.3](https://docs.rs/unicode-segmentation/1.13.3/unicode_segmentation/) with `UnicodeSegmentation<'a>` implemented for `&'a str`. `UNICODE_VERSION` remains a string and `UNICODE_VERSION_TUPLE` exposes `(17, 0, 0)`.

`bazelisk test //lib/grapheme:all` runs offline with all 766 grapheme, 1,944 word and 512 sentence [Unicode 17.0 test cases](https://www.unicode.org/Public/17.0.0/ucd/auxiliary/). Run `python3 lib/grapheme/unicode/generate.py --check` to verify the checked-in tables and fixtures. Supply an unpacked UCD directory for offline generation. Omit `--check` to regenerate.

The upstream API and examples are available under [MIT](LICENSE-MIT) or [Apache-2.0](LICENSE-APACHE). The data and derived tables carry the [Unicode License v3](LICENSE-UNICODE).

## Caveats / Unsupported

- When buffering an unfinished cluster, set an input limit for untrusted streams. A run of combining marks can extend a single cluster indefinitely.
- The default [Unicode rules](https://www.unicode.org/reports/tr29/tr29-47.html) have no language-specific dictionaries or abbreviation lists. For example, `"Mr. Fox jumped."` splits into `"Mr. "` and `"Fox jumped."`.
- Word and sentence iterators need a contiguous `&str`. Sentence iteration is forward only. Grapheme cursor offsets and chunk edges must fall on UTF-8 scalar boundaries.
- Upstream forward and reverse word iterators can disagree around a zero-width joiner. Both directions here keep `"\u{200d}ℹa"` together under rules WB3c and WB5. The upstream forward iterator splits before `a`.
- Grapheme counts do not predict terminal columns. Use [rattle_width](../width/README.md) for display width.
