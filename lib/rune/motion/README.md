# Rune motion

Animate a card by setting its next frame. The right edge stays at 120 points while the left edge moves.

```rattle
#![dialect(Rust)]

use rune_motion::prelude::*;

fn main() {
    let mut scene = Scene::new();
    let card = NodeId(1);
    let start = Rect::new(0.0, 8.0, 120.0, 48.0);
    scene.insert(card, NodeSpec::new(start), Mount::Initial);
    scene.frame_at(0.0);

    let target = Rect::new(40.0, 8.0, 80.0, 48.0);
    scene.set_frame(card, target, motion::REFLOW);
    for frame in 1..=240 {
        let t = frame as f64 / 120.0;
        let output = scene.frame_at(t);
        for node in output.changed {
            assert_eq!(node.rect.right(), start.right());
        }
        if !output.animating {
            break;
        }
    }
    assert_eq!(scene.presented(card).unwrap().rect, target);
}
```

Run [the example](examples/cards.rt) with `bazelisk run //lib/rune/motion:cards`. Depend on `//lib/rune/motion:rune_motion`. Supply monotonic seconds from the application clock. In a frame with new input, call `scene.set_time(t)` before making changes, then `scene.frame()`. Draw `changed` before the next mutation. An exiting node can stay mounted until its transition settles.

## Retargeting a single value

A `SpringTrack` carries velocity across target changes. This example reverses the target while the value is moving right.

```rattle
#![dialect(Rust)]

use rune_motion::{SpringTrack, motion};

fn main() {
    let mut x = SpringTrack::at_rest(0.0);
    x.retarget(0.0, 40.0, Some(motion::REFLOW), 0.001);
    let (position, velocity, moving) = x.sample(0.1);
    assert!(moving && velocity > 0.0);
    x.retarget(0.1, 5.0, Some(motion::SETTLE), 0.001);
    let (after, speed, _) = x.sample(0.1);
    assert!((after - position).abs() < 0.001);
    assert!((speed - velocity).abs() < 0.001);
    assert_eq!(x.sample_and_settle(2.0), (5.0, 0.0, false));
}
```

Use `AnimationStore` for typed properties, keyframes, delays and settlement events without a scene graph. For a custom value, implement `Animatable` with one fixed lane count and matching `read_lanes` and `write_lanes` methods. [The value tests](tests/values.rt) show composition with arrays and tuples.

## Caveats / Unsupported

- The caller owns the frame clock, redraw scheduling and rendering.
- The Rattle trait uses `lane_count()` for composable widths. Each value fits in at most 16 scalar lanes.
- `rune_motion::Color` stores encoded sRGB. `rune_core::Color` stores linear light. Both animate through the same premultiplied OKLab functions. Preserve the distinction when constructing colors.
- This port uses the non-fused numerical path. It does not include the optional upstream Serde feature.
- The [allocation probe](probes/allocations.rt) checks warmed-up store ticks and scene frames. Insertion, growing capacity and trace capture may allocate.

Run `bazelisk test //lib/rune/motion:all` for the public example, integration cases, unit tests and allocation checks. Ported from Rune’s `rune-motion` at `95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415` under the [MIT license](../LICENSE).
