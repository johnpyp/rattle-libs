# Rune Layer Shell

Build a Wayland bar, indicator or overlay with `//lib/rune/layer_shell:rune_layer_shell`. Only layer clients need this dependency. Check placement before opening the display.

```rattle
#![dialect(Rust)]

use rune_layer_shell::{Edge, Layer, LayerOptions, Placement};

fn main() {
    let panel = LayerOptions::new("workspace-bar", 400.0, 36.0)
        .placement(Placement::span(Edge::Top, 4.0, 12.0))
        .layer(Layer::Top)
        .exclusive_zone(36);
    let geometry = panel.layout.geometry(Some((1280.0, 720.0)));
    assert_eq!(geometry.size, (0, 36));
    assert_eq!(geometry.origin, Some((12.0, 4.0)));
}
```

Zero width tells the compositor to span both horizontal anchors. The client receives the actual dimensions in the first configure before drawing. A reserved zone includes the margin on the anchored edge in addition to the requested reservation.

## Run a Rune application

The [stopwatch](examples/stopwatch.rt) is an interactive Rune view. Run the same view in a headless test or pin it to the top of a Wayland display.

```sh
bazelisk test //lib/rune/layer_shell:all
bazelisk build //lib/rune/layer_shell:stopwatch
bazel-bin/lib/rune/layer_shell/stopwatch --snap watch.png
bazel-bin/lib/rune/layer_shell/stopwatch --show
```

Pass your `LayerOptions` to `LayerSurface::open`, then call `app.attach(&layer)?.run(&mut layer)` with a Rune `AppSpec`. For custom event loops use the same [Surface](../host/README.md) methods as a normal window. Add `cc_deps = []` to the final Rattle binary to link libwayland-client and libxkbcommon.

- `open` uses `WAYLAND_DISPLAY`. `open_on` selects a named socket or absolute path. Both own a private display connection. Unavailable layer-shell support or an explicit output that cannot be found produces an error. No other display or window type is tried.
- To choose a monitor, set `.output("DP-1")`. Otherwise the compositor chooses. Placement, margins, pointer samples and events are output-local or surface-local logical points. The framebuffer uses physical pixels. `output_size` prefers the compositor’s logical extent.
- `Placement::edge` takes `Align::Start(inset)`, `Center`, `End(inset)` or `Span { start, end }`. The span insets can be negative. `FullScreen` ignores reserved space by default. `Rect` and `AtPointer` use the requested size. Follow a pointer by calling `set_pointer_anchor` with explicit samples. A missing sample centers the overlay.
- Copy `layer.layout()`, edit the fields and call `set_layout` to commit a live change. Switching layers requires protocol v2. Use `Surface::set_size` to change the fixed axes or `Surface::set_visible` to hide and remap the panel. Hiding releases reserved space.
- Keyboard focus defaults to `Keyboard::None`. Choose `OnDemand` on v4+ or explicitly request `Exclusive` for a modal. Release exclusive focus as soon as the interaction ends. `Input::PassThrough` clears the pointer and touch region. `set_input_regions` accepts a union of logical rectangles for a partially interactive overlay.
- A Rune editor can use the compositor’s text-input-v3 service. Custom loops call `text_input_rect` on focus and caret changes, then `end_text_input` on blur. Key events use the supplied XKB keymap. Ordinary key presses, preedit revisions and text commits are separate events.
- The clipboard uses the regular selection of the attached Wayland seat. Copy requires a recent keyboard, pointer or touch press. The surface requests text only on paste. Transfers are limited to 8 MiB. The event loop serves outgoing requests as readers become writable.
- Send straight-alpha RGBA8. The backend premultiplies into shared ARGB buffers and waits for compositor release before reuse. Fractional scaling uses `wp_fractional_scale_v1` plus a viewport when both are available. Other compositors use integer buffer scale.

## Caveats / Unsupported

- Linux and `zwlr_layer_shell_v1` only. This role has no taskbar title or global desktop coordinates. An inherited `WAYLAND_SOCKET` is rejected to keep the selected destination unambiguous.
- Software presentation is limited to 128 MiB per frame. The layer uses the first advertised seat, one touch contact, and cursor shapes where supported.
- No drag and drop, outside-click capture, global pointer tracking, IME surrounding-text replacement or recovery from a stalled exclusive-key client. Clipboard transfers require the compositor’s data-device protocol. A stalled paste fails after two seconds.

The compositor tests run exclusively on disposable Sway and Weston sockets with isolated homes. They check pixels at 1×, 1.5× and 2×, reserved workspace geometry, keyboard and pointer delivery, clipboard interoperability, IME composition, pass-through, live changes and unsupported compositors. See [provenance and protocol notices](NOTICE.md).
