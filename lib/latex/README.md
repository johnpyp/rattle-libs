# rattle_latex

```rattle
#![dialect(Rust)]
use rattle_latex::{Error, Stream};

fn main() -> Result<(), Error> {
    let mut input = Stream::new();
    input.push(br"$$\frac{1}{")?;
    assert!(!input.preview()?.complete);
    input.push(br"x^2}$$")?;
    let formula = input.finish()?;
    assert_eq!(formula.inline()?, "1/x²");
    assert_eq!(formula.draw(12)?.text(), " 1\n────\n x²");
    Ok(())
}
```

Add `//lib/latex:rattle_latex` and `@rattle//library/std` to a hosted
program. For a complete string, `parse(source)?` returns the same `Formula`.
Keep it through resizes and call `draw(columns)` again. `Drawing::rows()`
holds unpadded lines, `width()` counts display cells, and `baseline()`
gives the zero-based row to align with neighboring text.

Try the [gallery](examples/src/main.rt) with `bazelisk run //lib/latex/examples:equations`
or pass individual expressions after `--`. A few of its terminal drawings follow.

```text
          ┌────────
     −b ± √b² − 4ac
x = ────────────────
           2a

              ┌─
⌠∞  −x²       √π
⎮  e    dx = ────
⌡0            2

    ⎛1    α ⎞
    ⎜     1 ⎟
A = ⎜−β  ───⎟
    ⎝     2 ⎠

f(x) = x² + 2x + 1
     = (x + 1)²
```

## Parsing and rendering

- Bare expressions, `$$…$$` and `\[…\]` use display style. `$…$` and
  `\(…\)` use inline style. The [Markdown renderer](../markdown/terminal.md#mathematics)
  recognizes these delimiters in prose and streams unfinished expressions.
- `Formula::source()` keeps the original bytes as text. `expression()`
  exposes a typed [tree](src/model.rt) for other renderers. The
  [image library](image/) rasterizes the same formula to RGBA and PNG.
- The grammar covers operators, Greek letters, scripts and limits, fractions,
  binomials, radicals, accents, stretchy delimiters, text, font styles,
  matrices, cases, arrays with `l`, `c` and `r` columns, and aligned equations.
  Terminal letters and scripts use Unicode where available. A wide display
  returns `ErrorKind::Width` so the caller can choose compact text or source.
- `Stream::push` accepts arbitrary UTF-8 boundaries. Ask for `preview()` once
  per repaint. Missing operands may show as `□`. `finish()` requires a
  complete expression. A failed push leaves the previous prefix unchanged.
  `clear()` discards a cancelled stream.

## Checks and provenance

Run `bazelisk test //lib/latex/...`. The [geometry module](geometry/README.md)
checks overflow-safe containment, centering and baseline alignment with
Rattle proofs. Parser, typesetting and rasterization behavior is covered by
tests. The [symbol table](src/symbols.tsv) derives from
[KaTeX v0.19.1](https://github.com/KaTeX/KaTeX/blob/v0.19.1/src/symbols.ts)
under its [MIT license](data/LICENSE.katex). Verify a local upstream checkout
with `python3 lib/latex/data/symbols.py /path/to/src/symbols.ts --check`.
The generator checks the pinned input digest. Builds use the checked-in table.

## Caveats / Unsupported

- This is an inert math grammar. Macro definitions, file inclusion,
  links, shell commands and packages have no execution path. Unsupported
  syntax returns an `Error` with a byte offset. Sanitize source before
  displaying it in a terminal.
- `Limits` can lower the hard caps of 64 KiB of input, 8,192 parser tokens,
  40 nesting levels, 1,024 grid cells, 512 rows and 131,072 layout cells.
- `preview()` can display a recoverable prefix. Use `finish()` or `parse()`
  to validate a complete expression before storing it.
- Terminal widths follow the cell-width tables available to the renderer.
  Font coverage and ambiguous-width settings can change how a terminal
  displays the result. A narrow drawing can require compact text or source.
- The [cell proofs](geometry/README.md#contracts) cover containment,
  centering and baseline placement. They do not establish parser correctness
  or exact font metrics. The optional [image renderer](image/README.md)
  uses Linux native font libraries, separate pixel budgets and
  [integer bounds checks](image/geometry/README.md).
