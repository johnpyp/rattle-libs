# Rune vector scenes

Animate a dot in logical coordinates. At half a second it passes through
the middle of the frame.

```rattle
#![dialect(Rust)]

use rune_vector::{Color, Track, VectorScene, VectorShape};

fn main() {
    let center = Track::at(0.0, [10.0, 20.0]).linear(1.0, [90.0, 20.0]);
    let scene = VectorScene::new(100.0, 40.0)
        .shape(VectorShape::circle(center, 7.0).fill_color(Color::WHITE));
    let list = scene.sample(0.5);
    let frame = list.render(100, 40, 1.0, Color::TRANSPARENT).unwrap();
    assert_eq!(frame.pixel(50, 20), Some([255; 4]));
    assert_eq!(frame.pixel(10, 20), Some([0; 4]));
}
```

Add `//lib/rune/vector:rune_vector` and `@rattle//library/std` to a
Rattle binary or test with `cc_deps = []`. The leaf crate needs no window.
The [indicator example](examples/morph.rt) combines an animated gradient,
a path morph and a trimmed stroke in three adjacent panels.

```sh
bazelisk run //lib/rune/vector/examples:morph -- /tmp/indicator.png
bazelisk test //lib/rune/vector/...
```

## Reuse a path at different times

The vector `Path` stores flattened contours for length and tangent
queries. It accepts SVG path data and converts to and from
`rune_paint::Path`. Build a sampler once when several objects follow the
same route. Use `MorphPath::between` to align unequal contours before
sampling an animated shape.

```rattle
#![dialect(Rust)]

use rune_vector::{Color, MorphPath, Path, TrackEasing, VectorScene,
                  VectorShape, VectorStroke, circle_path};

fn main() {
    let route = Path::from_svg("M 0 10 L 100 10").unwrap();
    let ruler = route.transformed_sampler([0.0, 0.0], [1.0, 1.0]);
    assert_eq!(ruler.sample_at(35.0).unwrap().point, [35.0, 10.0]);

    let square = Path::from_svg("M20 20 H80 V80 H20 Z").unwrap();
    let disc = circle_path([50.0, 50.0], 30.0);
    let morph = MorphPath::between(square, disc, 2.0, TrackEasing::Linear);
    let outline = VectorStroke::new(Color::WHITE, 3.0).trim(0.0, 0.75);
    let scene = VectorScene::new(100.0, 100.0)
        .shape(VectorShape::morph(morph).stroke(outline));
    assert!(!scene.sample_progress(0.5).is_empty());
}
```

`VectorGroup` combines a transform, opacity, optional clip and optional
matte. `VectorScene::paint` appends to a display list inside a clipped
rectangle. `sample_into` clears and reuses a list. For a different rendering
backend, implement `VectorSink` and call `scene.evaluate(time, sink)`.

## Schedule only the next change

A held keyframe can sleep until the next transition. Pass absolute seconds,
the current reduced-motion policy and visibility to `step`. Reuse the
returned deadline on the same clock.

```rattle
#![dialect(Rust)]

use rune_vector::{Color, LiveFrame, Track, VectorPlayer, VectorScene, VectorShape};

fn main() {
    let alpha = Track::at(0.0, 0.2).hold(1.0, 1.0).linear(2.0, 0.2);
    let scene = VectorScene::new(48.0, 48.0)
        .shape(VectorShape::circle([24.0, 24.0], 18.0)
            .fill_color(Color::WHITE).opacity(alpha));
    let mut player = VectorPlayer::new(scene);
    let frame = LiveFrame::default();
    let start = player.step_and_sync(0.0, false, true, &frame);
    assert_eq!(start.next_wake_at, Some(1.0));
    assert!(!frame.read().is_empty());
    let due = start.next_wake_at.unwrap();
    assert!(player.step_and_sync(due, false, true, &frame).changed);
}
```

In a [Rune application](../README.md), `vector(scene.clone())` accepts an
`Arc<VectorScene>` and retains a player at the element key. Use
`vector_fit(scene, VectorFit::Cover)` for a cropped viewport,
`vector_static(scene, seconds, fit)` for one frame, or
`live_vector(&frame, fit)` for an externally driven `LiveFrame`.
[The Lottie importer](../lottie/README.md) builds the same scene type.

## Caveats / Unsupported

- Scene evaluation visits up to 64 nested groups. Path morphs resample
  contours and cap each aligned subpath at 512 vertices. Converting painter
  curves to vector paths loses the original curve control points.
- The default display sink uses the painter's antialiasing policy. The
  scene can retain 64 gradient stops. The display sink reduces large ramps
  to 16 stops. A dash pattern exceeding the segment budget becomes solid.
- Mattes use geometric paths. Luminance modes treat the path as opaque
  white. Inverted modes use an even-odd complement within the viewport.
  Group opacity multiplies the opacity of each child.
- The executable tests cover sampling and rendering. These targets do not
  run Rattle's formal proof checker.

This native Rattle port adapts [Anomaly Rune's vector crate](https://github.com/anomalyco/rune/tree/95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415/crates/rune-vector)
and [shape path, gradient and dash routines](https://github.com/anomalyco/rune/tree/95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415/crates/rune-shape).
Copyright 2026 Anomaly. See the included [MIT license](../LICENSE).
