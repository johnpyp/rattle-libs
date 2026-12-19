# Rune Lottie

Read Bodymovin JSON, sample an authored frame, then draw it through Rune's
native display list. This example needs no display server.

```rattle
#![dialect(Rust)]

use rune_lottie::LottieAnimation;
use rune_paint::Color;

fn main() {
    let source = r##"{
        "w":64,"h":32,"fr":30,"ip":10,"op":40,
        "layers":[{"ty":1,"sw":32,"sh":32,"sc":"#1296cc"}]
    }"##;
    let clip = LottieAnimation::from_json_str(source).unwrap();
    assert_eq!(clip.duration_secs(), 1.0);
    let list = clip.sample_frame(25.0);
    let frame = list.render(64, 32, 1.0, Color::TRANSPARENT).unwrap();
    assert_eq!(frame.pixel(16, 16), Some([18, 150, 204, 255]));
    assert_eq!(frame.pixel(48, 16), Some([0; 4]));
}
```

Use `//lib/rune/lottie:rune_lottie`, `//lib/rune/paint:rune_paint` and
`@rattle//library/std` with `cc_deps = []`. A [Rune app](../README.md)
can use `rattle_rune::lottie` for both the module and the element.
The [Coastal relay example](examples/relay.rt) plays a moving signal over
a [vector landscape](examples/coast.rt). Pause, restart or select a station.
Pass `--snap` to capture the same view offscreen.

```sh
bazelisk run //lib/rune/lottie/examples:relay
bazelisk run //lib/rune/lottie/examples:relay -- --snap /tmp/relay.png --dark --at 1
bazelisk run //lib/rune/lottie/examples:relay -- --scene east --size 340x400 --snap /tmp/east.png
bazelisk test //lib/rune/lottie/...
```

## Play a marker

A `LottiePlayer` uses absolute seconds on the caller's clock. Markers
and `seek_frame` use the composition's original frame numbers.

```rattle
#![dialect(Rust)]

use rune_lottie::{LottieAnimation, LottiePlayer};

fn main() {
    let source = r#"{
        "w":40,"h":40,"fr":20,"ip":0,"op":80,
        "markers":[{"cm":"Arrival","tm":40,"dr":20}],
        "layers":[{"ty":1,"sw":8,"sh":8,
            "ks":{"p":{"a":1,"k":[{"t":0,"s":[0,16]},{"t":80,"s":[32,16]}]}}}]
    }"#;
    let clip = LottieAnimation::from_json_str(source).unwrap();
    let mut player = LottiePlayer::new(clip).with_fps(30.0);
    assert!(player.play_marker("Arrival"));
    player.step(0.0, false, true);
    player.step(0.5, false, true);
    assert!((player.current_frame() - 50.0).abs() < 0.01);
    assert!(!player.sample().is_empty());
}
```

For a window, keep `LottieControl::from_player(player)` in application
state. `lottie(&control)` fits the clip into the element. `lottie_fit`
accepts an explicit `VectorFit`. The canvas repaints on a playback command
or a due sample. Invisible, paused and reduced-motion presentations can
sleep. Use `lottie_static(clip, seconds, fit)` with an `Arc<LottieAnimation>`
for a still frame.

## Choose an animation and supply images

`LottieAnimation::from_bytes` accepts JSON or a dotLottie archive.
`DotLottieArchive::open` also lets you inspect `manifest()` and
`animation_ids()` before selecting `load_animation(id)` or `load_default()`.

Embedded bytes resolve first. For external references, the application
can supply an explicit collection of images. The loader never opens paths
or follows URLs. An unresolved layer produces a warning.

```rattle
#![dialect(Rust)]

use rune_lottie::{LottieAnimation, LottieLimits};
use rune_paint::FrameRgba;
use std::sync::Arc;

fn main() {
    let source = br#"{
        "w":12,"h":12,"fr":1,"ip":0,"op":1,
        "assets":[{"id":"light","p":"light.png","w":12,"h":12}],
        "layers":[{"ty":2,"refId":"light"}]
    }"#;
    let pixel = FrameRgba::new(1, 1, vec![32, 210, 180, 255]).unwrap();
    let png: Arc<[u8]> = Arc::from(pixel.png().unwrap());
    let limits = LottieLimits { max_image_pixels: 1, ..LottieLimits::default() };
    let clip = LottieAnimation::from_json_with_resolver(source, &limits, |asset| {
        (asset.id == "light").then(|| png.clone())
    }).unwrap();
    assert!(clip.warnings().is_empty());
    assert_eq!(clip.drawable_image_asset_ids().len(), 1);
}
```

## Caveats / Unsupported

- The importer handles common 2D shape and solid layers, transforms, paths,
  morphs, gradients, dashes, trims, repeaters, parent chains, precompositions,
  markers and supported mask and matte forms. It skips text and expressions,
  flattens 3D layers and approximates some effects and blend modes. Inspect
  `warnings()` and the [vector rendering limits](../vector/README.md).
- Referenced image assets use the first frame supported by the
  [native image decoder](../image/README.md). Repeated layers share the
  same decoded pixels. The default combined decoded budget is 16,777,216
  pixels. Encoded bytes and decoder scratch have separate limits.
- `LottieLimits` caps JSON input at 4 MiB, 64 levels and 250,000 values by
  default. The JSON reader rejects duplicate keys and caps depth at 128.
  Precomposition references are limited separately to 16 levels by default
  and never expand beyond the vector renderer’s 64-level group limit.
  `DotLottieLimits` defaults to 16 MiB compressed, 8 MiB per extracted
  entry, 32 MiB total and 256 entries. The ZIP reader supports stored and
  DEFLATE entries and checks size, expansion ratio and CRC-32. ZIP64,
  encrypted entries and multi-disk archives are unsupported.
- Manifest themes and state machines are metadata only. These packages
  run executable tests without a formal proof of the importer or renderer.

This native Rattle port adapts [Anomaly Rune's Lottie importer](https://github.com/anomalyco/rune/tree/95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415/crates/rune-vector/src/lottie).
Copyright 2026 Anomaly. See the [MIT license](../LICENSE).
