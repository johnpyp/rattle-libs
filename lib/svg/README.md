# SVG and SVGZ

```rattle
use rattle_svg::{Options, decode};

fn main() {
    let source = br#"<svg viewBox="0 0 24 12"><circle fill="tomato" cx="12" cy="6" r="5"/></svg>"#;
    let image = decode(source, Options { width: Some(96), ..Options::default() }).unwrap();
    assert_eq!(image.intrinsic, [24.0, 12.0]);
    assert_eq!((image.width, image.height), (96, 48));
    assert_eq!(image.rgba.len(), 96 * 48 * 4);
}
```

Add `//lib/svg:rattle_svg` to your dependencies. The same byte API accepts
UTF-8 SVG and gzip-compressed SVGZ. `Image.rgba` holds tightly packed,
top-to-bottom, straight-alpha sRGB RGBA8 pixels. Run the
[observatory postcard](examples/observatory.rt) with
`bazelisk run //lib/svg:observatory -- /tmp/observatory.png`.

## Choose a size

- No explicit size uses `scale` times the intrinsic size, defaulting to 2×.
- One side determines the other. Two sides fit the image inside a box.
  Set `cover: true` to cover the box and crop the excess in your painter.
  Both modes preserve the intrinsic aspect ratio.
- `sniff` looks for an SVG root in the first 64 KiB, including declarations,
  comments and namespace prefixes. `probe` compiles and checks the requested
  output dimensions, including embedded resources. It skips the final raster.

## Reuse a document

```rattle
use rattle_svg::{CompiledSvg, RenderOptions, SvgOptions};

fn main() {
    let source = br#"<svg viewBox="0 0 8 8"><path fill="currentColor" d="M0 0H8V8H0Z"/></svg>"#;
    let doc = CompiledSvg::parse(source, &SvgOptions::default()).unwrap();
    for side in [16, 32, 64] {
        let frame = doc.render(&RenderOptions {
            target_px: [side, side],
            current_color: Some([8, 65, 148, 255]),
            ..RenderOptions::default()
        }).unwrap();
        assert_eq!(&frame.data()[..4], &[8, 65, 148, 255]);
    }
}
```

`render` returns a premultiplied `Pixmap`. Call `into_straight_rgba` to
convert its buffer in place. `compile_icon_plan` accepts a bare icon fragment
and view box. Its `to_canvas_ops` method exports compatible paths, clips and
paint, returning `None` when rasterization is required.

## Supply resources

The library reads no paths, URLs or system fonts. External references are
ignored. Nested SVG data URLs are parsed under reduced limits.

- To render text, add in-memory SFNT or TTC files with
  `FontSet::add_font_bytes`, optionally call `set_fallback_family`, then set
  `options.svg.fonts = Some(Arc::new(fonts))`. `blobs()` yields the original
  files in insertion order. Cache keys can include these files and the
  explicit `fallback_family()`.
- Inline PNG, JPEG, GIF and WebP data are header-checked. Supply
  `options.svg.raster_header_check` and `options.svg.raster_decode` to use
  your own bounded codec. The decoder receives the declared media type
  and encoded bytes. Return `Some(DecodedRaster)` for straight RGBA8 or
  `None` to skip the image. The [Rune image adapter](../rune/image/src/decode/vector.rt)
  demonstrates MIME checks and shared limits.

## Caveats / Unsupported

- This is a static SVG renderer. It runs no scripts, animation, HTML layout
  or external stylesheets. Text and embedded raster images require explicit
  resources. Unsupported elements, CSS features and filter primitives can
  be skipped.
- The byte API caps both input and expanded SVGZ at 32 MiB and output at
  4096 pixels per side. Default scaling stops at that size. Oversized explicit
  requests fail. Lower `max_bytes`, `max_side` and `max_pixels` for smaller
  workloads. `CompileBudget` also limits nodes, XML depth, CSS work, references,
  text expansion and raster allocations. These counters do not measure total
  process memory or work performed by caller callbacks.
- A prefix can be inconclusive. Full decoding verifies gzip members,
  checksums and trailers. Embedded Base64 accepts whitespace, URL-safe
  digits and optional padding, and rejects invalid padding or unused bits.

## Provenance and tests

This native Rattle port follows
[Rune SVG at 95bb1eb0bae3](https://github.com/anomalyco/rune/tree/95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415/crates/rune-svg)
under [MIT](LICENSE), with [BSD-licensed](LICENSE-BSD-3-CLAUSE) Skia and
tiny-skia-path stroke algorithms. Run `bazelisk test //lib/svg:all`.
The [pixel references](src/image/parity.rt) cover paths, gradients, patterns,
masks, filters, nested SVG and caller-supplied fonts. Tests compare RGBA
checksums from the pinned renderer and the complete SVG and SVGZ outputs.
