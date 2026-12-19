# rattle_markdown

Render a complete document or update a live terminal as bytes arrive. Add `//lib/markdown:rattle_markdown` and `@rattle//library/std` to a hosted Rattle program’s `deps`.

```rattle
#![dialect(Rust)]
use rattle_markdown::{Renderer, Terminal, parse};

fn main() {
    let markdown = "# Build\n\n- [x] **Ready** 🚀\n- [ ] Deploy\n";
    let terminal = Terminal::ansi(60);
    let mut view = Renderer::new(terminal.clone());

    for bytes in markdown.as_bytes().chunks(3) {
        view.push(bytes);
        // A TUI can replace just the suffix starting at this row.
        let first = view.first_changed_row();
        for row in view.rows_from(first) {
            assert!(row.width() <= 60);
        }
    }
    view.finish();
    assert_eq!(view.to_string(), terminal.render(&parse(markdown)));
    println!("{view}");
}
```

Use `Terminal::plain(60)` for escape-free text. For other outputs, inspect `parse(text).events()` or use `html::render(&doc)`. The default dialect adds TeX and emoji shortcodes to GitHub Flavored Markdown. Select `Options::commonmark()` or `Options::gfm()` with `parse_with` or `Renderer::with_options`.

For text outside Markdown, `emoji("rocket")` returns `Some("🚀")`. Use `highlight("rust", code, &Theme::dark())` for one styled `Row` per source line, without frames or wrapping. Tabs advance to four-column stops.
- [Terminal layout, links, syntax colors and custom diagram renderers](terminal.md)
- [Typed events, byte offsets and incremental updates](guide.md)
- [Upstream tests and data sources](corpus/README.md)
- [Reproduce the parser and renderer benchmarks](bench/README.md)

The parser and renderer use Rattle’s standard library, [grapheme segmentation](../grapheme/README.md), [display width](../width/README.md) and [math typesetting](../latex/README.md).

```sh
bazelisk test //lib/markdown/...
```

## Caveats / Unsupported

- A `Document` stores [events and byte ranges](guide.md#event-model).
  Fence bodies use normalized line endings. Keep the original bytes for
  exact copying or editing.
- `Stream` is append-only and retains the document. `Renderer` also caches
  rows. Reparse after editing earlier input. Long paragraphs and late link
  definitions can revise earlier rows. Call `finish()` and apply its update.
- `Renderer::set_terminal` rebuilds all rows from the retained document.
  Widths include margins and are capped at 65,535 columns. A zero-width
  terminal produces no rows.
- Final diagrams need a [fence callback](terminal.md#custom-fenced-blocks) and an
  explicit closing delimiter. The optional `with_fence_preview` callback
  can show a live drawing while the block grows. Reflow can replay it.
  Markdown shows
  the code if the callback returns `None`, an empty vector, or a row with
  unsafe text, a disallowed link or excess width.
- Cloning a `Terminal` or changing its width or theme shares the callback
  and its state. Use separate callbacks for isolated caches. The application
  controls eviction and [diagram budgets](../mermaid/README.md#budgets-and-diagnostics).
- [Parser limits](guide.md#dialects-and-limits) bound reference labels and
  table padding. Retained history and serialized output can still grow
  with the input.
- Footnotes and GitHub issue or username expansion are unsupported.
- [Mathematics](terminal.md#mathematics) appears as compact inline expressions or centered display equations. Unsupported commands and oversized displays fall back to source.
- Use `html::render` for untrusted Markdown. `html::render_trusted` permits
  raw HTML and arbitrary link schemes.
