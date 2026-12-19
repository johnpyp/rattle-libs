# Several windows, one UI thread

[Print studio](main.rt) has an editor and a print proof. Select a palette
in the editor to recolor both windows. Close the proof and use **Show
proof** to bring it back. Closing the editor ends the session.

The first command opens native windows. The others render the same views
without a display or a window manager.

```sh
bazelisk run //lib/rune/examples/windows:windows_demo
bazelisk run //lib/rune/examples/windows:windows_demo -- --list-windows
bazelisk run //lib/rune/examples/windows:windows_demo -- --window editor --snap /tmp/editor.png
bazelisk run //lib/rune/examples/windows:windows_demo -- --window proof --scene lilac --snap /tmp/proof.png
```

## Choose what to share

```rattle
#![dialect(Rust)]

use rattle_rune::{AppSpec, SharedWindowSpec, WindowSpec, run_windows, text};

fn main() -> Result<(), String> {
    let app = AppSpec::new("Count", (200., 80.), || 0u32, |count, _| {
        text(format!("Add to {count}")).w_full().h_full().center()
            .on_press(|n: &mut u32| *n += 1)
    });
    let mut counter = WindowSpec::new("counter", app);
    counter.shared_window(SharedWindowSpec::new(
        "total", "Total", (180., 80.), |n, _| text(format!("Total {n}")),
    ));
    run_windows(move |_| [counter])
}
```

* `.shared_window(spec)` gives another view access to the very same
  application state. No `Clone` or `Default` bound is needed. Each view
  keeps its own focus, input capture, timers, display list and effects.
* `.window(spec)` attaches a child with its own state type. Closing it
  hides it. A shared child closes permanently unless you call
  `.keep_running()`. Either kind of child retires with its owner.
* Return several `WindowSpec` values from the factory for independent
  primary windows. If their state types differ, call `.boxed()` on each.
  From a UI callback, `open_window(spec)` queues a new primary for the
  next turn. A key must be nonblank and unique among live windows.

Call `spec.handle()` before moving a descriptor into the factory.
`WindowHandle` sends lifecycle requests and events to that one window
lifetime. `open()` shows it and requests activation, `close()` delivers
a normal close request and `quit()` ends the whole loop. Return `true`
from `AppSpec::on_event` for `Event::Close` to decline a close request.
Use the typed `Handle<S>` from `on_ready` for worker updates. The UI
thread applies the update and refreshes the other views of `S`.

## Integrate another host

`run_windows_with_args(factory, &[])` ignores the embedding application's
command line. For a custom loop, `Windows::with_factory` accepts a
constructor from `WindowOptions` to a `Surface`. Call `open` to register
a descriptor, then either `run()` or `step(elapsed_seconds)`. A false
step result ends the loop. `wait_ms()` gives the next host wait budget.

One surface pumps the native event loop. Others drain their own events
with `take_events()`. Provide a thread-safe `Surface::waker()` to interrupt
that wait on background input. Hosts without one use bounded polling.
The SDL host also offers `Window::sender()` for external platform events.
`post_all` accepts an entire batch or rejects it. Its inbox holds 256
events. Check each send result for backpressure or a closed endpoint.

## Caveats / Unsupported

* Display snapshots use SDL desktop coordinates. Requested positions,
  visibility and activation remain subject to compositor policy. In
  particular, Wayland may choose all positions itself.
* The headless factory receives one virtual display. Capture selects one
  view using `--window` or the first primary by default. It runs the
  owner's initializer and the selected scene, skipping live creation,
  presentation, background polling and accessibility callbacks.
* Hidden views process queued typed updates with their clocks paused.
  Show a hidden primary through a retained handle or explicitly quit.
* Linux tests use private Xvfb and seatless Weston displays. Only X11
  exercises keyboard delivery to real focused windows. Run
  `bazelisk test //lib/rune/examples/windows:all`.
