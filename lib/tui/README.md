# rattle_tui

Draw the same view on a test screen or an interactive terminal.

```rattle
#![dialect(Rust)]
use rattle_tui::{line, prelude::*};
use rattle_tui::backend::TestBackend;
use rattle_tui::widgets::{Block, Paragraph};

fn view(frame: &mut Frame<'_>) {
    let [header, body] = vertical![== 1, *= 1].areas(frame.area());
    frame.render_widget(line!["Tests ".bold(), "passed".green()], header);
    let details = Paragraph::new("12 checks").block(Block::bordered());
    frame.render_widget(details, body);
}

fn main() {
    let mut terminal = Terminal::new(TestBackend::new(14, 4)).unwrap();
    terminal.draw(view).unwrap();
    let screen = terminal.backend().buffer();
    assert_eq!(screen[(6, 0)].fg, Color::Green);
    assert_eq!(screen.lines(), [
        "Tests passed  ",
        "┌────────────┐",
        "│12 checks   │",
        "└────────────┘",
    ]);
}
```

Add `//lib/tui:rattle_tui` and `@rattle//library/std` to your target's `deps`. Use the [Crossterm adapter](crossterm/README.md) for keyboard, mouse, alternate screen and terminal restoration. The [dashboard](examples/dashboard.rt) combines a stateful table, sparkline and gauge.

```sh
bazelisk run //lib/tui/examples:dashboard
bazelisk run //lib/tui/crossterm:inspect
bazelisk test //lib/tui/...
```

## Layout and text

- `vertical![== 1, *= 1, == 1]` returns `FixedLayout<3>`. Destructuring its `.areas(area)` into two regions fails at compile time. For a dynamic list, `Layout::vertical(values).split(area)` returns a shared slice. Use `try_areas::<3>` to check an expected count.
- `horizontal![== 30%, >= 8, *= 2]` mixes percentage, minimum and fill constraints. Also try `== 1 / 3`, `<= 12` and `*= 1; 4`. Margins, spacing, overlap and flex preserve the region count.
- `span!("{} files", count)` formats directly into compact storage. `line!`, `text!` and `row!` combine independently styled pieces. Import `line` explicitly to disambiguate it from the source-location macro.
- `text::ellipsize("build log", 6)` keeps `build…`. `text::ellipsize_start("src/main.rt", 8)` keeps `…main.rt`. Both borrow labels that fit and keep whole graphemes. Pass plain, single-line text.

## Rendering

Call `Terminal::draw` with the complete current view. The terminal keeps the previous buffer and sends changed cells to its backend. Store `ListState` or `TableState` in your application and pass it by mutable reference to `render_stateful_widget`. Implement `Widget` to compose views or paint individual cells. Draw `Clear` under an opaque overlay. A cell can carry a link, which is reset when the symbol changes.

[Widgets](src/widgets.rt) include blocks, paragraphs, lists, tables, tabs, scrollbars, indicators, bars, [charts](src/widgets/chart.rt) and a [canvas](src/widgets/canvas.rt). [Monthly calendars](calendar/README.md) use Jiff through a separate dependency.

## Keep the selected row in view

Keep `ListState` with the application and build the widget from the current data each frame. Selecting the third job in a two-row pane scrolls the first job out of view.

```rattle
#![dialect(Rust)]
use rattle_tui::{Terminal, backend::TestBackend};
use rattle_tui::widgets::{List, ListState};

fn main() {
    let mut screen = Terminal::new(TestBackend::new(10, 2)).unwrap();
    let mut cursor = ListState::default();
    for index in 0..3 {
        cursor.select(Some(index));
        screen.draw(|f| {
            let jobs = List::new(["Index", "Build", "Test"]).highlight_symbol("> ");
            f.render_stateful_widget(jobs, f.area(), &mut cursor);
        }).unwrap();
    }
    assert_eq!(cursor.offset(), 1);
    assert_eq!(screen.backend().buffer().lines(), ["  Build   ", "> Test    "]);
}
```

## Show pixels and keep a text alternative

Add `//lib/media/codec:rattle_media_codec` for checked RGBA pixels. Draw text first, then offer an image in the same rectangle. On a graphical display the image hides those characters. `CompletedFrame::buffer` keeps the text for copying or exporting.

```rattle
#![dialect(Rust)]
use rattle_media_codec::{Limits, Pixels};
use rattle_tui::{Terminal, backend::TestBackend, layout::Size};
use std::sync::Arc;

fn main() {
    let cell = Size::new(8, 16);
    let backend = TestBackend::new(2, 1).with_graphics(cell);
    let mut screen = Terminal::new(backend).unwrap();
    let rgba = [44, 145, 96, 255].repeat(16 * 16);
    let swatch = Arc::new(Pixels::from_rgba(16, 16, rgba, &Limits::default()).unwrap());

    for selected in [false, true] {
        let frame = screen.draw(|f| {
            let area = f.area();
            f.render_widget("OK", area);
            if !selected {
                f.draw_image(area, swatch.clone());
            }
        }).unwrap();
        assert_eq!(frame.buffer.lines(), ["OK"]);
        assert_eq!(screen.backend().images().is_empty(), selected);
    }
}
```

For an interactive view, check `frame.graphics()` before rasterizing. It returns the pixel size of one cell. Reuse the same `Arc` on unchanged frames. Call `frame.cover(panel)` before painting a popup to suppress every image it intersects, including those under blank cells. The [Crossterm adapter](crossterm/README.md#show-an-inline-image) handles terminal-specific limits.

## Caveats / Unsupported

- Ported from [Ratatui 0.30.2](https://github.com/ratatui/ratatui/tree/e665c36cb14752a61cd777fbd06dbef8474f2add) under its [MIT license](LICENSE). The backend contract is public. The bundled drivers are `TestBackend` and [Crossterm](crossterm/README.md). Termion and Termwiz are unavailable.
- Text values own their spans. Up to 24 UTF-8 bytes fit inline. Longer labels may allocate. Rattle's types, macro imports and optional features differ from Rust's. The APIs target source familiarity, with no shared ABI.
- Geometry uses `u16` cell coordinates. Layout ties can allocate a spare cell differently from upstream. Some indicators clip more aggressively at the boundary of a small pane. Use `try_areas` or `split` for runtime counts. Dynamic `areas` and `spacers` panic on a count mismatch.
- Image requests need a fully visible rectangle, a uniform background and complete graphemes. Inline scrollback viewports use text. Each frame accepts up to 16 disjoint requests covering 32,768 cells and 4,194,304 pixels in total. A declined upload leaves the text in place.
- Actual glyph widths and support for color, links and graphic characters depend on the terminal. The memory backend records the display. For text beneath an image, read the completed frame. Sanitize untrusted labels before rendering and apply a destination policy in custom backends.
