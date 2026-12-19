# Markdown in Rune

Give the renderer a parsed note and the available width. The result is an
ordinary Rune element, so the surrounding view decides how to scroll it.

```rattle
#![dialect(Rust)]

use rattle_markdown::parse;
use rune_kit::{Kit, Markdown};
use rune_runtime::{Env, Runtime};

fn main() {
    let note = parse("# Field notes\n\n> [!TIP]\n> Listen for **two** minutes.");
    let mut ui = Runtime::new(note, |doc, cx| {
        Markdown::new(doc).at(cx).find("two").build(&Kit::new(cx.dark()))
    }, (320.0, 240.0), Env::default());
    ui.frame(0.0);
    assert!(ui.elements().iter().any(|e| e.role == "note"));
}
```

Use `//lib/rune/kit:rune_kit`, `//lib/rune/runtime:rune_runtime`,
`//lib/markdown:rattle_markdown` and `@rattle//library/std` in your target.
Set `cc_deps = []` on the host binary or test for native text linking.
For a short, one-off label, `Markdown::from_source("**Today**")` parses
directly. `find` highlights exact, non-overlapping prose and table matches.

The [research note](examples/markdown.rt) renders a complete document or a
live preview to a PNG without a display server. Add `geometry` to print the
element tree.

```sh
bazelisk run //lib/rune/kit:markdown_demo -- /tmp/note.png
bazelisk run //lib/rune/kit:markdown_demo -- /tmp/preview.png narrow dark live
bazelisk run //lib/rune/kit:markdown_demo -- /tmp/station.png grouped dark
bazelisk run //lib/rune/kit:markdown_demo -- /tmp/text.png unicode
```

## Show a graph as it arrives

Keep one `Stream` and one `MarkdownCache` per message. The stream owns the
parse and accepts arbitrary byte boundaries, even inside a UTF-8 character.
The cache retains layout and rendering work. Neither owns the callbacks.

````rattle
#![dialect(Rust)]

use rattle_markdown::Stream;
use rune_kit::{Kit, Markdown, MarkdownCache};
use rune_runtime::{Env, Runtime};

fn main() {
    let state = (Stream::default(), MarkdownCache::default());
    let mut ui = Runtime::new(state, |s, cx| {
        Markdown::stream(&s.0).key("note").cache(&s.1)
            .at(cx).width(cx.size.w - 32.0)
            .build(&Kit::new(cx.dark())).pad_x(16.0)
    }, (560.0, 420.0), Env::default());

    ui.update(|s| {
        s.0.push(b"```mermaid\nflowchart LR\nA[Record] --> B[Filter]\nB --> C[Co");
    });
    ui.frame(0.0);
    assert!(ui.elements().iter().any(|e| e.role == "figure"));

    ui.resize(260.0, 540.0, 2.0);
    ui.update(|s| {
        s.0.push(b"unt]\n```\n\n$$r = \\frac{n}{t}$$\n");
        s.0.finish();
    });
    ui.frame(0.0);
    assert!(ui.elements().iter().any(|e| e.role == "img"));
}
````

`at(cx)` supplies the window width and display scale. Override `width` **after**
`at` with the inner width in logical points for a split pane, inset or chat
bubble. A graph can switch from a horizontal to a vertical arrangement.
An unfinished statement leaves the last drawable prefix visible. Closing
the fence or finishing the stream requires a complete parse. The Copy
button returns the source received so far, including any unfinished tail.

[Mermaid](../../mermaid/README.md) uses the same layout as the terminal.
Rune paints supported graph frames, group dividers, labels and connectors
as native paths and text. Other families can use the styled Unicode drawing.
Inline TeX stays in the paragraph. Display math and `latex`, `tex` and `math`
fences can use [transparent equation images](../../latex/image/README.md).
Set `graphics(false)` for Unicode equations and diagrams. Unsupported or
oversized input falls back to text. Use `wrap_code(false)` to scroll long
source lines horizontally. `diff` and `patch` fences use the Kit diff view.

## Put a diagram and equation in a dashboard

Use the two widgets directly when your application owns parsed models.
They borrow the models while building each view. Add the
`//lib/mermaid:rattle_mermaid` and `//lib/latex:rattle_latex` targets.

```rattle
#![dialect(Rust)]

use rune_kit::{Equation, Kit, MarkdownCache, Mermaid};
use rune_runtime::{Env, Runtime, col};

fn main() {
    let graph = rattle_mermaid::parse("graph LR; A[Listen] --> B[Count]").unwrap();
    let rate = rattle_latex::parse(r"r = \frac{n}{t}").unwrap();
    let cache = MarkdownCache::default();
    let mut ui = Runtime::new((), move |_, cx| {
        let k = Kit::new(cx.dark());
        col()
            .child(Mermaid::new(&graph).at(cx).cache(&cache).build(&k))
            .child(Equation::new(&rate).at(cx).cache(&cache).build(&k))
    }, (480.0, 320.0), Env::default());
    ui.frame(0.0);
    assert_eq!(ui.elements().iter().filter(|e| e.role == "img").count(), 2);
}
```

For raw input use `Mermaid::from_source` or `Equation::from_source`.
Use `preview` with the full received prefix while streaming. A shared
`MarkdownCache` reuses the last drawable graph while a label is incomplete.
Add `framed(true)` to the diagram for a title and source copy button.
Both widgets support `graphics(false)`. Use `try_build` for a custom fallback
when the input is invalid or too wide. `build` displays readable source.

## Draw a graph on an existing grid

When a transcript already owns the cell coordinates, reuse its
`rattle_mermaid::Drawing`. Supply the cell size in logical points so the
graph stays aligned as it scrolls or moves between displays. This example
adds `//lib/mermaid:rattle_mermaid` to the dependencies above.

```rattle
#![dialect(Rust)]

use rattle_mermaid::Options;
use rune_kit::{Kit, markdown::DiagramCache};
use rune_runtime::{DisplayList, Point, Size};
use std::sync::Arc;

fn main() {
    let drawing = Arc::new(Options::new().width(70).draw("graph LR; A --> B").unwrap());
    let mut cache = DiagramCache::default();
    let mut list = DisplayList::new();
    let cell = Size::new(8.25, 22.0);
    if let Some(scene) = cache.scene(&Kit::new(true), &drawing, cell) {
        scene.draw(&mut list, Point::new(16.0, 10.0));
        assert_eq!(scene.size().h, 66.0);
    } else {
        println!("{}", drawing.text());
    }
}
```

Keep the cache with the view. Use a clip on the display list for partial
visibility. A non-graph family, unsupported shape or out-of-range cell size
leaves the caller in control of the text fallback.

## Keep navigation and edits in the application

The callbacks receive the current state and a transaction. Here a local
link selects a page, and the application records the requested task change
for the owner of the source to apply.

```rattle
#![dialect(Rust)]

use rune_kit::{Kit, Markdown, MarkdownTask};
use rune_runtime::{Env, Runtime};

#[derive(Default)]
struct Notebook {
    map_open: bool,
    pending: Option<MarkdownTask>,
}

fn main() {
    let mut ui = Runtime::new(Notebook::default(), |_, cx| {
        Markdown::from_source("[Map](#map)\n\n- [ ] Pack recorder")
            .on_link(|s: &mut Notebook, _, link| {
                if link == "#map" { s.map_open = true; }
            })
            .on_task(|s: &mut Notebook, _, task| s.pending = Some(task))
            .build(&Kit::new(cx.dark()))
    }, (320.0, 160.0), Env::default());
    ui.frame(0.0);
    let (x, y) = ui.find("task-0").unwrap();
    ui.pointer_down(x, y);
    ui.pointer_up(x, y);
    assert_eq!(ui.state.pending, Some(MarkdownTask {
        block: 1, marker: 0, checked: true,
    }));
}
```

`block` counts top-level blocks and `marker` counts task markers inside that
block, including nested ones. Both start at zero. Apply edits against the
same document revision. Checkboxes are read-only without `on_task`.
Link callbacks require a text hit. Validate every destination. To display
standalone images, use `images` with a lookup in an application-owned
collection of decoded `Image` values. Missing images retain their alt text.

## Open a long document near the end

Give `windowed` a state accessor and a bounded viewport. It builds the
visible band of top-level blocks and measures their actual heights.

```rattle
#![dialect(Rust)]

use rattle_markdown::parse;
use rune_kit::{Kit, Markdown};
use rune_runtime::{Env, Runtime};

fn main() {
    let log = parse(&"Listen for two minutes.\n\n".repeat(10_000));
    let mut ui = Runtime::new(log, |doc, cx| {
        Markdown::windowed(doc, |s| s).key("log").at(cx)
            .build(&Kit::new(cx.dark())).w_full().h_full()
    }, (480.0, 300.0), Env::default());
    ui.frame(0.0);
    assert!(ui.scroll_to_row("log", 9_900));
    ui.frame(0.0);
    assert!(ui.visible_rows("log").unwrap().contains(&9_900));
}
```

## Caveats / Unsupported

- Raw HTML is inert text. The renderer never fetches URLs, opens files or
  executes code. Whole-fence copy preserves the parser's normalized source,
  including control characters hidden from display.
- Notes use a quote with `[!NOTE]`, `[!TIP]`, `[!IMPORTANT]`, `[!WARNING]` or
  `[!CAUTION]` alone on the first line. Image lookup handles standalone
  images with plain alt text. Inline images stay textual.
- Source parsing allows up to 32 KiB and 512 lines per diagram, with 128
  nodes and 256 edges. Equation source is capped at 16 KiB. Supplied models
  may use the parser libraries' larger budgets. Diagram layout stays within
  32,768 cells. The cache retains eight layouts, one live graph preview,
  four native scenes and up to 16 equation images totaling at most 4 MiB.
- Windowing keeps the parsed document in memory. A large single block still
  needs processing. Tables above 64 body rows render a scrolling band beneath
  a fixed header, with all cells contributing to the column widths.
