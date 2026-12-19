# Rune

Build a switch, press it, and check that the resulting pixels match the named scene.

```sh
bazelisk test //lib/rune/examples:hello_test
bazelisk build //lib/rune/examples:hello
bazel-bin/lib/rune/examples/hello --scene on --dark --scale 2 --snap hello.png
```

The [complete switch](examples/hello.rt) puts state, layout and input in a single Rattle view. The same program opens a Linux window when launched without capture flags. A minimal button uses the same pattern.

```rust
#![dialect(Rust)]

use rattle_rune::{AppSpec, col, run, text};

fn main() -> Result<(), String> {
    let app = AppSpec::new("Counter", (320.0, 200.0), || 0u32, |count, _| {
        col().w_full().h_full().center().child(
            text(format!("Count {count}"))
                .key("count")
                .padding(12.0)
                .focusable(true)
                .on_press(|n: &mut u32| *n += 1),
        )
    });
    run(app)
}
```

Depend on `//lib/rune:rattle_rune` and `@rattle//library/std`. In the final `rattle_binary` and `rattle_test` set `cc_deps = []` to link transitive native libraries. See [the executable targets](examples/BUILD.bazel). No JavaScript or Rust UI process is needed. The Linux text and window packages bind system libraries directly.

## Try a stream

Run `bazelisk run //lib/rune/examples:timeline` to explore a [synthetic build log](examples/timeline.rt). Use **Step** to append a row, **Play** or Ctrl+Enter to toggle playback and click a row to expand it. Scroll away while playback is running to read earlier entries, then use **Latest** to resume following. Run the same view with an isolated clock and no display using the following commands.

```sh
bazelisk test //lib/rune/examples:timeline_test
bazelisk build //lib/rune/examples:timeline
bazel-bin/lib/rune/examples/timeline --dark --snap paused.png
bazel-bin/lib/rune/examples/timeline --scene finished --snap finished.png
```

The example keeps its synthetic events, playback deadline and open row in the window state. The [runtime](runtime/README.md#streamed-rows) owns row motion, reading anchors and the visible scroll position.

## Try an interaction without a display

```sh
printf '%s\n' '[{"t":0.05,"type":"tap","key":"switch","hold":0.03}]' > steps.json
bazel-bin/lib/rune/examples/hello --script steps.json --dark \
  --frames 7 --every 2 --settle --snap end.png --tree end.json \
  --strip motion.png --trace frames.jsonl
```

This captures four samples, then leaves the final settled frame in `end.png`. `--tree` records element geometry, text and semantic controls. `--trace` writes one JSON document per sampled frame. Treat screenshots and these explicit exports as application data. Use synthetic scenes for fixtures.

Scripts accept an array or an object with an `events` array. Times are absolute seconds. Equal-time events retain source order. A target can name a key or provide logical `x` and `y`. Names resolve at dispatch, so an earlier tap can create the next target. [Step parsing](src/headless/script/parse.rt) covers pointer, keyboard, committed text, IME, clipboard, resize, path delivery and named marks.

For in-process tests, `spec.test_window(env, scene)` returns a `Headless` with a virtual clock, in-memory clipboard and methods for `tap`, `key`, `type_text`, `advance`, `settle` and `capture`. `spec.headless(env, scene)` returns the lower-level `Runtime`. The driver skips interactive startup, service polling and accessibility connections. Your initializer, view and handlers still run. Keep them deterministic and put external connections in `on_ready`.

## Host an existing client

Run `bazelisk test //lib/rune/examples:embedding_test`. The [embedding example](examples/embedding.rt) accepts a `Surface` supplied by its caller. `bazelisk run //lib/rune/examples:embedding` runs a local simulation. Pass `-- --window` to create an interactive window.

For the managed loop, create a `Window` with `Window::open(spec.window.clone())?`, then call `spec.attach(&window)?.run(&mut window)`. To integrate with an existing scheduler, keep the `App` and drive the surface yourself.

```rust
fn drive(spec: AppSpec<Client>, surface: &mut impl Surface) -> Result<(), String> {
    let mut client = spec.attach(surface)?;
    let mut last = Instant::now();
    if !client.draw(surface, 0.0, true)? {
        return Ok(())
    }
    loop {
        let events = surface.events(16)?;
        let mut expose = false;
        for event in events {
            expose |= matches!(event, Event::Resize { .. } | Event::Focus(true));
            if !client.dispatch(surface, event)? {
                return Ok(())
            }
        }
        let now = Instant::now();
        let seconds = now.duration_since(last).as_secs_f64();
        last = now;
        if !client.draw(surface, seconds, expose)? {
            return Ok(())
        }
    }
}
```

- A `Surface` owns native events, cursor, clipboard and presentation. It reports physical size and display scale. Layout and event coordinates are logical points. The driver offers the display list to the surface first. A surface declining it receives a CPU-rendered RGBA8 frame with the physical damage rectangle when needed.
- `on_ready` runs after the first interactive frame. Its `Handle<S>` queues bounded UI updates from another thread. Use `poll` to drain an existing nonblocking receiver before each draw. Return true when the view needs rebuilding.
- During composition the focused input method has first claim on raw keys. `on_event` sees remaining input, including resize, before normal routing. Return true to claim the event. Leave resize unclaimed to update the layout. `dispatch` and `draw` return false when the application accepts close.
- Place a renderer with mutable state inside `canvas_with(|s, list, bounds| ...)`. Its caller supplies the inner bounds in logical window coordinates. Give it `.clip(true)` and `.focusable(true)`. Route input through `.on_event(...)` and call `tx.repaint()` when only the canvas changes. The [terminal adapter](tui/README.md) translates coordinates and cell input.
- Use `.caption(|s| ...)` to derive the native title. `.on_presented(|s| ...)` runs after a successful live submission. If the callback acknowledges a specific embedded pane, check that the pane was painted. Hidden panes, exit snapshots and headless captures must not acknowledge a fresh draw.
- A dialog belongs to the local host. Receiving selected paths does not transfer file contents or grant a remote execution environment access to them. A bridge supplied through `.accessibility(...)` receives the exposed controls for this window. Hidden modal siblings and password values stay out of that tree.

## Display an image

Keep an `ImageHandle` in your state. Submit encoded bytes with
`ImageCache::load` once. In the view, `handle.draw(cx)` supplies an
`Image` or subscribes to decode completion while you show a placeholder.
Use `handle.poster(cx)` for a stationary thumbnail. The [image guide](image/README.md)
also covers explicit local files, font data and playback controls.

Try [Landscape studies](examples/images/main.rt). Select a landscape and
pause the animated beacon, or render a scene without a window.

```sh
bazelisk run //lib/rune/examples:images
bazelisk run //lib/rune/examples:images -- --scene evening --dark --snap /tmp/evening.png
```

## Play a vector animation

Use `vector(scene.clone())` for an `Arc<VectorScene>` or store a
`LottieControl` in application state and pass `lottie(&control)` to a
layout. Both return ordinary elements. Give each instance a stable key
and a size. Their clocks update the paint pass without rebuilding the
view. Paused and offscreen canvases can sleep. `vector_static` and
`lottie_static` show a single sample, and `live_vector` displays snapshots
from an application-owned player.

Try the [Coastal relay demo](lottie/examples/relay.rt). It places an
animated signal over a native vector map. Pause, restart or select a
station to move the pulse.

```sh
bazelisk run //lib/rune/lottie/examples:relay -- --dark --at 1 --snap /tmp/relay.png
bazelisk run //lib/rune/vector/examples:morph -- /tmp/indicator.png
```

## Inspect a view

Opt in with `.devtools(devtools::Inspector::new())`. F12 shows the timing overlay, Shift+F12 picks a control and F11 freezes the recent geometry for frame-by-frame inspection. `--inspect` and `--profile profile.json` enable diagnostics on demand. The [developer tools](devtools/README.md) also support typed view replacement, with local state and keyed focus preserved across a swap. The timing overlay and measurements use a real clock, so keep them out of pixel comparisons.

## Packages

| Start here | What it owns |
| --- | --- |
| [Core](core/README.md) and [state](state/README.md) | Geometry, colors, typography tokens, input, tracked reads, selectors, live values and streamed growth. |
| [Runtime](runtime/README.md) and [rows](rows/README.md) | Typed views, retained tree, virtual lists, focus, pointer capture, event delivery and semantic snapshots. |
| [Layout](layout/README.md) and [motion](motion/README.md) | Flex, grid and block layout, springs, time-based transitions and the presentation scene. |
| [Font](font/README.md) | Read OpenType fonts from supplied bytes, shape a script run and draw outlines at a chosen weight. |
| [Text](text/README.md) and [edit](edit/README.md) | Shaping, grapheme geometry, rich marks, undo, multi-caret editing and IME. |
| [Paint](paint/README.md), [GPU](gpu/README.md) and [host](host/README.md) | Display lists, paths, images, deterministic CPU rasterization, native events and accelerated presentation. |
| [Vector scenes](vector/README.md) and [Lottie](lottie/README.md) | Animated paths, keyframe tracks, Bodymovin JSON, dotLottie archives and player controls. |
| [Images](image/README.md) | Bounded background decoding, animated GIF, APNG and WebP, SVG rendering, thumbnail requests and shared mip levels. |
| [Kit](kit/README.md), [dialogs](dialog/README.md) and [accessibility](a11y/README.md) | Controls, native file choosers and an opt-in AT-SPI bridge. |
| [Multiple windows](examples/windows/README.md) | Drive independent views in one event loop and exchange updates between them. |
| [Wayland layers](layer_shell/README.md) | Place a bar, notification or overlay on a compositor that supports layer shell. |
| [Activation](activation/README.md) | Request a desktop-wide shortcut through the portal or register an X11 shortcut. |
| [Linux shell](shell/README.md) | Publish a tray icon and menus over [D-Bus](../dbus/README.md) on desktops with a notification watcher. |
| [Terminal panes](tui/README.md) and [developer tools](devtools/README.md) | Embedded terminal frames, input conversion, inspection, timing and local reload. |

The source and tests adapt [Anomaly Rune at `95bb1eb0`](https://github.com/anomalyco/rune/tree/95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415). Copyright 2026 Anomaly. The upstream [MIT license](LICENSE) is included. Native libraries and font assets retain their own licenses. The [layout bounds](layout/bounds/README.md) and [row window](rows/bounds/README.md) guides identify the arithmetic checked by Rattle's proof system.

## Caveats / Unsupported

- Interactive hosting targets Linux X11 and Wayland. Other hosts can implement `Surface`. No native Windows, macOS, mobile or browser driver ships here.
- The Linux host tries OpenGL ES 3 with `Backend::Auto`. GPU availability depends on the device and driver. Some effects still rasterize on the CPU. `Backend::Software` selects the software path. Offscreen capture always uses the CPU.
- Offscreen timing, input and layout are repeatable with fixed fonts and libraries. System fallback fonts and native library versions can change exact pixels. Filmstrips need constant pixel dimensions and at most 128 MiB of retained samples.
- A masked editor keeps secrets out of exported trees. Anything rendered visibly can appear in screenshots. Avoid secrets in labels, descriptions, keys or scene names.
- The executable suite exercises whole views and native boundaries. The arithmetic proofs cover their named helpers only.
