# Rendering Markdown in a terminal

```rattle
#![dialect(Rust)]
use rattle_markdown::{Renderer, Row, Terminal, parse};

fn refresh(view: &Renderer, screen: &mut Vec<Row>) {
    let first = view.first_changed_row();
    screen.truncate(first);
    screen.extend(view.rows_from(first).cloned());
}

fn main() {
    let terminal = Terminal::ansi(72);
    let mut view = Renderer::new(terminal.clone());
    let mut screen = Vec::new();
    let input = "Build **complete**.\n\nSee [logs](https://example.org).";

    for chunk in input.as_bytes().chunks(5) {
        view.push(chunk);
        refresh(&view, &mut screen);
    }
    view.finish();
    refresh(&view, &mut screen);
    assert_eq!(screen, terminal.rows(&parse(input)));
    assert_eq!(screen[2].link_at(4), Some("https://example.org"));
    println!("{view}");
}
```

For a complete document, use `Terminal::plain(72).render(&parse(text))` for escape-free output or `Terminal::ansi(72)` for colors and hyperlinks. Both produce the same structured rows through `rows(&doc)`. Use `write(&doc, &mut buffer)` to reuse a formatting buffer. Output has no added final newline.

## Updating a screen

`Renderer::push` accepts arbitrary bytes, including a split UTF-8 character. Call `finish()` for the final document, then refresh once more. `Renderer::with_options(terminal, options)` chooses the Markdown dialect.

- `first_changed_row()` gives a global row index after each update. Every earlier row is unchanged. The new suffix can be shorter, so truncate the previous display even if no new rows arrive.
- `rows_from(index)` seeks into the cached layout. Use `row_count()` for the scroll extent or `write_from(index, &mut buffer)` to format a suffix. Formatting sends no cursor movements or erase commands.
- `rows()` visits the whole screen. Each entry of `blocks()` corresponds to a block of `document()` and includes its leading blank separator, if any. `terminal.render_block(block)` renders a single block in isolation.
- `view.set_terminal(terminal.with_width(48).with_theme(Theme::light()))` reflows existing text without restarting the parser. `Theme::dark()` is the default. Both palettes expose individual styles, including indexed and RGB colors.
- A link definition can change an earlier row. Tables can reflow as a column grows. For parser-level changes, inspect the returned `Update`, `stable()` and the counters in `work()`.

## Text, wrapping and links

Each `Row` holds styled `Span` values. Both expose `width()` in display columns. `row.text()` includes decoration. `copy_rows(view.rows())` skips frames and decorative spans, rejoins soft wraps and keeps hard breaks. Code tabs expand to four-column stops. To retain the exact Markdown source, keep the original bytes alongside the document.

Widths include margins and are capped at 65,535 columns. Zero columns draws nothing. A grapheme too wide for an empty row becomes `�`. Narrow tables switch to labeled fields. Ordinary Markdown line breaks become spaces unless `with_soft_lines(true)` is set.

`row.link_at(column)` returns the destination under a cell. Link labels stay visible without a repeated URL. An empty label displays the destination. ANSI output uses OSC 8 for HTTP, HTTPS, mailto and file links up to 8,192 bytes without whitespace or control characters. Use `with_hyperlinks(false)` to disable those escapes. Applications decide which destinations to open.

Markdown text, HTML and code are untrusted. The renderer replaces terminal controls and directional overrides. For already-colored tool output, `parse_ansi(text)` reads SGR colors, attributes, carriage-return rewrites and tabs into rows. It discards other escape sequences, including embedded hyperlinks and clipboard commands.

## Mathematics

The default dialect renders `$E=mc^2$` as `E = mc²` and `$$\frac{1}{x^2}$$`
as a centered fraction. `\(…\)` and `\[…\]` work too. Put display delimiters
on their own lines for multi-line expressions. Common environments such as
`aligned`, `pmatrix` and `cases` can stand alone. Code spans, fences and
escaped dollar signs stay literal. Unsupported or oversized displays show
their TeX in a labeled block.

`Span::equation` shares an [inert formula](../latex/README.md), cell
dimensions and completion flag across a single expression’s fragments.
Use `complete` before replacing a drawing with a graphical alternative.
An unfinished stream can show partial operands. Calling `finish()` on an
unclosed equation restores its source. `copy_rows` restores the delimited
source once for a complete selection and keeps the visible glyphs when
only part of an equation was selected.

## Custom fenced blocks

```rattle
#![dialect(Rust)]
use rattle_markdown::{Row, Terminal, Theme, parse};

fn badge(info: &str, source: &str, _columns: usize, theme: &Theme) -> Option<Vec<Row>> {
    if info != "status" || source.trim() != "ok" {
        return None
    }
    let mut row = Row::new();
    row.push("✓ passed", theme.checked);
    row.annotate(true);
    Some(vec![row])
}

fn main() {
    let terminal = Terminal::plain(40).with_fence_renderer(badge);
    let doc = parse("~~~status\nok\n~~~\n");
    assert_eq!(terminal.render(&doc), "✓ passed");
    assert_eq!(terminal.rows(&doc)[0].annotation::<bool>(), Some(&true));
}
```

The hook receives the full info string, source, available columns after outer margins and active theme. Only a matching close enables this hook. Open fences show source by default. Returning `None`, an empty vector, unsafe rows or an oversized result keeps the original code block. The Markdown document still contains the source.

A renderer can be a function or a closure that owns shared state. Cloned
terminals and `with_width` or `with_theme` reuse the same callback. For
example, a closure can retain parsed diagrams and lay them out again when
the pane changes size. The closure must implement `Fn + Send + Sync + 'static`.
Keep state scoped to the document or view that owns it.

An optional `row.annotate(value)` lets another view recover the original typed
data without guessing from glyphs. The spans still supply the usual text for
printing and copying. Put a shared handle such as `Arc<Chart>` in a multi-row
figure's annotation alongside the row number. Cloning the row shares that
metadata, and `row.annotation::<T>()` returns `None` for a different type.

### Show a live preview

```rattle
#![dialect(Rust)]
use rattle_markdown::{FenceUpdate, Renderer, Row, Terminal};

fn main() {
    let terminal = Terminal::plain(40).with_fence_preview(|info, _, theme| {
        if info != "status" { return None }
        let ink = theme.checked;
        let mut count = 0;
        Some(Box::new(move |fragment: &str| {
            count += fragment.matches('\n').count();
            if count == 0 { return FenceUpdate::Pending }
            let mut row = Row::new();
            row.push(&format!("{count} complete"), ink);
            FenceUpdate::Rows(vec![row])
        }))
    });
    let mut renderer = Renderer::new(terminal);
    renderer.push(b"~~~status\nok\n");
    assert_eq!(renderer.to_string(), "1 complete");
    renderer.finish();
    assert!(renderer.to_string().contains("status"));
}
```

Each live fence owns a callback receiving new UTF-8 text. Return
`Pending` to retain the last preview, `Rows` to replace it or `Source`
to continue with ordinary code. Invalid rows also restore source. A
resize or theme change creates a fresh callback and replays the current
body. A final fence uses the normal renderer. An unclosed fence at EOF
always restores the source. For diagrams, [Mermaid](../mermaid/README.md) accepts incremental updates and reports when to repaint.

The built-in highlighter uses lexical rules for Rattle, Rust, C-family languages, Go, JavaScript and TypeScript including JSX, Python, shell, JSON, TOML, YAML, SQL and diff. It tracks multiline strings and comments across wraps. Unknown languages use the base code style.
