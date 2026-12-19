# Formula image bounds

The [public renderer](../README.md) reserves the requested padding on
both sides before fitting a formula. Even the smallest formula needs
some room left for ink.

```rattle
#![dialect(Rust)]
use rattle_latex::parse;
use rattle_latex_image::{Error, Options, render};

fn main() -> Result<(), String> {
    let formula = parse(r"\frac{1}{2}").map_err(|e| e.to_string())?;
    let area = Options { max_width: 96, max_height: 80, padding: 4, ..Options::default() };
    let image = render(&formula, area).map_err(|e| e.to_string())?;
    assert!(image.width() <= area.max_width && image.height() <= area.max_height);
    let narrow = Options { max_width: 8, ..area };
    assert!(matches!(render(&formula, narrow), Err(Error::DoesNotFit)));
    Ok(())
}
```

Use `//lib/latex:rattle_latex`, `//lib/latex/image:rattle_latex_image`
and `@rattle//library/std` with `cc_deps = []` and `proved = False`.
Only the image package can import `math_image_geometry`.

## Contracts

The [checked helpers](src/lib.rt) operate on one integer axis at a time.
`interior` returns the positive size left after two equal margins or
`None` if no pixel fits. `span` accepts a mask only when its entire
half-open interval fits and returns the exact exclusive end. Both
contracts cover inputs near integer limits. Run
`bazelisk test //lib/latex/image/geometry:geometry_test`.

## Caveats / Unsupported

The proofs cover these arithmetic helpers. They make no claim about
floating-point layout, native font libraries, mask construction or
allocation. The parent renderer also enforces its own work limits.
