# Rune Font

Shape a run in an OpenType face supplied as bytes. Add `//lib/rune/font:rune_font` to your Rattle dependencies. This example measures “Café AV” at 18 pixels per em in each font you pass on the command line.

```rattle
#![dialect(Rust)]

use rune_font::FontRef;

fn main() {
    for path in std::env::args().skip(1) {
        let data = std::fs::read(&path).expect("read font");
        let font = FontRef::from_data(&data).expect("parse first face");
        let scale = 18.0 / f32::from(font.head().unwrap().units_per_em);
        let run = font.shape_run("Café AV", scale).expect("shape text");
        let width: f32 = run.glyphs().iter().map(|g| g.x_advance).sum();
        println!("{path}  {width:.2} px");
    }
}
```

The [shape example](examples/shape.rt) accepts your own text and prints each glyph ID, original UTF-8 byte offset, origin and advance.

```sh
bazelisk build //lib/rune/font:shape
bazel-bin/lib/rune/font/shape /path/to/font.ttf "Café AV"
```

## From bytes to outlines

- `FontRef` borrows the supplied slice. `from_data` opens face zero. For a collection, use `face_count` and `FontRef::from_index`. Read `name`, `cmap` and metrics on demand. Each parser can report a `FontError` even if the directory was valid.
- `shape_run` guesses script and direction for a single run at the default variation settings. Pass `1.0` for unscaled design units. Glyphs are in visual order. A cluster can cover several characters, and several glyphs can share a cluster.
- At each glyph, add its offsets to the current pen. Call `font.outline_glyph_scaled(glyph.gid, &[], scale, &mut scratch, &mut sink)` with a reusable `GlyphScratch` and your `OutlineSink`. The sink receives moves, lines, quadratic and cubic curves, and contour closures. Flip y when drawing into a downward-positive surface. Move the pen by the shaped advances, including for whitespace.
- For repeated runs, reuse a `ShapePlan` and `ShapeBuffer` with the same face, script, language, direction, features and variation coordinates. `normalize_coords` converts user axis values such as `(tags::WGHT, 650.0)` into normalized coordinates. Pass the same coordinates to planning, shaping and outlining.
- For custom clusters, neighboring text and ranged features, build a `Shaper` via `ShaperData::new(&font)` followed by `data.shaper(&font).build()`. Use `try_shape` to retain errors. The convenience `Shaper::shape` returns an empty buffer on failure.

## Coverage

The reader supports TrueType, CFF and CFF2 outlines, variable fonts, OpenType and Apple layout, complex scripts, TrueType bytecode hinting and light autohinting. `audit` exposes checked layout tables. For color glyphs, use `ColorPainter` with COLR/CPAL, or select embedded bitmap strikes and SVG documents.

`bazelisk test //lib/rune/font:all` runs the [upstream behavior tests](tests/), internal cases and the command-line example’s tests. See [provenance and fixture licenses](NOTICE.md).

## Caveats / Unsupported

- No font discovery, implicit fallback or host text services. An absent mapping can yield glyph zero. The caller chooses whether to retry with another face.
- Split paragraphs into runs and resolve bidirectional layout before shaping. The library does not break lines or rasterize outlines.
- Supply decoded SFNT or TTC bytes. Decode WOFF and WOFF2 outside the reader. Embedded image and SVG bytes stay under caller control.
- The Linux build always includes AAT, autohinting and TrueType hinting. Upstream Cargo feature switches and browser-specific stubs are omitted.
