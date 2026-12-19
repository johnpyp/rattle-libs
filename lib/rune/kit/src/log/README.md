# Live ANSI logs

```rust
#![dialect(Rust)]

use rune_kit::{AnsiLog, Kit, LogView};
use rune_runtime::{Env, Runtime};

fn main() {
    let mut log = AnsiLog::with_max_lines(500);
    log.push_bytes(b"\x1b[3");
    log.push("2mOK\x1b[0m ready\n");
    let mut ui = Runtime::new(
        log,
        |s, _| LogView::new(|s: &AnsiLog| s)
            .key("trace")
            .line_numbers(true)
            .stick_bottom(true)
            .scroll_bar()
            .build(s, &Kit::new(true)),
        (480.0, 160.0),
        Env::default(),
    );
    ui.frame(0.0);
    ui.update(|s| s.push("10%\r90%"));
    ui.frame(0.0);
    assert_eq!(ui.state.plain_text(), "OK ready\n90%");
}
```

Run `bazelisk run //lib/rune/kit:log_demo -- /tmp/render.png` for a [complete streaming example](../../examples/log.rt). Pass `light` as a second argument to render the light theme.

Use `AnsiLogView::new(&report).build(&kit)` for a small snapshot. Use `LogView` for a stream. Each new view reads the current document from your window state. Give each viewport a stable, distinct key. Change that key when switching to a different document.

- `push_bytes` handles arbitrary chunk boundaries. `finish` settles a final partial sequence. `set_overwrite_cr(false)` disables progress-line replacement.
- `search_query` uses Unicode folding by default. `active_match_at(Some((line, byte)))` expects a retained row index and a UTF-8 offset in decoded text. `find_matches` searches the whole buffer on demand.
- `line_highlights` can supply additional ranges. Give `highlights_version` a new value when the source of those ranges changes. Leave it unset to recompute them on each mount.
- Drag to select, double-click for words, triple-click for visual lines. Ctrl+A and Ctrl+C select and copy. Static reports include the trailing newline. Virtual selections copy between their logical endpoints and omit the final separator. `virtual_selection` and `copy_virtual_range` reject stale endpoints or revisions.
- `span_budget` limits style and decoration entries across a report or per row in a stream. Plain text survives the limit. `stick_bottom(true)` follows output while the reader stays at the end.

## Caveats / Unsupported

- This is a read-only log. It decodes SGR styles and recognizes OSC 8 link metadata. It never executes commands, opens links, handles terminal input or performs arbitrary cursor motion. Discarded control strings include clipboard payloads. Treat all text, paths and links as untrusted.
- A line cap bounds the number of retained lines. A single line can still grow. Limit source bytes separately for untrusted streams. Hidden text and style budgets provide no redaction.
- A ring eviction clears the selection. Horizontal range is measured from mounted rows. Offscreen keyboard navigation uses the base text style until the target mounts.
