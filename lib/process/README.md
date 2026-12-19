# rattle_process

Run a command with a deadline and a combined limit on stdout and stderr.

```rattle
#![dialect(Rust)]
use rattle_process::{Cancel, Command};

fn main() -> Result<(), String> {
    let output = Command::builder("/usr/bin/tr")
        .args(["a-z", "A-Z"])
        .stdin(b"hello\n")
        .timeout_ms(2000)
        .capture(&Cancel::new(), 4096)?;
    if !output.exit.success() { return Err(format!("Conversion failed ({:?}).", output.exit)); }
    assert_eq!(output.stdout, b"HELLO\n");
    assert!(output.stderr.is_empty());
    Ok(())
}
```

Use an absolute executable path. Arguments are literal. The builder defaults to the current directory, a 30-second deadline and a [minimal environment](guide.md#arguments-and-environment). The child runs with your OS privileges.

`capture` keeps separate byte buffers. Output beyond the combined limit stops the process group and returns an error. Use `run` to [stream chunks](guide.md#stream-output) or `status` to discard them. A nonzero exit, a signal, a timeout and cancellation each have their own `Exit` value.

For a large input, use `.stdin_file(path)`. The child reads the file directly. The [file input example](guide.md#pass-a-file-directly) also covers non-UTF-8 paths. A trusted helper can opt into the caller’s environment with `.inherit_env()`.

## Stream large output without storing it

A callback receives arbitrary byte chunks, up to 16 KiB each. Here the
caller counts newline bytes on stdout and diagnostic bytes on stderr.
The file is opened by the runner and passed directly to the child. A path
may contain non-UTF-8 bytes.

```rattle
#![dialect(Rust)]
use rattle_process::{Cancel, Command, Exit, Stream};
use std::path::Path;

fn main() -> Result<(), String> {
    let path = std::env::args_os().nth(1).ok_or("Pass a file to scan.")?;
    let mut lines = 0usize;
    let mut diagnostics = 0usize;
    let exit = Command::builder("/bin/cat")
        .stdin_file(Path::new(&path))
        .timeout_ms(5000)
        .run(&Cancel::new(), |stream, bytes| {
            if stream == Stream::Stdout {
                lines += bytes.iter().filter(|&&ch| ch == b'\n').count();
            } else {
                diagnostics += bytes.len();
            }
            Ok(())
        })?;
    match exit {
        Exit::Code(0) => println!("{lines} newline bytes"),
        Exit::TimedOut => return Err("File scan timed out.".into()),
        Exit::Cancelled => return Err("File scan cancelled.".into()),
        other => return Err(format!("Scan failed ({other:?}, {diagnostics} diagnostic bytes).")),
    }
    Ok(())
}
```

Chunks may split a line or a UTF-8 sequence. Carry incomplete data between
callbacks when decoding text. Returning an error stops the group. A
cancelled token or a zero timeout skips launch. Use `stop.child()` when one
job needs independent cancellation while still observing the parent's token.

## Feed a child in stages

`Mode::Pipe` lets the parent submit a batch when the previous write has
completed. The runner drains both outputs while writing. This short
conversation sends two lines to `wc` and closes stdin so it can print the
count. A long-running producer should return `Input::Pending` when its
queue is temporarily empty.

```rattle
#![dialect(Rust)]
use rattle_process::{Cancel, Command, Input, Mode, Stream};

fn main() -> Result<(), String> {
    let mut batches = ["first\n", "second\n"].into_iter();
    let mut reply = Vec::new();
    let exit = Command::builder("/usr/bin/wc").arg("-l").timeout_ms(2000).interact(
        Mode::Pipe,
        &Cancel::new(),
        |_| Ok(()),
        || Ok(match batches.next() {
            Some(text) => Input::Bytes(text.as_bytes().to_vec()),
            None => Input::Close,
        }),
        |stream, bytes| {
            if stream == Stream::Stdout {
                if reply.len() + bytes.len() > 64 {
                    return Err("Unexpectedly large count.".into());
                }
                reply.extend_from_slice(bytes);
            }
            Ok(())
        },
    )?;
    if !exit.success() { return Err(format!("Counting failed ({exit:?}).")); }
    let text = std::str::from_utf8(&reply).map_err(|_| "Expected text.")?;
    let count = text.trim().parse::<u64>().map_err(|_| "Expected a count.")?;
    assert_eq!(count, 2);
    Ok(())
}
```

## Interactive commands

Use [`interact`](guide.md#interactive-commands) to receive a start notification and stream input while both outputs drain. Choose plain pipes with EOF, a writable pipe or a controlling terminal. The [terminal example](examples/terminal.rt) answers a prompt on `/dev/tty`. Run it with `bazelisk run //lib/process:terminal`.

[Exchange frames](guide.md#long-lived-processes) through stdin and stdout while draining stderr. For a separate binary input, use [file descriptor 3](guide.md#send-a-second-input).

If your protocol already manages I/O, [`with_pipes`](guide.md#direct-pipe-access) gives it unbuffered access to stdout and stdin for one callback. Run the [binary exchange example](examples/pipes.rt) with `bazelisk run //lib/process:pipes`.

## Build and test

Add `//lib/process:rattle_process` and `@rattle//library/std` to your hosted target's `deps`. Use `cc_deps = []` and `proved = False`. Run `bazelisk test //lib/process/...` with Bash, coreutils, `setsid`, procfs and Linux PTYs available.

## Caveats / Unsupported

- The launcher targets x86-64 Linux with glibc 2.34 or newer. It requires an absolute executable path and provides no sandbox.
- Streaming callbacks run on the polling thread. Slow callbacks and file opens delay cancellation and timeout checks. Return `Ok(Input::Pending)` when the interactive input queue is empty. Duplex callers must enforce their own message deadlines.
- `with_pipes` discards stderr and reports no exit status. After launch the callback must check cancellation and deadlines. Cancelling the token cannot interrupt a blocked read or write. Returning from the callback closes the runner’s pipe ends and stops the process group.
- `stdin_file` works only in plain mode. Use `Mode::Pipe` to write interactively, close stdin and keep stdout and stderr separate.
- [PTY mode](guide.md#interactive-commands) requires access to `/dev/ptmx` and `/dev/pts`. The terminal starts at 80×24 with no resize API. It merges stdout and stderr and can echo input. `Input::Close` sends two Ctrl+D bytes, which a program in raw mode may read as data.
- The builder watches the main process with one Linux pidfd when available. If opening it fails, the polling loop continues checking exit status at intervals of up to 10 ms.
- When the main process exits, the builder drains queued pipe output or up to 64 KiB of remaining PTY output. It returns without waiting for descendants, so later writes can be lost.
- Leave `SIGCHLD` at its default disposition and let the library reap its children. Forced shutdown sends `SIGKILL` to the process group. Reaching [jobs outside that group](guide.md#cancellation-and-exit) requires Linux pidfds and procfs in the same PID namespace. Already reparented jobs can survive.
