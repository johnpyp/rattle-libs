# rune_tui

Paint an ordinary `rattle_tui::Frame` into a Rune display list and translate
window input back into cell events. The host owns the window, focus, event
loop and connection. The adapter needs only the visible cells and images.

## Render a PNG without opening a window

```rattle
#![dialect(Rust)]
use rattle_tui::widgets::Paragraph;
use rune_core::{Color, Rect};
use rune_paint::DisplayList;
use rune_tui::{Pane, Theme};

fn main() -> Result<(), String> {
    let mut pane = Pane::default();
    let mut scene = DisplayList::new();
    let body = Rect::new(24., 32., 480., 220.);
    let grid = pane.draw(&mut scene, body, 2., &Theme::light(), |frame, area| {
        frame.render_widget(Paragraph::new("A native Rune pane"), area);
    })?;
    assert!(grid.area().width > 20);
    let pixels = scene.render(1056, 568, 2., Color::WHITE).map_err(|e| e.to_string())?;
    let bytes = pixels.png().map_err(|e| e.to_string())?;
    std::fs::write("pane.png", bytes).map_err(|e| e.to_string())
}
```

Use `//lib/rune/tui:rune_tui` with `//lib/rune/core:rune_core`,
`//lib/rune/paint:rune_paint`, `//lib/tui:rattle_tui` and
`@rattle//library/std` on a hosted binary with `cc_deps = []` and
`proved = False`. Keep one pane per window and input target.

## Focus and native input

Keep the most recent successful grid with the scene that actually reaches
the screen. The following example maps local pointer coordinates from a
transformed canvas, handles focus, and checks that provisional composition
does not create text. Add `//lib/crossterm:rattle_crossterm` to the binary.

```rattle
#![dialect(Rust)]
use rattle_crossterm::event::{Event, KeyCode, MouseEventKind};
use rattle_tui::widgets::Paragraph;
use rune_core::{Event as Window, Mods, MouseButton, Point, Rect};
use rune_paint::DisplayList;
use rune_tui::{Pane, Theme};

fn main() -> Result<(), String> {
    let mut pane = Pane::new();
    let mut scene = DisplayList::new();
    let bounds = Rect::new(68., 30., 400., 180.);
    let theme = Theme {
        cell_width: Some(8.),
        line_height: 18.,
        ..Theme::dark()
    };
    let grid = pane.draw(&mut scene, bounds, 1.5, &theme, |f, area| {
        f.render_widget(Paragraph::new("Select a cell"), area);
    })?;
    assert_eq!(grid.resize_event(), Event::Resize(50, 10));
    assert_eq!(pane.events(&Window::Focus(true)), [Event::FocusGained]);
    let down = Window::PointerDown {
        x: 570., y: 212., button: MouseButton::Left, mods: Mods::default(),
    };
    for event in pane.events_at(&down, Point::new(25., 10.)) {
        if let Event::Mouse(m) = event {
            assert!(matches!(m.kind, MouseEventKind::Down(_)));
            assert_eq!((m.column, m.row), (3, 0));
        }
    }
    let composing = Window::Preedit { text: "に".into(), cursor: None };
    assert!(pane.events(&composing).is_empty());
    let mut entered = String::new();
    for event in pane.events(&Window::Text("日本".into())) {
        if let Event::Key(k) = event {
            if let KeyCode::Char(ch) = k.code {
                entered.push(ch);
            }
        }
    }
    assert_eq!(entered, "日本");
    pane.reset();
    assert!(pane.events(&down).is_empty());
    Ok(())
}
```

- Give `Pane::events` window points in the same space as the draw bounds.
  Inside a transformed Rune `canvas`, give `events_at` the pane-local
  `Tx::local()` point. Use the whole canvas bounds for that pane or subtract
  the pane offset first. A drag starts only on a complete cell. Continue
  routing move and release to that owner even outside the bounds. The
  adapter clamps the captured endpoints to the nearest cell.
- Pass each event once. Focus loss clears pending keys, IME state, scroll
  carry and pointer capture. Ordinary typing waits for committed text.
  Key commands arrive immediately. Repeats preserve `KeyEventKind::Repeat`.
  Paste stays one `Event::Paste`, including embedded newlines. Ctrl+Alt with
  a printable key is reserved for layouts that use AltGr.
- Scroll deltas accumulate in logical points. One wheel detent is 40 points
  in Rune's SDL host. A jump emits at most 16 steps per axis.
- A full-window pane can consume a raw `Window::Resize`. It invalidates the
  old target until the next draw. With a sidebar or other chrome, send
  `grid.resize_event()` after the allocated cell dimensions change. Skip input
  during the transition. Use `Grid::new` to plan size before painting,
  `grid.rect(cells)` for placement and `grid.cell_at(point)` for hit testing.

## Painting a desktop body

In a Rune canvas, own the pane in the window alongside its controller.
Call `pane.draw(list, bounds, scale, &theme, |f, area| client.render_body(f, area))`
from the paint callback. Pass the current `cx.scale()` and make the element
focusable. The callback receives a zero-origin rectangle of complete cells.
Keep network work, clipboard actions and file selection in the controller
and its host event loop. When a native text field owns input,
route committed edits only to that widget.

`Theme::light()` and `Theme::dark()` initialize the palette. Set
`foreground` and `background` for reset cells, `cursor` for a requested
caret and `ansi` for the 16 named slots. RGB and higher indexed colors use
their own sRGB values. Set `font_size` and `line_height` in logical points.
The default width follows the packaged monospace face. An explicit
`cell_width` overrides that advance. Set `blink_on` from the host clock
when animated blinking is wanted.

The adapter groups adjacent letters into shaped runs, keeps color and
emphasis in spans and respects wide-cell continuations. Repeated draws
compare only visible rows and reuse unchanged scene commands. Common
tree guides and meters use adjoining cell geometry. Keep the same `Pane`
for these savings, and start each paint with a fresh or cleared display list.

## Native equations and images

The [notebook example](examples/notebook.rt) paints a native illustration,
a typeset pendulum equation, highlighted source and multilingual text.
Run either palette from the repository root.

```sh
bazelisk run //lib/rune/tui:notebook -- /tmp/lesson-dark.png
bazelisk run //lib/rune/tui:notebook -- /tmp/lesson-light.png light
bazelisk test //lib/rune/tui:all
```

Use `frame.graphics()` for the physical pixel dimensions of one cell.
Draw a text alternative, then call `frame.draw_image(area, pixels.clone())`
with a shared `Arc<Pixels>` of straight RGBA8. Reuse that raster while its
size and theme remain valid. The pane centers it at native resolution and
shrinks oversized images to fit. The alternative remains in the underlying
buffer. If an overlay touches the area, call `frame.cover(overlay)` even
when the overlay is blank. Changed cells and declined placements restore
the text automatically. Set `theme.graphics = false` to force text.

## Caveats / Unsupported

- The current text backend targets Linux and uses the native libraries and fonts described by [rune_text](../text/README.md). System fallback coverage, emoji and synthesized styles vary by machine.
- A grid is limited to 262,144 cells, 65,535 rows or columns, a physical cell extent of 65,535 pixels and a device scale through 128. Empty panes receive no input until a nonempty frame has been drawn.
- The adapter draws complete frames in memory. It does not run a shell, parse escape streams, operate a PTY, read the clipboard, open hyperlinks or deliver file drops. Those actions belong to the host.
- Committed text is delivered as Unicode scalar key events. Keep composition and caret UI in a native editor when available. The cell hit map uses logical columns, including for joined and bidirectional text.
- The display list and cached rows can retain user content. Reset the pane and discard old scene lists when switching owners. The native renderer and this adapter have executable tests and no end-to-end proof.
