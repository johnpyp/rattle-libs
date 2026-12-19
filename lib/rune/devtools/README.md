# Rune developer tools

```rust
use rune_devtools::live::{BudgetVerdict, LatencyHistogram, Quantile};
use std::time::Duration;

fn workload() -> LatencyHistogram {
    let mut frames = LatencyHistogram::new(Duration::from_millis(16));
    for i in 0..100 {
        frames.push(Duration::from_millis(if i < 96 { 8 } else { 19 }));
    }
    frames
}

fn main() {
    let frames = workload();
    println!("Over budget = {}", frames.breaches());
    println!("P95 = {:?}", frames.quantile(Quantile::P95));
}
```

Run [the complete example](examples/budget.rt) with `bazelisk run //lib/rune/devtools:budget`. Check it with `bazelisk test //lib/rune/devtools:budget_test`.

The example uses synthetic durations. In an application, pass `Inspector::new()` to `AppSpec::devtools`. The host records actual update work, render work, input-to-frame time and damaged pixels when available. The [window driver](../src/app.rt) owns the clock.

## Inspect a running view

Open an opted-in inspector with F12. Shift+F12 picks the next control without pressing it. F11 freezes recent geometry so Left and Right can step through it. Press F11 again to resume or Escape to close. The overlay shows the selected numeric ID and drawn bounds, a frame budget graph and the mean CPU work time.

The facade CLI accepts `--inspect` and `--profile profile.json`. The latter runs offscreen and reports update times. No disk output is created unless the caller requests a path. Example with the [hello switch](../examples/hello.rt) built by `bazelisk build //lib/rune/examples:hello`.

```sh
bazel-bin/lib/rune/examples/hello --frames 60 --profile profile.json
```

- `Recorder` retains 600 recent numeric frames. Its histogram covers the latest 1,000 observations and reports ranges for percentiles. Samples at or above the budget count as breaches.
- `Rewind` stores geometry, opacity and IDs for up to 30 seconds, 3,600 frames or 8 MiB of retained buffers by default. `freeze()` detaches a `Clip`. Use `at(index)` to reconstruct one frame or `path(id)` to follow an element. Rewinding leaves the app itself running.
- `hot::channel()` returns a publisher and receiver. Pass the receiver to `AppSpec::reload`. Publish a typed view with `publisher.publish(revision, view)` on a worker. Revisions start at one. An old response cannot overwrite a newer one. A successful swap preserves keyed focus and state and cancels pending presses and timers. The [tests](src/tests.rt) also exercise `hot::Source::poll` with a caller-supplied parser for a local asset.

The rolling histogram, memory trend and cache counters adapt Anomaly Rune's `rune-perf` at `95bb1eb0` under the [MIT license](../LICENSE).

## Caveats / Unsupported

- Diagnostics contain no element names, values, clipboard contents, pixels or application state. Explicit image and tree captures are separate and can include user data.
- Interactive frame timings include the host submission call. They cannot separate driver waits from other CPU work or measure GPU completion and display latency. Headless profiling measures CPU updates on the real clock while interaction uses virtual time.
- This inspector operates inside the owning process. There is no listening socket or global allocator hook. Hot replacement takes typed Rattle views. The optional Linux file source accepts regular UTF-8 files up to 1 MiB, with the caller responsible for scheduling polls and validating assets. There is no dynamic code loading.
