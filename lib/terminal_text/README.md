# rattle_terminal_text

Measure a cluster before placing it on a row. Clean untrusted labels before adding any terminal styling.

```rattle
#![dialect(Rust)]
use rattle_terminal_text::{place, printable};

fn main() {
    let label: String = "a\x1b[31m".chars().map(printable).collect();
    assert_eq!(label, "a␛[31m");
    assert_eq!(place(7, 2, 8), (true, false, 2));
}
```

Add `//lib/terminal_text:rattle_terminal_text` and `@rattle//library/std` to `deps`. Use `place(used, width, limit)` with [grapheme clusters](../grapheme/README.md) and [column widths](../width/README.md). A cluster wider than a fresh row needs a one-cell substitute. Zero budget disables output. The [Mermaid canvas](../mermaid/src/canvas.rt) uses these decisions for its final line breaks.

## Wrap labels without splitting emoji

Add `//lib/grapheme:rattle_grapheme` and `//lib/width:rattle_width` for this example. Sanitize the label first, since the displayed replacement can have a different width. Break before a cluster that fits only on a new row. Replace a cluster only if it cannot fit on an empty row.

```rattle
#![dialect(Rust)]
use rattle_grapheme::graphemes;
use rattle_terminal_text::{place, printable};
use rattle_width::width;

fn wrap(label: &str, columns: usize) -> String {
    if columns == 0 {
        return String::new()
    }
    let clean: String = label.chars().map(printable).collect();
    let mut output = String::new();
    let mut used = 0;
    for cluster in graphemes(&clean) {
        let (line_break, replace, next) = place(used, width(cluster), columns);
        if line_break {
            output.push('\n');
        }
        output.push_str(if replace { "?" } else { cluster });
        used = next;
    }
    output
}

fn main() {
    assert_eq!(wrap("Go👩🏽\u{200d}🔬!", 3), "Go\n👩🏽\u{200d}🔬!");
    assert_eq!(wrap("A界", 1), "A\n?");
    assert_eq!(wrap("a\tb\n", 4), "a b␊");
    assert!(wrap("Q", 0).is_empty());
}
```

For a multi-line document, split the intended line endings before passing each line through this function. Only the application should add real line breaks or styling escapes.

## Checked properties

- [Labels](proofs/Labels.antt) exclude C0, DEL, C1, directional controls and Unicode line separators. Cleaning preserves scalar count, leaves ordinary scalars unchanged and composes across fragments. A second pass makes no further changes.
- [Columns](proofs/Columns.antt) stay within budget even on saturated machine integers. For any sequence of widths that individually fit a fresh positive-width row, no cluster is replaced. The sum of occupied row widths equals the sum of the original widths, including the starting column.
- [Mutations](mutations.txt) break the runtime code and, in one case, its specification too. `bazelisk test //lib/terminal_text:all` checks both the original proofs and rejection of those changes.

## Caveats / Unsupported

These are scalar and column-transition proofs. The caller chooses grapheme boundaries, supplies measured widths and emits the selected text. The proofs do not cover terminal emulators, font shaping, escape sequences deliberately emitted by an application, or arbitrary Unicode spoofing. Interpret intended newlines and tabs separately.
