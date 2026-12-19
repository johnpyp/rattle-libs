# rattle_tui_crossterm

Draw on the alternate screen, repaint after a resize and return to the shell on a key press.

```rattle
#![dialect(Rust)]

use rattle_tui::style::Stylize;
use rattle_tui_crossterm::crossterm::event;
use rattle_tui_crossterm::run;
use std::io;

fn main() -> io::Result<()> {
    run(|terminal| {
        loop {
            terminal.draw(|frame| {
                frame.render_widget("Press any key to exit".cyan(), frame.area());
            })?;
            if event::read()?.is_key_press() {
                return Ok(());
            }
        }
    })
}
```

Run [this example](examples/hello.rt) with `bazelisk run //lib/tui/crossterm:hello`. The [input inspector](examples/inspect.rt) shows mouse, focus, paste and resize events. Run `bazelisk run //lib/tui/crossterm:inspect` and press **e** to try ordinary line input or **q** to exit.

Add `//lib/tui/crossterm:rattle_tui_crossterm`, `//lib/tui:rattle_tui` and `@rattle//library/std` to your target's `deps`. Set `cc_deps = []` on binaries and tests. The adapter reexports [Crossterm](../../crossterm/README.md) as `crossterm`.

## Terminal ownership

- `try_init()?` returns a `DefaultTerminal` in raw mode on the alternate screen. `try_init_with_options(options)?` stays on the primary screen for custom viewports such as `Viewport::Inline(3)`. The `init` variants and `run` panic on startup failure.
- Dropping the terminal restores the session. Call `try_restore()?` to see cleanup errors or `restore()` to report them on stderr. Use one managed session per process and stop using it after restoration.
- Set `SessionOptions` fields before calling its `.try_init()?` or `.try_init_with_options(options)?` methods. Bracketed paste, focus events, mouse capture and enhanced keyboard reporting default to off. Requested keyboard flags trigger a 100 ms probe. A timeout or negative reply keeps ordinary input. Check `terminal.backend().session_options()` for the enabled modes.
- Pause event polling and call `suspend(&mut terminal, || run_editor())` to give a foreground program the terminal. Your callback launches the program, waits for it and returns `io::Result<T>`. The adapter resumes the session and invalidates the previous frame even if the callback returns an error. Draw again to repaint.

Two identical frames emit no bytes, including cursor commands. The backend
batches visibility and cursor position into the final frame flush. It forgets
the cursor on a failed flush, explicit command, raw write or mutable writer
access. Send terminal output through the same backend. If another program
uses the display, suspend the session or clear it before repainting.

## Show an inline image

Managed fullscreen sessions select the protocol locally. Check `frame.graphics()` for the pixel dimensions of one cell. Render the text alternative first, then call `frame.draw_image` in the same frame. The [frame example](../README.md#show-pixels-and-keep-a-text-alternative) shows selection and copy behavior.

For an output stream with known capabilities, choose the protocol and cell size explicitly. This example writes a two-cell color swatch to a memory buffer and checks the placement and deletion commands. Add `//lib/media/codec:rattle_media_codec` for `Pixels`.

```rattle
#![dialect(Rust)]
use rattle_media_codec::{Limits, Pixels};
use rattle_tui::{backend::Backend, layout::{Rect, Size}, style::Color};
use rattle_tui_crossterm::{CrosstermBackend, GraphicsProtocol};
use std::io;

fn main() -> io::Result<()> {
    let mut output = CrosstermBackend::new(Vec::new())
        .with_graphics(GraphicsProtocol::Kitty, Size::new(8, 16));
    let tile = Rect::new(3, 2, 2, 1);
    let rgba = [34, 145, 175, 255].repeat(16 * 16);
    let pixels = Pixels::from_rgba(16, 16, rgba, &Limits::default()).unwrap();
    assert!(output.draw_image(7, tile, &pixels, Color::Reset)?);
    output.remove_image(7, tile)?;
    let wire = std::str::from_utf8(output.writer()).unwrap();
    assert!(wire.contains("a=T,f=100,i=7,c=2,r=1"));
    assert!(wire.contains("a=d,d=I,i=7"));
    Ok(())
}
```

| Managed terminal | Delivery |
| --- | --- |
| [Kitty](https://sw.kovidgoyal.net/kitty/graphics-protocol/) and [Ghostty](https://ghostty.org/docs/features) | PNG in chunks of up to 4096 base64 characters. Retirement deletes only the assigned image ID. |
| [iTerm2](https://iterm2.com/documentation-images.html) and [WezTerm](https://wezterm.org/imgcat.html) | Inline PNG in one OSC 1337 message. |
| [Sixel](https://vt100.net/dec/ek-vt3xx-hr-002.pdf#page=105) | Six-row bands at native pixel size. The existing enhanced-keyboard probe also checks device attribute 4. |

When you use the frame API, the terminal restores the text when a placement moves, disappears or falls under an overlay. Sharing a pixel buffer with `Arc` avoids resending an unchanged visible image.

## Print a snapshot

`println!("{}", rattle_tui_crossterm::preview(frame.buffer))` prints a `CompletedFrame` in ordinary terminal scrollback without moving the cursor. The preview uses color and styling when stdout is a terminal. Pipes, files and `NO_COLOR=1` get plain text. `format_buffer(buffer, styled)` lets another destination choose the output style. Both paths sanitize cell text and skip the hidden columns of double-width symbols.

For a test or log file, choose plain output explicitly. A wide character occupies two cells, and a control character supplied as cell content appears as a visible symbol.

```rattle
#![dialect(Rust)]
use rattle_tui::buffer::Buffer;
use rattle_tui_crossterm::format_buffer;

fn main() {
    let mut screen = Buffer::with_lines(["東京!", "done "]);
    screen[(4, 0)].set_symbol("\x1b");
    assert_eq!(format_buffer(&screen, false), "東京␛\ndone ");
}
```

## Custom writers

`CrosstermBackend::new(writer)` accepts any `io::Write` without changing terminal modes. `Backend::draw` batches changed cells and leaves flushing to the caller. `Terminal::draw` handles the diff, cursor and flush. Size and cursor queries use the host terminal. For a memory-only screen use Ratatui's `TestBackend`.

The renderer applies [printable](../../terminal_text/README.md) to cell text, honors `NO_COLOR` and emits OSC 8 links for HTTP(S), mailto and local file destinations. Destinations over 8192 bytes or containing controls, whitespace or backslashes render as plain text. Direct writes to the backend or `writer_mut()` bypass these checks and can invalidate the previous frame.

`bazelisk test //lib/tui/crossterm/...` runs the renderer tests and drives both examples in private pseudoterminals.

## Caveats / Unsupported

- **Platform.** This port of the [Ratatui 0.30.2 adapter](https://github.com/ratatui/ratatui/tree/v0.30.2/ratatui-crossterm) supports Linux x86-64 with glibc. Managed sessions require terminal stdout and either terminal stdin or access to `/dev/tty`. Inline setup needs a cursor reply within two seconds.
- **Detection.** Managed sessions infer Kitty and iTerm2 support from `TERM` or `TERM_PROGRAM`. A terminal that misreports its identity may ignore the image. Unknown terminals without a Sixel reply, primary-screen sessions, common multiplexers and `NO_COLOR=1` keep the text alternative. A custom writer starts with graphics off.
- **Image bounds.** A raster can span up to 8192 pixels on either axis. PNGs must fit the 1 MiB base64 transfer budget. Kitty and iTerm2 assume 8×16 cells if the device omits pixel dimensions. Sixel requires a measured cell size, an exact pixel fit, at most 16 colors after blending and at most 1 MiB of encoded data. It approximates partial alpha on unknown backgrounds. Managed iTerm2 and Sixel placements leave the final screen row free to avoid scrolling.
- **Terminal support.** Emulators may ignore mouse, paste or focus requests, RGB colors, underline colors and OSC 8 links.
- **Style conversion.** `FromCrossterm` collapses underline variants, treats `NoBlink` as removing both rates and ignores `NormalIntensity`, matching upstream.
- **Shared modes.** Cleanup shows the cursor, resets styling and disables requested mouse, paste and focus modes without querying their previous state. An independent raw-mode guard keeps input raw during `suspend`.
- **Cleanup.** Preserve the installed panic hook. Abrupt signals, abort or a disconnected terminal can prevent cleanup. Restore before calling `std::process::exit`.
