# Scroll bars

```rust
#![dialect(Rust)]

use rune_kit::{Kit, ScrollBar, ScrollBarStyle};
use rune_runtime::{Env, Runtime, col, el};

fn main() {
    let mut ui = Runtime::new(
        (),
        |_, _| col()
            .key("results")
            .size(180.0, 200.0)
            .scroll_y()
            .child(el().size(180.0, 800.0))
            .scroll_bar_styled(ScrollBarStyle::from_kit(&Kit::new(false))),
        (180.0, 200.0),
        Env::default(),
    );
    ui.frame(0.0);
    ui.pointer_down(174.0, 22.0);
    ui.pointer_move(174.0, 380.0);
    ui.pointer_up(174.0, 380.0);
    assert_eq!(ui.scroll_offset("results").unwrap().y, 600.0);
}
```

Attach `.scroll_bar(&kit)` after setting up a vertical viewport. Use `.scroll_bars_xy(&kit)` with `ScrollSpec::both()`. Both axes read the same measured layout, clips and camera as their content. Presses on a thumb, track or arrow keep keyboard focus in the underlying control. Escape restores the pre-drag offset.

Use `ScrollBarStyle::from_kit(&kit).overlay()` for a fading strip. `scroll_view` reveals a pill on hover. `menu_scroll` shows it during scrolling. `windows` adds arrow buttons. The track pages repeatedly while held. Alt-click jumps to the pointer, or Shift-click with the Windows preset. `device_pixels(scale)` snaps geometry to physical pixels. Set `row_pitch(points)` for quarter-row steering on uniform lists.

## Caveats / Unsupported

- The Kit default stays visible while content overflows. Visibility and contrast are explicit style choices. This control does not query system preferences. The runtime reduced-motion policy applies to all presets.
- Gutter presets reserve the matching side of the viewport padding. Put additional content padding inside the viewport. Apply the reading direction before attaching a bar.
- The overlay operates the underlying viewport. It does not create a second accessibility control or a separate focus stop.
