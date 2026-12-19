# rattle_mermaid

Render Mermaid as plain text, ANSI or styled terminal rows in native Rattle.

```rattle
#![dialect(Rust)]

use rattle_mermaid::render;

fn main() {
    let source = "flowchart LR; A[Build] --> B[Test] --> C[Deploy]";
    println!("{}", render(source).unwrap());
}
```

```text
┌───────┐     ┌──────┐     ┌────────┐
│ Build │────▸│ Test │────▸│ Deploy │
└───────┘     └──────┘     └────────┘
```

Add `//lib/mermaid:rattle_mermaid` and `@rattle//library/std` to the `deps`
of an unproved Rattle target. The library has no dependency on an application,
terminal framework, browser, JavaScript runtime, or external layout process.

[Browse 40 working examples](examples/src/gallery.md) or try the
[sample command](examples/src/main.rt) from the workspace root.

```sh
bazelisk build //lib/mermaid/examples:mmd
echo 'flowchart LR; Draft --> Review{Ready?}; Review -->|Yes| Publish; Review -->|No| Draft' |
  bazel-bin/lib/mermaid/examples/mmd --width 64 --color
bazel-bin/lib/mermaid/examples/mmd --ascii --width 40 diagram.mmd
```

## Preview a diagram as it arrives

Feed UTF-8 chunks from inside a Mermaid fence. The first two nodes appear
while the third label is still arriving. A resize can reuse the visible
model. Finish with a strict parse before accepting the result.

```rattle
#![dialect(Rust)]
use rattle_mermaid::{Ink, Options, Shape, Stream};

fn main() {
    let mut live = Stream::new(Options::new().width(64).outline(true));
    assert!(live.push("flowchart LR\nA[Capture] --> B[(Sky log)]\n").unwrap());
    assert!(!live.push("B --> C[[Calib").unwrap());
    assert!(live.drawing().unwrap().text().contains("Sky log"));

    assert!(live.push("rate]]\n").unwrap());
    live.reflow(24).unwrap();
    let final_frame = live.finish().unwrap();
    assert!(final_frame.text().contains("Calibrate"));
    let db = final_frame.rows().find(|row| row.text().contains("Sky log")).unwrap();
    assert!(db.spans().any(|span| span.ink == Ink::Node(Shape::Cylinder)));
}
```

A change signal lets a terminal skip repainting while a label is incomplete.
The database outline, divider and connection points carry the same shape.
The host can color them without changing the background beneath the box.
[The running example](examples/src/main.rt) checks this
through the public API.

## Fit a terminal

Set the width in **display columns**. Keep the parsed `Document` across
resizes. Even at seven columns the pipeline keeps each step and its destination.

```rattle
#![dialect(Rust)]
use rattle_mermaid::{Error, Options, parse};

fn main() -> Result<(), Error> {
    let source = "flowchart LR; A[Build] --> B[Test] --> C[Deploy]";
    let doc = parse(source)?;
    let narrow = doc.render(&Options::new().width(7))?;
    let colored = doc.render(&Options::new().width(64).color(true))?;
    assert!(colored.contains("\x1b["));
    println!("{narrow}");
    Ok(())
}
```

```text
[1]
Build
──▸ [2]
[2]
Test
──▸ [3]
[3]
Deploy
```

| Public entry point | Result |
| --- | --- |
| `render(source)` | Plain Unicode at natural width |
| `render_ansi(source)` | ANSI SGR styles, reset at line boundaries |
| `render_with_width(source, Some(n))` | Plain output at most `n` columns wide |
| `render_with_options(source, &options)` or `options.render(source)` | Explicit width, color, ASCII drawing and resource limits |
| `Stream::new(options)` | Append-only preview with retained source, `drawing()`, `reflow(columns)` and strict `finish()` |
| `parse(source)` or `options.parse(source)` | Owned `Document` with source, configuration and typed model |
| `draw(source)`, `options.draw(source)` or `doc.draw(&options)` | Escape-free `Drawing` with styled rows |
| `diagram_type(source)` | Normalized header, such as `flowchart` for `graph` or `xychart` for `xychart-beta` |
| `parse_graph(source)` | Node-link model for diagrams with graph semantics |

Each string renderer returns `Result<String, Error>` without a final newline. Pass one
UTF-8 diagram, optionally inside a `mermaid` Markdown fence. YAML frontmatter,
accessibility declarations, Mermaid comments and common configuration
directives are understood. A title in the diagram takes precedence over a
frontmatter title in grammars with title statements. An empty diagram can
produce a short “no visible items” message.

The default `Options` select Unicode and no color. `width: None` lets each
renderer use its natural layout. A positive width sets an upper bound and
zero returns a layout error. `.ascii(true)` substitutes ASCII lines, arrows
and drawing symbols. International text can still appear in labels. Either
drawing mode works with color, including RGB foregrounds and backgrounds.

Labels wrap at word and grapheme boundaries using [grapheme](../grapheme)
and [width](../width). Terminals may differ on ambiguous-width characters
and new emoji. A standalone combining mark gets a dotted circle so it remains
visible. A cluster wider than the entire terminal becomes a code point
escape in compact graph labels, or `?` where only a single cell is available.

## Paint styled rows

```rattle
#![dialect(Rust)]
use rattle_mermaid::{Error, Ink, Options, parse};

fn main() -> Result<(), Error> {
    let doc = parse("flowchart LR; A[Build] --> B[Test] --> C[Deploy]")?;
    let drawing = doc.draw(&Options::new().width(64))?;
    let arrows: Vec<_> = drawing.rows()
        .flat_map(|row| row.spans())
        .filter(|span| span.ink == Ink::Arrow)
        .map(|span| span.text)
        .collect();
    assert_eq!(arrows, vec!["▸", "▸"]);
    Ok(())
}
```

`drawing.text()`, `row.text()` and `span.text` borrow the same UTF-8 string.
A span carries a foreground `ink` and optional background `fill`. Map roles
such as `Ink::Border` or `Ink::Title` to your palette and use `Ink::Rgb`
directly. Use `.outline(true)` for continuous connections to graph boxes and
`Ink::Node(shape)` on their default strokes. It suppresses backgrounds,
including authored fills. In the ordinary drawing mode explicit fills cover
the whole card and nested cards retain their own fill. Keep the drawing
to repaint a new theme. For a resize, call
`doc.draw` again. Only string renderers emit ANSI when `color` is enabled.

### Draw graph frames on a graphical surface

A card's origin counts display columns and rows from zero. Its extent
includes both border cells. To place the stroke on cell centers, add half a
cell at the origin and subtract one cell from each extent.

```rattle
#![dialect(Rust)]

use rattle_mermaid::{Error, Options, Shape};

fn main() -> Result<(), Error> {
    let page = Options::new().outline(true).width(72)
        .draw("flowchart LR; A[北] --> B[(Archive)]")?;
    let cards = page.cards();
    assert_eq!(cards[0].width, 6); // two columns of text and four of frame
    assert_eq!(cards[1].shape, Shape::Cylinder);
    assert_eq!(cards[1].dividers, vec![1]);
    assert!(cards[0].column + cards[0].width <= cards[1].column);
    Ok(())
}
```

Groups precede their children in paint order. Nested origins already
include their parents' offsets. For a group heading, class compartment or
cylinder rim, add each `dividers` entry to `card.row`.
A card carries its model ID, shape, border
ink and any authored fill, even when `outline(true)` suppressed the terminal
background. Escape IDs when producing markup. An embedded diagram can reuse
its parent's IDs.

## Diagrams

The parser targets the [Mermaid syntax reference](https://mermaid.js.org/intro/syntax-reference.html)
and accepts common `-beta` and `-v2` variants. The links below pair input
with the actual output at 64 columns.

| Gallery | Headers |
| --- | --- |
| [Routes and handoffs](examples/src/gallery.md#routes-and-handoffs) | `flowchart`, `graph`, `flowchart-elk`, `agentflow`, `swimlane`, `sequenceDiagram`, `zenuml`, `eventmodeling` |
| [Systems and models](examples/src/gallery.md#systems-and-models) | `classDiagram`, `stateDiagram-v2`, `erDiagram`, `requirementDiagram`, `usecase`, `architecture`, `block`, `packet`, `c4-beta`, `C4Context`, `C4Container`, `C4Component`, `C4Deployment`, `C4Dynamic` |
| [Charts and maps](examples/src/gallery.md#charts-and-maps) | `pie`, `xychart`, `quadrantChart`, `radar`, `sankey`, `treemap`, `venn`, `cynefin`, `wardley` |
| [Planning and outlines](examples/src/gallery.md#planning-and-outlines) | `gantt`, `journey`, `timeline`, `gitGraph`, `kanban`, `mindmap`, `treeView`, `ishikawa` |
| [Records and grammars](examples/src/gallery.md#records-and-grammars) | `json`, `yaml`, `railroad`, `railroad-ebnf`, `railroad-abnf`, `railroad-peg`, `info` |

Flowcharts and states can contain embedded Mermaid blocks. The graph
renderer builds nested groups from the inside out, routes labeled edges
between layers and takes loops back around the outside. It can rotate a
horizontal graph into a column when space runs out. If cards or labels
overlap, a group endpoint is ambiguous, or a placement check fails, it can
switch to numbered nodes with membership and outgoing relationships.
Parallel links, cycles and self-links keep their individual entries.
Invisible links affect placement and explicit collapsed views hide details.

Other families use layouts suited to their data. Narrow sequence diagrams
can use transcripts, swimlanes can use numbered handoffs, and charts can
switch to tables, outlines, bars or a membership matrix. [Railroad diagrams](examples/src/gallery.md#railroad-constructors)
show alternatives, optional paths and repetitions. JSON and YAML diagrams
use record cards with path-based styling and folding. JSON property order
is preserved, with the last value retained for a duplicate key. YAML
anchors and aliases stay symbolic. Tagged nodes and complex YAML keys are
unsupported.

## Inspect parsed data

```rattle
#![dialect(Rust)]
use rattle_mermaid::{Error, Chart, Model, parse};

fn main() -> Result<(), Error> {
    let doc = parse("pie showData\n\"Pass\": 3\n\"Fail\": 1")?;
    let Model::Chart(Chart::Pie(pie)) = doc.model() else {
        panic!("expected a pie chart")
    };
    assert_eq!(pie.slices[0].name, "Pass");
    assert_eq!(pie.slices[0].weight / pie.total, 0.75);
    Ok(())
}
```

`doc.kind()` returns the normalized header and `doc.source()` retains the
original input. `doc.model()` distinguishes graphs, lanes, sequences,
charts, planning diagrams, architecture, railroad grammars and info.
A sequence stores ordered `steps` whose actor indices address `actors`.
[See examples of each data shape](examples/src/main.rt).

## Inspect a graph

Use `doc.graph()` to borrow a graph or `parse_graph` to read only the
outer graph. `doc.embedded(node_index)` gives the expanded child document.

```rattle
#![dialect(Rust)]
use rattle_mermaid::{Error, parse_graph};

fn main() -> Result<(), Error> {
    let graph = parse_graph("flowchart LR; A[Build] -->|next| B[Test]")?;
    let edge = &graph.edges[0];
    assert_eq!(graph.nodes[edge.from].id, "A");
    assert_eq!(graph.nodes[edge.to].text, "Test");
    assert_eq!(edge.text, "next");
    Ok(())
}
```

`Graph::nodes` contains both groups and individual nodes. `Node::parent`,
`Edge::from` and `Edge::to` are zero-based indices into that vector. Node IDs
and displayed labels are separate. An edge includes the endpoint decorations,
stroke, relative length, label and any explicit ID.

`parse_graph` supports flowcharts, Agentflow, swimlanes, event modeling,
classes, states, entities, requirements, use cases, architecture, blocks,
C4, JSON and YAML. Embedded diagrams appear as nodes in their parent model.
Other families return `ErrorKind::Unsupported` from this inspection API.
`diagram_type` inspects the header without validating the full diagram.

## Budgets and diagnostics

```rattle
#![dialect(Rust)]
use rattle_mermaid::{ErrorKind, Limits, Options};

fn main() {
    let limits = Limits { max_nodes: 1, ..Limits::default() };
    let error = Options::new().limits(limits).render("graph TD; A-->B").unwrap_err();
    let ErrorKind::Limit(hit) = error.kind else {
        panic!("expected a graph size error")
    };
    assert_eq!(hit.resource, "graph nodes");
    assert_eq!((hit.limit, hit.actual), (1, 2));
}
```

`Error` carries a one-based source line, a printable message and a kind.
`Syntax` identifies malformed input, `Unsupported` an unknown header or
unsupported feature, and `Layout` an invalid width or impossible placement.
`Limit` identifies the resource and its first observed excess. For aggregate
checks without a more specific line, the diagnostic points to line one or
the diagram header.

`options.parse` applies the input and model limits. Changing those limits
for a later render rechecks the source. Output limits apply to every layout.
For a `Drawing`, output bytes count its plain text, including line breaks.

`Limits::default()` equals `Limits::HARD`. Callers may lower any field.
`Limits::effective()` clamps larger requests to these ceilings.

| Field | Ceiling | Counted quantity |
| --- | ---: | --- |
| `max_input_bytes` | 262,144 | Original UTF-8 bytes including fences |
| `max_lines` | 8,192 | Physical source lines including comments |
| `max_nodes` | 2,048 | Nodes per graph including groups and implicit nodes |
| `max_edges` | 8,192 | Edges per graph after fan-out expansion |
| `max_group_depth` | 32 | Ancestor groups per node |
| `max_embedded_depth` | 8 | Nested diagrams below the outermost diagram |
| `max_label_bytes` | 1,048,576 | Expanded graph labels and endpoint markers |
| `max_cells` | 1,048,576 | Canvas cells including leading and interior blanks |
| `max_output_bytes` | 16,777,216 | Final UTF-8 bytes including color escapes |

A canvas also has fixed bounds of 8,192 columns and 65,536 rows. Width
requests above that ceiling are clamped. Different models count different
resources, such as messages, samples and chart series. Some parsers impose
additional bounds, including 32 levels of record nesting, 32,768 grammar
tokens and a 2 MiB budget for expanded style references. These are acceptance
limits. Temporary layout work can allocate more than the final canvas.

## Verification

```sh
bazelisk test //lib/mermaid/...
```

This runs the library, checked gallery, inspection program and coverage tests.
The gallery compares all 40 examples line by line at 64 columns and exercises
ASCII drawing at five widths for examples with ASCII input. Run
`bazelisk run //lib/mermaid/examples:reflow` to time one-shot rendering,
retained documents and span traversal on the gallery.

For independent compatibility checks, [the optional comparison script](interop/check.py)
runs the pinned Mermaid 13.0.0 parser against the
[upstream conformance cases](https://github.com/mermaid-js/mermaid/tree/13d747ff239f31baa2236df0cd7bdcd158704d9c/packages/conformance/corpus),
the separate end-to-end gallery and generated graphs. Only this check needs
Node, npm, Python and the upstream fixtures.

```sh
bazelisk build //lib/mermaid/interop:inspect
npm ci --prefix lib/mermaid/interop --ignore-scripts
python3 lib/mermaid/interop/check.py bazel-bin/lib/mermaid/interop/inspect \
  --download --gallery "$HOME/.cache/mermaid/gallery" --graphs 1024 \
  --widths 1 2 3 4 7 8 10 12 16 20 24 32 40 60 80 100 120 160 220
```

The comparison checks successful, nonempty rendering of accepted inputs,
line widths, controls and agreement of plain, styled and ANSI-stripped text. Where
Mermaid exposes a flowchart model, it also compares node IDs, group IDs and
edge endpoints, counting repeated edges. Generated graphs add checks for
label text and its presence in the output.

## Caveats / Unsupported

- The **grammar** targets the [listed diagram families](#diagrams) in Mermaid
  13.0.0. Each call takes one diagram. Custom diagram plugins and arbitrary
  Markdown documents are outside scope. The native parsers can accept
  extensions or reject forms that Mermaid accepts. Use the upstream parser
  when exact source validation matters.
- **Configuration** is family-specific. For example, `sequence.mirrorActors`
  and `pie.showData` affect their respective layouts. Unrecognized options
  and array-valued settings are ignored. The renderer consumes `accTitle`
  and `accDescr` declarations without exposing them as accessibility metadata.
- **Models** describe the data used for layout. For instance, ZenUML and
  sequence diagrams share an ordered sequence model. Use `doc.kind()` to
  distinguish them and `doc.source()` for the exact input. The
  [graph API](#inspect-a-graph) covers only families with graph semantics.
  `parse_graph` leaves embedded bodies opaque. Full parsing checks expanded
  children and skips folded ones.
- **Streaming** uses decoded UTF-8 fragments. The stream retains its input
  and latest model and drawing. It considers newlines, semicolons and shape
  endings as candidate boundaries and coalesces them within a chunk. Each
  candidate can reparse and lay out its prefix. A partial group may be
  visible before its closing `end`. Other unfinished constructs may keep
  the prior frame, and some families need the whole document. A preview
  cannot establish validity. Use `finish()` to reject an invalid suffix.
- **Reuse** is caller-controlled. Calls that take source parse it each time.
  A retained `Document` owns the input and model. Each `doc.draw` or
  `doc.render` computes a fresh layout. Keep a `Drawing` to repaint its spans
  at the same width. The output byte limit excludes span and card metadata and any
  documents or drawings your application retains.
- **Styled spans** group adjacent text with the same ink and fill. They
  carry no source locations, node IDs or link targets. Use the parsed model
  to inspect relationships and the original source for editing. `cards()`
  covers framed graph nodes. Compact text, grids split by hard wrapping,
  and diagrams without graph cards can return an empty slice.
- **Static output** leaves callbacks, links and menus inert. Rendering never
  fetches images, executes scripts or probes the terminal. Label controls
  become printable characters. Only the color adapter emits SGR. Common
  colors, strokes, entities, line breaks and emphasis are supported. Browser
  CSS, animation, full HTML or TeX typesetting and icon registries are
  unsupported. Icon names and math can appear as text.
- **Layout** uses a terminal grid even for `flowchart-elk`. Shapes can share
  a representation and note positions can move. A terminal background
  colors a whole cell even where an outline crosses its center. Prefer
  `.outline(true)` to avoid a halo around an explicitly filled node. Dense diagrams can switch
  to numbered references, transcripts or tables. Display widths depend on
  the terminal's Unicode and font settings.
- **YAML diagrams** accept a single document with untagged scalar keys
  and symbolic aliases. Tagged nodes and complex keys return `Unsupported`.
- **Gantt** uses [`rattle_datetime`](../datetime) for UTC timestamps and
  numeric offsets. Input formats support a subset of Day.js tokens with
  English month names. Named time zones and localized calendars are
  unsupported. Undated and time-only inputs use 1970-01-01 as their anchor.
  Month shifts clamp to the last valid day of the target month. Use `vert`
  for an explicit marker. The live today line is omitted. An unresolved task
  can render with a warning. Check `task.issue.is_none()` before using
  `task.start` and `task.end` as Unix milliseconds.
- **Git graphs** generate deterministic IDs for commits without an explicit ID.
- **Errors** can also occur when valid input exceeds a [budget](#budgets-and-diagnostics).
  Match `Error.kind` to distinguish `Syntax`, `Unsupported`, `Layout` and
  `Limit(Limit { resource, limit, actual })`. Changing effective input or
  model limits reparses the retained source for that call. Changing only
  `max_cells` or `max_output_bytes` reuses the model. Even a compact layout
  can exceed those limits. A failed render publishes no partial diagram.
- **Compatibility checks** cover accepted fixtures. They cannot establish
  complete grammar equivalence, visual fidelity or every label's placement.
  The [terminal proofs](../terminal_text/src/lib.rt) cover scalar replacement
  and column decisions for a supplied glyph width. The [graph proofs](coverage/README.md)
  check that node and edge coverage arrays have the expected lengths and
  every mark is true. They also check the byte arithmetic for advancing
  a live preview. The renderer counts invisible links as handled. Parsing,
  Unicode width measurement, geometry and the decision to set each mark
  remain outside those proofs. The main renderer uses Rattle's unproved
  Rust dialect.
