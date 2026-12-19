# Run and supervise child processes

[Start with a bounded capture](README.md) or choose a streaming callback for large output. All APIs are synchronous. The builder drains stdout and stderr while feeding the input pipes, even if the child produces output before reading anything.

## Arguments and environment

```rattle
use rattle_process::{Cancel, Command};

fn print_label(label: &str) -> Result<Vec<u8>, String> {
    let command = Command::builder("/usr/bin/printf")
        .arg("%s")
        .arg(label)
        .current_dir("/")
        .env_clear()
        .env("LC_ALL", "C");
    let output = command.capture(&Cancel::new(), 4096)?;
    if !output.exit.success() {
        return Err("Could not print the label.".into())
    }
    Ok(output.stdout)
}
```

The builder owns the executable path, arguments, directory and environment settings. Use the same builder for repeated launches, or use `command.clone().stdin(&batch).capture(stop, 4096)?` to change the input for one batch. A clone copies the settings and borrows the same input buffers. `arg` appends one literal value and `args` accepts any iterator of strings. To run a shell, name it explicitly.

By default the environment contains only `PATH=/usr/bin:/bin`, `LC_ALL=C.UTF-8` and `HOME=/nonexistent`. An explicit `inherit_env()` replaces those defaults with a snapshot of the parent environment taken at launch. Use it only for trusted programs. The environment can contain private values. Use `env(name, value)` to set an entry or `env_remove(name)` to exclude it from any base environment. The last setting for each name wins, even if it precedes `inherit_env()`. Use `env_clear()` to reset the base to empty and forget all overrides and exclusions. Names must be nonempty and contain no equals signs. Names, values, paths and arguments must be free of NUL bytes.

## Pass a file directly

```rattle
use rattle_process::{Cancel, Command};
use std::path::Path;

fn first_record(path: &Path) -> Result<Vec<u8>, String> {
    let result = Command::builder("/usr/bin/head")
        .args(["-n", "1"])
        .stdin_file(path)
        .capture(&Cancel::new(), 4096)?;
    if !result.exit.success() {
        return Err("Cannot read the first record.".into())
    }
    Ok(result.stdout)
}
```

`stdin_file` opens the path on each run and gives the child the file on descriptor 0. The child can seek in a regular file. The parent never buffers the file or copies its contents through a pipe. File paths resolve in the caller’s directory before the child switches to `current_dir`. The last call to `stdin` or `stdin_file` wins. A FIFO with no writer can immediately return EOF. Slow filesystem operations can delay cancellation while opening a file.

Use `Command::builder_os(program)`, `arg_os(path)`, `args_os(paths)` and `current_dir_os(dir)` for paths and arguments that can contain non-UTF-8 bytes. These methods take OS-native values such as `&Path` and `&OsStr`, and copy them into the builder. For a program that expects both the input path as a label and its contents on stdin, use `Command::builder_os(program).arg_os(path).stdin_file(path)`.

## Stream output

```rattle
use rattle_process::{Cancel, Command, Exit, Stream};

fn count(bytes: &[u8], stop: &Cancel) -> Result<(Exit, usize), String> {
    let mut size = 0;
    let exit = Command::builder("/bin/cat").stdin(bytes).run(stop, |pipe, chunk| {
        if pipe == Stream::Stdout {
            size += chunk.len();
        }
        Ok(())
    })?;
    Ok((exit, size))
}
```

Each callback receives up to 16 KiB of raw bytes. Chunks can split lines or UTF-8 characters. Keep callbacks short because the polling thread checks the deadline and drains both streams between calls. A callback error stops the process group and propagates to the caller.

`capture(stop, max_bytes)` counts both streams against one budget. Exactly `max_bytes` is allowed. Zero accepts only silent commands. Exceeding the budget returns an error without partial data. To keep just a prefix, use `run` and keep draining after your buffer fills. `status(stop)` drains both streams and retains neither.

## Interactive commands

`command.interact(mode, stop, started, next, output)` reports the OS PID once after a successful launch and before any I/O. The return value gives the main process's exit. A failed spawn, pre-cancelled token or zero timeout skips every callback.

| Mode | Standard input | Output |
| --- | --- | --- |
| `Mode::Plain` | EOF after any configured input. Never calls `next`. | Separate stdout and stderr |
| `Mode::Pipe` | Polls `next` after any initial `stdin` bytes. | Separate stdout and stderr |
| `Mode::Pty` | Polls `next` on a controlling terminal. | Both streams and terminal echo arrive on stdout |

Return `Ok(Input::Bytes(batch))` from `next` to send bytes. The loop requests the next batch only after writing this one. When the queue is empty, return `Ok(Input::Pending)` promptly. The same thread drains output and checks cancellation even while a large write is blocked. Returning an error from any callback stops the command. Use `stdin_file` with plain mode only.

`Input::Close` closes the pipe after the last write. A terminal has no independent write-side shutdown. Close sends two Ctrl+D bytes to flush a partial line and signal EOF in default canonical mode. Applications that change terminal settings can interpret those bytes differently. To interrupt a foreground job, send `Input::Bytes(vec![3])` for Ctrl+C.

A terminal starts at 80 columns by 24 rows. It uses the selected environment's nonempty `TERM`, defaulting to `xterm-256color`. An explicit `env_remove("TERM")` suppresses that default. The [terminal example](examples/terminal.rt) waits for a prompt and captures the echoed reply. For optional PTYs, `pty_unavailable(&error)` identifies allocation failures before launch. Keep your own callback errors separate and never retry after a start.

## Send a second input

```rattle
use rattle_process::{Cancel, Command};

fn combine(first: &[u8], second: &[u8]) -> Result<Vec<u8>, String> {
    let output = Command::builder("/bin/bash")
        .args(["-c", "cat && cat <&3"])
        .stdin(first)
        .fd3(second)
        .capture(&Cancel::new(), 64 * 1024)?;
    if !output.exit.success() {
        return Err("Could not combine the inputs.".into())
    }
    Ok(output.stdout)
}
```

The child can read the two pipes in either order. Each carries the exact bytes supplied, including NULs and newlines, followed by EOF. `fd3(&[])` opens an empty pipe. Omitting `fd3` leaves that descriptor closed. All higher inherited descriptors close before execution. A child can stop reading either input early.

A separate input pipe keeps data out of the argument list and environment. The child still has the caller's privileges. Use OS isolation for untrusted programs.

## Cancellation and exit

Use `stop.clone().cancel()` from another thread or a callback. A child token created by `stop.child()` also observes its parent's cancellation. Cancelling that child leaves its siblings and parent running. A cancelled token or a zero timeout skips launch.

- `Exit::Code(n)` reports a normal exit. Only code zero makes `success()` true.
- `Exit::Signal(n)` reports a terminating signal.
- `Exit::TimedOut` and `Exit::Cancelled` stop the process group and wait for its leader. Capture returns the output already read.
- Setup and I/O failures return an error.

Leave child reaping to this library and keep `SIGCHLD` at its default disposition. A normal exit drains queued output without waiting for a descendant that holds a writer open.

Forced shutdown kills the command's process group. With Linux pidfds and a matching procfs mount, the runner also follows child links to reach live descendants in other groups, including shell jobs. This extra cleanup is best effort. Processes that have already detached and been reparented, or whose supervisor dies abruptly, can survive.

## Borrowed commands

For an existing argument vector, construct `Command { argv, cwd, stdin, header, timeout_ms }` directly. `run(command, stop, output)` uses the three base variables. `run_env(command, env, stop, output)` takes a slice of unique `(String, String)` pairs that add or replace entries.

The optional `header` field accepts one line of 1 to 16,384 bytes with no ASCII control characters. It is written to descriptor 3 without a newline. Use the builder's `fd3` for arbitrary bytes.

## Direct pipe access

Use `with_pipes(argv, cwd, env, stop, callback)` for a protocol that already manages its own I/O. The launcher applies the [minimal environment](#arguments-and-environment) with your explicit overrides and sends stderr to `/dev/null`. The callback receives the child's stdout (`&PipeReader`) first and stdin (`&PipeWriter`) second. Both start in blocking mode.

The [fixed-length exchange](examples/pipes.rt) writes four bytes and reads exactly four bytes back. For larger transfers, poll both descriptors or read and write concurrently so a full pipe cannot block the exchange. Use [`Mode::Pipe`](#interactive-commands) when the child needs EOF on stdin before replying.

Cancellation before launch returns `Ok(None)`. Launch errors skip the callback. After launch the callback runs once and handles its own cancellation and deadlines. When it returns, the runner closes its pipe ends, stops the process group, reaps the leader and returns `Ok(Some(value))` with the callback's value. This API does not report exit status.

## Long-lived processes

`duplex(argv, cwd, env, stop, next, output)` delivers one input frame at a time. Return `Some(bytes)` from `next` with the complete record and any delimiter, or `None` when the queue is empty. Both callbacks run on the polling thread and must return promptly. Apply message deadlines in the caller.

For per-message cancellation, `duplex_frames` accepts a `next` callback returning `Result<Option<Frame>, String>`. A `Frame` has `bytes` and an optional `cancel` token. Cancellation skips an unwritten frame. If only a prefix was sent, the runner closes the process group so the next record cannot splice into it. A complete write requires cancellation through the child's own protocol.

Closing stdout or returning an error ends the exchange. On whole-process cancellation, the runner closes stdin and drains output for up to 500 ms before forced cleanup.
