# Rune core

```rust
use rune_core::{Color, Rect, hex, tok};

fn palette(dark: bool) -> (Color, Color) {
    let theme = tok::theme(dark);
    let accent = hex("#4579db").unwrap();
    (theme.bg.mix(accent, 0.12), theme.text)
}

fn main() {
    for dark in [false, true] {
        let (background, label) = palette(dark);
        println!("{} on {}", label.hex(), background.hex());
    }
}
```

Run [the complete example](examples/palette.rt) with `bazelisk run //lib/rune/core:palette`. Check it with `bazelisk test //lib/rune/core:palette_test`.

Depend on `//lib/rune/core:rune_core` for geometry, input, state machines and design tokens. The [input events](src/input.rt) and [geometry](src/geometry.rt) are shared by offscreen and Linux hosts.

## Coordinates and input

A `Rect` stores left, top, width and height in logical points. Left and top edges are inclusive. Right and bottom are exclusive, so a point on a shared edge belongs to one control. Multiply by `Env::display_scale()` only at the display boundary.

Use `KeyEvent::logical()` for navigation and shortcuts. A physical binding can use the optional `code`. On Linux, Control provides both `cmd` and `ctrl`. Accept committed text through `Event::Text` and show temporary IME text from `Event::Preedit`. File drops carry paths. An application chooses whether to open them.

## Locale

Pass a locale tag to `DecimalSymbols::from_locale` and `DateFieldFormat::from_locale` to pick separators and date ordering. `hour_cycle::from_locale_tag` returns the preferred hour cycle if one can be determined. The caller supplies the tag, allowing a local UI to use its own settings with a remote service.

## Appearance

- `hex` parses sRGB strings. `Color::srgb` takes a packed RGB integer. A `Color` stores linear channels, with alpha separate. `Color::hex` emits an 8-bit sRGB string including alpha.
- `oklch_mapped` maps to sRGB. `oklch_wide` and the P3 conversions retain extended values. Use `mix_premul` to interpolate across a transparent edge.
- `tok::theme(dark)` supplies base palettes. `tok::type_`, `tok::space` and `tok::radius` provide common sizes. Pass a `TextStyle` to [Rune text](../text/README.md) for shaping.
- Dynamic family names and font settings share a bounded interning pool. Use `Family::try_intern` if refusal to admit a new name matters. Only pass intended font settings to this process-lifetime pool.

Adapted from Anomaly Rune's `rune-core` at `95bb1eb0` under the [MIT license](../LICENSE).

## Caveats / Unsupported

- `Env` carries the scale and appearance hint supplied by the host.
- The current [paint](../paint/) surface produces sRGB RGBA8. Extended color calculations do not enable HDR output.
- Font availability and OpenType behavior depend on the text backend. This package performs no native input or rendering on its own.
