# rattle_width

Count display columns in plain text. Add `//lib/width:rattle_width` and `@rattle//library/std` to your Bazel target.

```rattle
#![dialect(Rust)]
use rattle_width::{UnicodeWidthChar, UnicodeWidthStr, char_iter_width};

fn main() {
    let title = "a\u{301}文👩🏾\u{200d}🔬";
    assert_eq!(title.width(), 5);
    assert_eq!(char_iter_width("文".chars().chain(title.chars())), 7);
    assert_eq!('¡'.width(), Some(1));
    assert_eq!("¡".width_cjk(), 2);
    assert_eq!('\n'.width(), None);
}
```

`width(text)` and `width_cjk(text)` are also free functions. The latter treats East Asian ambiguous characters as wide. Both account for joining, variation selectors and emoji sequences without allocating. The iterator versions accept double-ended character streams.

Measure the visible text of each line. Handle tabs, ANSI controls and line breaks first. A control character measured alone returns `None`, while inside a string it counts as one column, including a CRLF pair. Actual display depends on the terminal and font. For splitting at a cursor boundary, use [grapheme clusters](../grapheme/README.md).

## Align a status column

A table can mix ASCII, CJK text and decomposed accents. Measure the visible label before adding styling and use spaces to fill the remaining cells. `saturating_sub` keeps an unusually long label from underflowing the padding calculation.

```rattle
#![dialect(Rust)]
use rattle_width::width;

fn status(label: &str, state: &str) -> String {
    let pad = 6usize.saturating_sub(width(label));
    format!("{label}{} | {state}", " ".repeat(pad))
}

fn main() {
    assert_eq!(status("東京", "ready"), "東京   | ready");
    assert_eq!(status("Cafe\u{301}", "busy"), "Cafe\u{301}   | busy");
    assert_eq!(status("long job", "done"), "long job | done");
}
```

## Fit a label without cutting a joined emoji

Add `//lib/grapheme:rattle_grapheme` to find candidate byte boundaries. This version measures the whole candidate, including the ellipsis. It favors exact measurement over speed on short labels, since adjacent characters can change each other's width.

```rattle
#![dialect(Rust)]
use rattle_grapheme::grapheme_indices;
use rattle_width::{char_iter_width, width};

fn fit(label: &str, columns: usize) -> String {
    if width(label) <= columns {
        return label.to_owned()
    }
    for (end, _) in grapheme_indices(label).rev() {
        let prefix = &label[..end];
        if char_iter_width(prefix.chars().chain("…".chars())) <= columns {
            return format!("{prefix}…")
        }
    }
    String::new()
}

fn main() {
    assert_eq!(fit("A👩🏽\u{200d}🔬 data", 4), "A👩🏽\u{200d}🔬…");
    assert_eq!(fit("A👩🏽\u{200d}🔬 data", 3), "A…");
    assert_eq!(fit("東京", 0), "");
}
```

For long lists of UI labels, [`rattle_tui::text::ellipsize`](../tui/README.md#layout-and-text) offers a ready-made clipping helper.

Ported from [unicode-width 0.2.3](https://docs.rs/crate/unicode-width/0.2.3/source/) with Unicode 18.0 tables. See [MIT](LICENSE-MIT), [Apache-2.0](LICENSE-APACHE) and [Unicode](LICENSE-UNICODE). `bazelisk test //lib/width:all` covers every Unicode scalar and the 3,972 components and fully qualified sequences from [emoji-test.txt](https://www.unicode.org/Public/18.0.0/emoji/emoji-test.txt).

## Caveats / Unsupported

This is a Unicode text measure. It does not emulate cursor movement, tabs, ANSI escape sequences or font shaping in a specific terminal. Measure each visible line after interpreting controls, and segment before clipping when a complete grapheme matters. A stream that cannot be iterated backward must retain its unfinished text before measuring it.
