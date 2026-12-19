# Rune text

Shape a string once and share its layout across measurement, painting and editing.

```rattle
#![dialect(Rust)]
use rune_text::{Layout, Point, TextStyle};

fn main() {
    let title = Layout::new("Crossing at dawn", TextStyle::new(28., 600.), Some(280.));
    let byte = title.hit_test(Point::new(32., 10.));
    let word = title.word_at(byte);
    let boxes = title.selection(word.clone());
    let caret = title.caret(word.end);
    assert_eq!(&title.text()[word], "Crossing");
    assert!(!boxes.is_empty() && caret.x > boxes[0].x);
}
```

Add `//lib/rune/text:rune_text` and `@rattle//library/std` to a hosted target with `cc_deps = []` and `proved = False`. All coordinates above are logical points relative to the layout's top left. Text indices are UTF-8 byte offsets. Hit testing and selection snap to Unicode grapheme boundaries. The original string is available through `text()`.

## Rich text and display lists

```rattle
#![dialect(Rust)]
use rune_paint::DisplayList;
use rune_text::{Color, Options, Point, Span, TextStyle, TextSystem};

fn main() -> Result<(), String> {
    let mut fonts = TextSystem::default();
    let ink = Color::srgb(0x1d55c1);
    let paragraph = fonts.rich(
        "Plan the crossing before sunset.",
        TextStyle::new(18., 400.).lh(27.),
        &[
            Span::new(9, 17).bold().color(ink).underline(ink),
            Span::new(25, 31).strike(Color::srgb(0xb0324e)),
        ],
        Options { width: Some(220.), ..Options::default() },
    );
    let mut list = DisplayList::new();
    list.text(Point::new(20., 16.), paragraph, Color::BLACK);
    let frame = list.render(520, 240, 2., Color::WHITE).map_err(|e| e.to_string())?;
    let png = frame.png().map_err(|e| e.to_string())?;
    std::fs::write("crossing.png", png).map_err(|e| e.to_string())
}
```

Add `//lib/rune/paint:rune_paint` to draw the list. Later spans win on overlaps. Use `strike(color)` for a deletion. It can share a span with `underline(color)` and follows the text through wrapping and direction changes. A span can also specify a weight, italic, monospace, size or padded background. Use `reflow(Some(width))` for a different width. A layout clone shares its shape and most recent glyph positions.

Keep a `TextSystem` per client or document. It reuses shapes, then shares glyph and decoration pixels between layouts, including differently colored text. The default 8 MiB budget reserves 1 MiB for pixels and their keys. `with_capacity(bytes)` reserves one eighth for this pool, capped at 2 MiB and 4,096 entries. Budgets under 8 KiB skip the pool. Oversized pixels still draw, without displacing smaller masks.

`clear()` and font changes detach the old pool. Retained layouts still draw with their original fonts. Use `with_capacity(0)` for sensitive text to skip retention by the text system. Standalone layouts and retained display lists keep their own strings until released.

## Editing a document and shortening a path

```rattle
#![dialect(Rust)]
use rune_text::{Elide, Options, TextStyle, TextSystem};

fn main() {
    let mut fonts = TextSystem::default();
    let style = TextStyle::new(14., 400.).mono();
    let rows = Options { width: Some(220.), by_line: true, ..Options::default() };
    let before = fonts.rich("header\nold\nend", style, &[], rows);
    let after = fonts.rich("header\n🐾 new\nend", style, &[], rows);
    assert_eq!(before.visual_line(7), 7..10);
    let end = after.visual_line(after.text().len());
    assert_eq!(&after.text()[end], "end");
    let reveal = after.with_opacity(&[(7, 0.5), (16, 1.)]);
    assert_eq!(reveal.caret(7), after.caret(7));

    let path = "workspace/crates/runtime/src/lib.rt";
    let narrow = fonts.rich(path, style, &[], Options {
        width: Some(100.),
        max_lines: Some(1),
        elide: Elide::Middle,
        ..Options::default()
    });
    assert!(narrow.is_ellipsized());
    assert_eq!(narrow.text(), path);
    assert!(!narrow.reflow(Some(420.)).is_ellipsized());
}
```

Use `by_line` for changing multiline documents. `TextSystem` caches paragraphs at hard breaks and can reuse the previous document’s unchanged prefix and suffix while the caller still holds it. Each label remains one selectable string. Rich span ranges, glyph clusters, selection and hit testing all use offsets into that string. CRLF remains one break. Paragraphs sharing direction or blank-line metrics stay together when needed. Soft wrapping still depends on width.

Use `layout.with_opacity(&[(byte, alpha), ...])` to reveal part of a line without reshaping it. Each stop applies up to the next. Alpha values are clamped to 0–1, with NaN treated as transparent. Earlier text stays fully visible. Stops inside a grapheme move to its end, and a later stop at the same boundary wins. `with_opacity(&[])` restores full coverage. The first byte of a shaped cluster controls all its glyphs, including overhangs and ligatures. Underlines, backgrounds and strike marks follow visual selection intervals.

With a line limit and finite width, `Elide::End` keeps the beginning, `Elide::Head` keeps the suffix and `Elide::Middle` keeps both ends when they fit. The [runtime](../runtime/README.md) exposes `.by_line()`, `.truncate()`, `.truncate_head()` and `.truncate_middle()`. The truncation helpers preserve explicit minimum widths and ignore text input fields.

## Bidirectional navigation

```rattle
#![dialect(Rust)]
use rune_text::{Layout, TextStyle};

fn main() {
    let line = Layout::new("abc אבג", TextStyle::new(18., 400.), None);
    let (strong, weak) = line.carets(4);
    assert_ne!(strong.x, weak.x);
    assert!(line.selection(1..6).len() >= 2);
    let next = line.visual_move(1, true);
    assert_eq!(next, 2);
}
```

`TextDir::Auto` uses the first strong character outside directional isolates. `TextDir::Fixed(Flow::Rtl)` fixes the base direction. `TextDir::Plaintext(None)` resolves each paragraph independently. Use `move_line(byte, down, goal_x)` to retain a column across shorter lines. `visual_line`, `line_edge`, `visible_byte_range` and the previous/next grapheme methods work on the same layout.

## Fonts and pixels

The Linux backend calls Pango, FreeType through PangoCairo, Fontconfig, FriBidi and Cairo in process. It requires Pango 1.50 or later. No window system is needed. On Debian 13 the runtime packages include `libpangocairo-1.0-0`, `libpangoft2-1.0-0`, `libfontconfig1`, `libfribidi0` and their dependencies.

The default sans faces are Inter Regular, Medium and SemiBold from [Rune’s pinned assets](https://github.com/anomalyco/rune/tree/95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415/crates/rune-text-fonts/assets). `TextStyle::mono()` uses [IBM Plex Mono](https://github.com/IBM/plex/tree/1da12f02587b630c07e92692d21492d722f53614/packages/plex-mono/fonts/complete/ttf) in Regular (400), Medium (500), SemiBold (600) and Bold (700), each with a matching italic. `Span::bold()` selects SemiBold. Adding `.italic()` selects SemiBold Italic. These faces use the same advances, so emphasizing a word preserves the terminal grid.

The embedded files travel with the [Inter license](fonts/LICENSE.Inter), [Plex license](fonts/LICENSE.IBMPlexMono), [Plex provenance and checksums](fonts/NOTICE.IBMPlexMono) and Rune’s [MIT notice](../LICENSE). Private Fontconfig aliases keep them distinct from similarly named system fonts.

Use `Family::Named("Noto Sans, sans-serif")` or `Family::SystemMono` for installed fonts. `installed_families()` lists available names. `add_font_checked(bytes)` registers a trusted font in Rune's process-private font map and reports its family names. It leaves installed fonts untouched. Existing layouts keep their original font map. Recreate the layout to use the new font.

`glyphs()` reports resolved families, byte clusters, font glyph IDs, origins, directions and advances in visual order. `rasterize(scale)` emits drawable masks and decorations in paint order. Each mask has a device-pixel offset, a `GlyphSource` and an optional ink override. Custom painters can call `glyph.tint(default_color)` to combine span colors with cluster opacity. Color glyphs use only the resulting alpha. Its pixels are tightly packed A8 coverage or straight-alpha sRGB RGBA8 for color glyphs. Zero-ink spaces have advances but no mask.

Use `same_shape(&other)` to recognize a retained clone of an immutable layout. `raster_bounds(scale)` gives the union of the actual bitmap rectangles, including decoration pixels, before transforms or filtering. This rectangle is in device pixels relative to the layout origin and can extend beyond `size()`. The first query may rasterize. At the last scale the bounds stay available after pixel eviction. An invalid scale or completely empty ink returns `None`.

## Examples and verification

```sh
bazelisk test //lib/rune/text/...
bazelisk run //lib/rune/text:reader -- /tmp/reader.png
bazelisk run //lib/rune/text:specimen -- /tmp/specimen.png
```

[Reader](examples/reader.rt) lays out an English paragraph, selects a word and paints the result. [Specimen](examples/specimen.rt) demonstrates Arabic selection, mixed-direction fallback, emoji, rich spans and monospace text. Both programs have headless rendering tests. The [paired shape tests](src/parity.rt) compare glyph IDs, UTF-8 clusters, positions and advances against HarfBuzz loading all eleven source faces directly. The [monospace test](src/tests.rt) checks cell positions, distinct rasterized pixels and increasing ink coverage across weights at 1× and 2×. The [Rattle geometry contracts](geometry/README.md) prove the byte intersection and padded glyph dimensions used by the implementation. Native shaping, font correctness and pixel appearance remain outside those proofs.

## Reproducing the text benchmarks

Run the [headless benchmark](examples/bench.rt) from the repository root. The second command repeats it in five independent test processes.

```sh
bazelisk run //lib/rune/text:bench
bazelisk test //lib/rune/text:bench_test --runs_per_test=5 --nocache_test_results --test_output=all
```

- The raster test draws 256 distinct terminal rows after one warm-up label. It compares standalone layout caches with a shared `TextSystem` at 1×, repeated 1×, 2× and back to 1×. The bitmap count measures distinct live allocations at 1×.
- The edit test builds 256 and 1,200 plain or highlighted lines. It keeps the previous layout live, changes one ASCII byte in the middle line nine times, and reports initial shaping and median edit time. `by_line=false` shapes the full document with the same owner budget.
- Both report microseconds. Compare the medians across runs on the same machine and build configuration. Assertions check pixels and geometry outside the timed sections. No timing threshold is enforced.

The verified configuration used Rattle `3237c1496bb7`, Pango 1.56.3, Cairo 1.18.4, HarfBuzz 10.2.0 and embedded IBM Plex Mono from `@ibm/plex-mono` 1.1.0. Each run prints the loaded library versions. Timings cover CPU text work only. They exclude GPU uploads, frame composition and editor state updates.

## Caveats / Unsupported

- The current backend targets Linux. Embedded fonts require anonymous memory files and access to `/proc/self/fd`. If those files cannot be registered, Fontconfig selects an installed fallback. System fallback coverage, synthesized styles and color emoji vary with installed fonts. Check `missing_glyphs()` for missing coverage.
- Pango controls shaping and line breaks. Bidirectional text follows its visual order. Vertical text, inline widget boxes and custom measuring engines are unsupported. The [GPU renderer](../gpu/README.md) manages texture storage separately.
- With a finite width, `max_lines: Some(1)` ellipsizes the whole layout. Larger limits apply per paragraph. Pango chooses the break positions. There is no custom ellipsis string or guaranteed retained suffix length. An embedded NUL displays as a space and keeps its original byte position.
- Paragraph reuse is opt-in through `TextSystem`. Standalone, zero-budget and line-clamped text uses a single native layout. Rebuilding a document still scans the source and assembles its rows. Crossing an RTL paragraph boundary can shape that neighboring pair for visual cursor movement.
- Underline and strike positions are calculated from line geometry and type size. Individual fonts’ decoration metrics can differ. Changing width with `reflow` shapes a new layout.
- Cairo mask generation skips invalid scales and glyphs wider or taller than 4096 pixels. Cache estimates exclude native allocator overhead and externally retained layout clones.
