# rattle_crossterm

Read a key with echo disabled, restore the terminal, then print the key name.

```rattle
#![dialect(Rust)]

use rattle_crossterm::{event, execute};
use rattle_crossterm::style::{Print, Stylize};
use rattle_crossterm::terminal::RawModeGuard;
use std::io;

fn main() -> io::Result<()> {
    let raw = RawModeGuard::new()?;
    execute!(io::stdout(), Print("Press a key".bold()), Print("\r\n"))?;
    loop {
        if let Some(key) = event::read()?.as_key_press_event() {
            raw.restore()?;
            println!("You pressed {}", key.code);
            return Ok(());
        }
    }
}
```

Run [this example](examples/read_key.rt) with `bazelisk run //lib/crossterm:read_key`. The [event inspector](examples/events.rt) runs with `bazelisk run //lib/crossterm:events`. Try resizing, clicking, pasting or changing focus. Press **q** or **Esc** to leave.

## Add the library

Use `//lib/crossterm:rattle_crossterm` and `@rattle//library/std` in your Rattle target's `deps`. Set `cc_deps = []` on targets that link it, including tests. This Rattle port of [Crossterm 0.29.0](https://github.com/crossterm-rs/crossterm/tree/0.29.0) calls libc for terminal settings and polling.

- `execute!` writes commands to any `io::Write` and flushes once. Use `queue!` to build a frame, then call `flush()` yourself. The corresponding traits are `ExecutableCommand` and `QueueableCommand`.
- `cursor::MoveTo(column, row)` and mouse positions start at zero. `terminal::size()` returns columns and rows. `window_size()` also reports pixels when available.
- `style::Stylize` adds methods such as `.bold().green()`. Use `ContentStyle` for reusable styles and `SetStyle` for individual commands. `clipboard::CopyToClipboard` emits OSC 52 for terminals that allow it.
- Use one consumer for `event::poll(timeout)` and `event::read()`. Poll waits for a complete event and leaves it queued. Mouse, focus and bracketed paste require their enable commands. For repeat and release reports, check `terminal::supports_keyboard_enhancement()` and pair `PushKeyboardEnhancementFlags` with `PopKeyboardEnhancementFlags`.

## Wake for a background result

Wait for a socket or a key on the same thread. This example returns after
one event. Run it in a terminal. The worker can wake a sleeping reader
without sending artificial keystrokes.

```rattle
#![dialect(Rust)]

use rattle_crossterm::event::{self, Readiness};
use rattle_crossterm::terminal::RawModeGuard;
use std::io::{self, Read, Write};
use std::os::unix::net::UnixStream;
use std::time::Duration;

fn main() -> io::Result<()> {
    let _raw = RawModeGuard::new()?;
    let (mut results, mut writer) = UnixStream::pair()?;
    let job = std::thread::spawn(move || writer.write_all(b"ready"));
    match event::poll_with(Duration::from_secs(2), &results)? {
        Readiness::Event => println!("{:?}", event::read()?),
        Readiness::External => {
            let mut result = [0; 5];
            results.read_exact(&mut result)?;
            assert_eq!(&result, b"ready");
        }
        Readiness::Timeout => println!("Still waiting"),
    }
    job.join().unwrap()
}
```

Pass a readable `AsFd`, including an [event counter](../eventfd/README.md).
Queued terminal events have priority when both sources are ready. A partial
UTF-8 or escape sequence stays buffered across the wake. On `External`, read
your own descriptor and handle EOF or errors before waiting again. Waiting
on a regular file usually reports immediate readiness.

## Redraw one line

A progress meter can update one row without clearing the rest of the screen. Move back to column zero and erase the old tail when the new label is shorter. Queue the entire change before flushing.

```rattle
#![dialect(Rust)]
use rattle_crossterm::{cursor::MoveTo, queue, style::Print};
use rattle_crossterm::terminal::{Clear, ClearType};
use std::io::{self, Write};

fn status(mut out: impl Write, row: u16, label: &str) -> io::Result<()> {
    queue!(out, MoveTo(0, row), Print(label), Clear(ClearType::UntilNewLine))?;
    out.flush()
}

fn main() -> io::Result<()> {
    let mut bytes = Vec::new();
    status(&mut bytes, 2, "Done")?;
    assert_eq!(bytes, b"\x1b[3;1HDone\x1b[K");
    Ok(())
}
```

Pass `io::stdout()` for a live terminal. For labels from a file or service, [make controls visible](../terminal_text/README.md) before calling `status`.

## Check capabilities during startup

`query_capabilities` requests [keyboard flags](https://sw.kovidgoyal.net/kitty/keyboard-protocol/) and [primary device attributes](https://invisible-island.net/xterm/ctlseqs/ctlseqs.html#h3-Sixel-Graphics) together. A terminal can advertise Sixel independently of the keyboard protocol. A keyboard reply alone says nothing about Kitty image support. The reader keeps keystrokes that arrive during the query.

```rattle
#![dialect(Rust)]
use rattle_crossterm::terminal::query_capabilities;
use std::{io, time::Duration};

fn main() -> io::Result<()> {
    let caps = match query_capabilities(Duration::from_millis(100)) {
        Ok(caps) => caps,
        Err(e) if e.kind() == io::ErrorKind::TimedOut => Default::default(),
        Err(e) => return Err(e),
    };
    println!("Enhanced keyboard available = {}", caps.keyboard.is_some());
    println!("Sixel advertised = {}", caps.sixel);
    Ok(())
}
```

An empty set of reported flags means the terminal answered with all enhancements off. `None` means it sent no keyboard report.

## Terminal ownership

`RawModeGuard` restores the original settings when the last guard drops and any explicit `enable_raw_mode()` has been paired with `disable_raw_mode()`. Call `.restore()?` to handle restoration errors. Repeated explicit enables need only one disable. In raw mode, handle **Ctrl-C** as a key event. Alternate screen, cursor visibility and input reporting are independent commands. Pair each with its inverse, as in the event inspector.

`bazelisk test //lib/crossterm/...` runs command, style and decoder tests and drives both examples in private pseudoterminals.

## Caveats / Unsupported

- **Platform.** Linux x86-64 with glibc only. Upstream's optional async `EventStream` and Serde integrations are unavailable.
- **Terminal access.** Raw mode requires terminal stdin or `/dev/tty`. The process-wide event reader keeps its first input descriptor across stdin redirection. Size queries use `ioctl` with no `tput` fallback.
- **Timing.** Escape waits 25 ms for a continuation. Blocking reads sample size every 50 ms. Rapid resizes can merge and pixel-only changes produce no event. Cursor and keyboard queries default to two seconds. For a shorter keyboard probe, use `terminal::supports_keyboard_enhancement_with_timeout(duration)` or `terminal::query_keyboard_enhancement_flags_with_timeout(duration)`.
- **Decoding.** Bracketed paste buffers until the end marker with no size cap and replaces invalid UTF-8. `ESC[;1:3B` yields a Down-arrow release here, matching upstream's parser test. Its 0.29.0 live reader can emit separate characters instead.
- **Output.** `Print` and `SetTitle` pass control characters through. [Clean untrusted text](../terminal_text/README.md) before styling it. `NO_COLOR` suppresses color parameters but leaves escape sequences and attributes enabled.
- **Cleanup.** Keep the raw-mode panic hook in the chain. Abrupt signals, abort and Rattle's `std::process::exit` can bypass cleanup. Restore before exiting explicitly.
