# rattle_latex_image

```rattle
#![dialect(Rust)]
use rattle_latex::parse;
use rattle_latex_image::{Options, render};

fn main() -> Result<(), String> {
    let formula = parse(r"x=\frac{-b\pm\sqrt{b^2-4ac}}{2a}")
        .map_err(|e| e.to_string())?;
    let options = Options { em: 48., padding: 6, ..Options::default() };
    let image = render(&formula, options).map_err(|e| e.to_string())?;
    let png = image.png().map_err(|e| e.to_string())?;
    std::fs::write("quadratic.png", png).map_err(|e| e.to_string())
}
```

Add `//lib/latex:rattle_latex`, `//lib/latex/image:rattle_latex_image` and
`@rattle//library/std` to your hosted binary. Use `cc_deps = []` on that
binary. The image library supplies its own HarfBuzz and FreeType link flags.

The parser keeps the original source. Reuse its `Formula` across theme and
size changes. A bare expression or `$$...$$` uses display style. Wrap inline
math in `$...$` for smaller fractions and side scripts on sums.

## Fitting an inline formula

```rattle
#![dialect(Rust)]
use rattle_latex::parse;
use rattle_latex_image::{Error, Options, render};

fn main() -> Result<(), String> {
    let formula = parse(r"$\sum_{i=1}^n x_i$").map_err(|e| e.to_string())?;
    let options = Options {
        em: 30.,
        padding: 2,
        max_width: 160,
        max_height: 48,
        foreground: [235, 241, 255, 255],
        background: [20, 32, 49, 255],
    };
    match render(&formula, options) {
        Ok(image) => {
            let baseline_y = 72i32;
            let top = baseline_y - image.baseline as i32;
            println!("{} × {} at y={top}", image.width(), image.height());
            let bytes = image.pixels.rgba();
            assert_eq!(bytes.len(), image.width() as usize * image.height() as usize * 4);
        }
        Err(Error::DoesNotFit | Error::MissingGlyph(_)) => println!("{}", formula.source()),
        Err(e) => return Err(e.to_string()),
    }
    Ok(())
}
```

Dimensions and baseline are physical pixels measured from the top left.
`Image::pixels` is a shared `Arc<Pixels>` with tightly packed, straight-alpha
sRGB RGBA8 rows. Cloning an image shares the raster. The default background
is transparent. Both foreground and background accept partial opacity.

The requested em sets the initial font size, 32 px by default. The renderer
shapes once, scales the whole layout uniformly to fit and checks actual ink
bounds including italic overhangs. Padding stays fixed. It returns
`Error::DoesNotFit` when the available area cannot accommodate the expression
at an 8 px base em. Use the original source or the core library's cell drawing
as a fallback.

## Programs

```sh
bazelisk run //lib/latex/image:equation -- /tmp/integral.png '\int_0^\infty e^{-x^2}\,dx' 52
bazelisk run //lib/latex/image:gallery -- /tmp/math.png
bazelisk run //lib/latex/image:gallery -- /tmp/night.png dark
bazelisk test //lib/latex/image/...
```

The [equation program](examples/equation.rt) takes a path, formula and em
size. The [two-column gallery](examples/gallery.rt) aligns labels on a
baseline and places eight independent formulas on a shared canvas.

## Fonts and deployment

The Linux LP64 backend calls `libharfbuzz.so.0` and `libfreetype.so.6`
directly. Include both libraries and their shared-library dependencies in
a self-contained installation. Fonts are unmodified TrueType files embedded
as Base64 in the executable. Rendering needs no installed fonts, font
configuration, display server, TeX distribution, subprocess or network.

- [DejaVu Math TeX Gyre](https://github.com/dejavu-fonts/dejavu-fonts/releases/tag/version_2_37)
  from DejaVu 2.37 provides the MATH constants, glyph variants and extender
  assemblies. Include the [DejaVu notices](LICENSE.dejavu).
- [KaTeX 0.19.1](https://registry.npmjs.org/katex/0.19.1) supplies
  `dist/fonts/KaTeX_AMS-Regular.ttf` and `dist/fonts/KaTeX_Main-Regular.ttf`.
  The renderer opens them on demand for symbols missing from the primary
  face. Include the [font notices](LICENSE.katex-fonts) and the
  [KaTeX package notice](../data/LICENSE.katex). The fonts carry
  [SIL Open Font License 1.1](https://openfontlicense.org/open-font-license-official-text/)
  notices in their own name tables.

## Verification

[Catalog tests](symbols.py) pin all three decoded font files by SHA-256 and
render all 452 named commands and their mixed-font text equivalents. The
[table reader](src/tables.rt) compares HarfBuzz with a separate decoding of
all 4,282 advance widths, 56 MATH constants, 644 variants and 370 parts in
118 assemblies. [Pixel tests](src/bitmap/direct.rt) compare the public
renderer against FreeType's direct character API across five sizes and
three faces. [Layout tests](src/tests.rt) exercise sizing, joins, baseline
placement, alpha composition and PNG round trips.

The checked [Rattle contracts](geometry/src/lib.rt) establish exact margin
subtraction and mask intervals for all integer inputs, including rejection
when an interval would overflow. The proofs cover those production helpers.
Native library behavior, the ABI, floating-point layout and visual fidelity
are tested separately and remain outside the proof.

## Caveats / Unsupported

- Syntax follows [rattle_latex](../README.md). The renderer has no macro
  engine, general paragraph layout, arbitrary font selection or bidirectional
  paragraph resolver. A scalar missing from all three faces returns
  `Error::MissingGlyph`.
- Math spacing follows the core expression classes and the bundled font's
  MATH table. Metrics can differ from TeX or browser renderers. When a
  symbol such as an angle bracket lacks an assembly, the largest designed
  outline can stretch up to 12 times along its long axis.
- Inputs require a finite em from 8 through 512 px. Work limits include
  96 layout levels, 16,384 drawing items, 512 repeats of any extender,
  a 16-megapixel canvas and bounded intermediate masks. Excess work returns
  `Error::Limit`. Small script glyphs may be below the base em.
