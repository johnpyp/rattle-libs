# Rune Kit

The application owns the state. Here a keyboard action updates the same
state as a click, without opening a window.

```rattle
#![dialect(Rust)]

use rune_kit::{Button, Kit};
use rune_runtime::{Env, KeyEvent, Mods, Runtime};

fn main() {
    let mut ui = Runtime::new(0usize, |count, cx| {
        Button::new(format!("Sent {count}"))
            .key("send")
            .primary()
            .on_press(|n: &mut usize| *n += 1)
            .build(&Kit::new(cx.dark()))
    }, (120.0, 32.0), Env::default());

    ui.frame(0.0);
    assert!(ui.focus("send"));
    ui.key_down(KeyEvent::new("Enter", Mods::NONE));
    assert_eq!(ui.state, 1);
}
```

Add `//lib/rune/kit:rune_kit`, `//lib/rune/runtime:rune_runtime` and
`@rattle//library/std` to a hosted Rattle target. Set `cc_deps = []` on the
binary or test for native text linking. Use `Kit::new(cx.dark())` for the
neutral theme or change its palette, type styles and radii. Each `build`
returns an ordinary `El<S>`.

```sh
bazelisk test //lib/rune/kit:all
bazelisk run //lib/rune/kit:gallery -- /tmp/rune-kit.png dark open
bazelisk run //lib/rune/kit:studio -- /tmp/rune-studio.png dark
bazelisk run //lib/rune/kit:inspect -- /tmp/rune-plate.png dark
```

The [gallery](examples/gallery.rt) writes a PNG without opening a window.
Omit `dark` for a light theme or `open` for the closed picker. The
[image inspector](examples/inspect.rt) uses a custom [theme](THEMES.md),
a dual slider and a live pixel count. Drag a threshold to preview the
retained fraction, then release to recolor the generated image.

- Give interactive controls unique, stable keys. Keep `TextEdit` in application
  state. Pass both the editor and its mutable accessor to `TextField::new`.
  Choose multiline, password or read-only mode on the editor.
- Append overlays to the window root after its usual children. The picker
  keeps focus inside, skips unavailable choices, commits on activation and
  closes on Escape. Add `.filter(&s.query, |s| &mut s.query)` for live search
  or `.trigger(button)` for a command menu. The callback receives the original
  index. Give a different logical target a different key if labels can repeat.
  For editor completions, `PopupList` keeps focus in the field and mounts only
  visible options plus a small buffer. Use `Menubar` for application commands,
  nested menus and keyboard shortcuts. See the [project switcher](examples/menus.rt).
- Pass parsed text to `Markdown::new(&document)` or use `Markdown::stream`
  and a reusable `MarkdownCache` for evolving documents. Add `.at(cx)` and
  `.width(points)` to lay out diagrams and equations. The application decides
  which links to follow, images to supply and task edits to accept. See the
  [streaming example](examples/markdown.rt) and [Markdown guide](MARKDOWN.md).
  Choose [structured notes](NOTES.md) for status rows, comparisons, change
  totals and marked code. `Note::from_markdown(view)` keeps the view’s
  callbacks and caches. A streaming fence switches to a note card when it
  closes.
- `RangeSlider` exposes independent lower and upper controls with a shared
  minimum gap and step. The app receives the changed handle, the new value
  and whether the gesture finished. Arrow keys follow the reading direction.
- Give `Progress` or `ProgressCircle` a fraction in the range 0–1. Add
  `.value_text(...)` for a localized reading. Call `.animate(cx)` after any
  `.fps(...)` or `.essential(...)` options on indeterminate progress,
  spinners, loaders and skeletons. Indicators at the same rate share a timer.
  Reduced motion holds a still pose unless an indicator is marked essential.
- `Field::new().label(...).control(...)` groups an input and its help text.
  `.error(...)` replaces the suffix and appends to the input’s accessible
  description. With `DescriptionList`, pass a `SelectionGroup` to `.selection`
  and enable `.selectable_labels(true)` for tab-separated copying.
- `Accordion` keeps its expanded rows in application state. Up, Down, Home
  and End move focus between enabled headings. Give each row a stable key.
  Put secondary actions in `.trailing(...)` so each can receive focus.
- `RollingText::new(key, &state, label).build(&k, cx)` rolls short numbers
  with one `RollingTextState` per counter. Bidirectional, multiline and large
  labels use native text. Animation is bounded to 1,024 bytes and 256 columns.
- `Effects<S>` is a named set of typed element decorators. Call `.watch(cx)`
  inside each subscribing view. `effects.named(name)` resolves when applied,
  and returns the element unchanged after unregistering the name. Programs
  can deliberately share a registry between windows.

## Review workspace

The [studio](examples/studio.rt) combines an image comparison, a node graph,
a calendar, a color editor and a line chart. It draws both sample images
from local paths and gradients. Omit `dark` for the light palette.

- Keep `NumberFieldState` in your application. Use `.scrub(true)` for a drag
  handle or edit with the arrow keys and Page Up / Down. For exact values,
  initialize using `NumberFieldState::with_codec`, pass the same codec to
  `.codec(...)` and read `committed_text()`. The numeric accessibility
  projection can lose precision. `FixedDecimalCodec` supports up to 18
  decimal places.
- `DatePickerState::with_range_focus` starts a range calendar. Arrow keys
  move by days and weeks, Page Up / Down by months and Shift with Page
  Up / Down by years. `DateField` and `DateTimeField` can add a calendar
  with `build_with_picker`. Alt + Down opens it. The host supplies today,
  locale settings and any unavailable dates. Civil values carry no time zone.
- Edit `ColorInputState` through the hue, saturation, brightness and alpha
  controls, a hex code or RGB channels. Shift with arrows takes larger
  steps. Escape reverses a drag. `.alpha(false)` preserves existing alpha.
- Give `Dock` stable pane IDs. Drag a title to a center to swap panes or
  to an edge to split. Enter maximizes or restores a pane. Control with
  an arrow docks it at an outer edge. Arrow keys adjust a divider. Handle
  `DockEvent::CloseRequested` in the app before removing a pane.
- Connect two ports in `NodeGraph` by dragging or by activating each in
  turn. Brackets cycle nodes. Arrows nudge the selection. Shift-drag selects
  a region. Keyboard and pointer edits share connection limits, cycle
  checks and typed `NodeGraphChange` events. Supply `.viewport([w, h])`
  for culling on large graphs.
- `MediaViewerState::for_image` uses a decoded frame’s aspect ratio. The
  app supplies decoded frames and a shared project aspect for comparison.
  Press 1, 2 or 3 for single, side-by-side or wipe mode. Brackets move the
  wipe. Plus and minus zoom. Zero fits. P, L, A, R, E, X and N select pen,
  line, arrow, rectangle, ellipse, eraser and navigation. Control + Z undoes
  marks. Annotations are stored in normalized coordinates and retain
  alignment through a resize. Playback and file access remain with the host.
- Use `ImagePane::new(key, &state.zoom, |s| &mut s.zoom, image)` with
  `ImageZoom` for a fitted image. Double-click for detail. Control + wheel
  zooms about the pointer and arrow keys pan. `Preview` adds a modal frame
  that restores the view on Escape before dismissing it. `Stage` pairs
  `StageZoom` with a toolbar and switches between fit and natural size on
  a single click. Use `Canvas` to zoom a tree of interactive Rune elements.

## Caveats / Unsupported

- The controls use Rune’s Linux text, input and drawing APIs. Font metrics,
  antialiasing and line breaks can vary across hosts. The app chooses its
  theme, locale, touch target size and text scale. Check the available space in
  fixed-size layouts when enlarging text or controls.
- The host owns file and network access, image decoding, video playback,
  window transfers, system shortcuts and clipboard writes. Overlay widgets
  stay inside their window. The runtime’s accessibility tree exposes
  actions and values for many controls, with limitations listed below.
- Caches belong to specific views or documents. A Markdown cache keeps up
  to eight completed diagrams and up to sixteen equation images totaling
  at most 4 MiB of pixel data. The app controls source retention. There is
  no shared memory-pressure service.
- Rattle builds currently run with proofs disabled. Tests exercise normal
  operation and cancellation. The runtime aborts on panic, so controls
  cannot recover from an application callback that panics.

### Linux coverage

The reference is [Rune Kit Core at 95bb1eb](https://github.com/anomalyco/rune/tree/95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415/crates/rune-kit-core/src).
This matrix tracks usable Rattle components by upstream module. Each row
describes the available surface and any known scope limits. See the
[Rune license](../LICENSE) for the upstream MIT notice.

| Upstream modules | Available in this package | Scope and evidence |
| --- | --- | --- |
| `controls` | Buttons, toggles, checkbox, switch, radio, segmented control, sliders and text input | [Gallery](examples/gallery.rt), [keyboard](src/tests/actions.rt) and [range tests](src/range_slider/tests.rt). A `TextEdit` selects multiline and read-only behavior. |
| `controls/number_field`, `controls/color_picker` | Numeric spinbutton, codecs and HSV/RGB editor | [Number tests](src/tests/number.rt), [color tests](src/tests/color.rt). |
| `controls/date_picker`, `controls/time_field` | Calendar, ranges and segmented date, time and date-time fields | [Calendar](src/tests/calendar.rt) and [field tests](src/tests/segments.rt). Gregorian years 1–9999. |
| `containers`, `feedback` | Cards, description lists, list rows, accordions, rolling labels, badges, callouts, keybinds and activity indicators | [Container tests](src/containers/tests.rt), [progress tests](src/feedback/tests.rt). Lists materialize every option. Use Rune’s `virtual_rows` for long feeds. |
| `containers/table`, `containers/editable_grid` | Virtualized tables, sorting, column sizing and editable grids | [Table guide](TABLE.md). Copy selects whole cells, fitting samples bounded text and clipboard expansion is limited. The runtime omits grid coordinates and active-descendant links. |
| `overlays`, `menu` | Select, combobox, virtual popup list, menu, menu bar, dialog, drawer, sheet, popover, tooltip, hover card and toast stack | [Overlays guide](OVERLAYS.md). In-window popups use the previous frame’s bounds. Comboboxes render every matching row. Toasts share a row height. Menu bars register explicit command bindings. |
| `shell` | Sidebar, docking, tab strips, title bar, toolbar, split panes, responsive master/detail layouts, split views, pages and navigation stacks | [Shell guide](SHELL.md), [Apricot Press](examples/panes.rt), [Fieldbook](examples/shell.rt) and [dock tests](src/tests/dock.rt). Docking keeps one leaf per pane. The host handles window transfers. |
| `chart` | Bar charts in both orientations and multi-series lines | [Chart tests](src/chart/tests.rt). Keyboard navigation, RTL, non-finite gaps and measured axis labels. |
| `node_graph` | Typed ports, shapes, groups, snapping, marquee, camera, custom cards, markers, dashed strokes and multigraph routing | [Graph guide](GRAPH.md), [input tests](src/tests/graph.rt) and [geometry tests](src/node_graph/decoration_tests.rt). Uses typed views and repaints visible controls. No upstream live-shape cache or erased view. |
| `media_viewer` | Synchronized comparison, marks, erasing, undo, hold and adjacent frames | [Frame and geometry tests](src/media_viewer/tests.rt). Accepts decoded pixels. Mouse input uses uniform pressure. No video backend. |
| `image_zoom`, `zoom_pan` | `Canvas`, `ImagePane`, `Preview`, `PreviewFrame` and `Stage` | [Camera](src/zoom_pan/tests.rt) and [image tests](src/image_zoom/interaction.rt) cover transformed hit targets, cursor-relative zoom, cancellation, focus and reduced motion. |
| `markdown`, `math`, `mermaid` | Streaming and windowed Markdown, standalone `Equation` and `Mermaid`, images, links, tasks and tables | [Markdown guide](MARKDOWN.md). Specify pane width. The app supplies validated callbacks. The full source remains in memory during block and row virtualization. |
| `notes` | `Note`, `render_note`, facts, comparisons, steps, change sizes, callouts and annotated code | [Structured notes](NOTES.md) and [field station example](examples/notes.rt). Only bounded, closed top-level fences become cards. Status words are ordinary document text. |
| `diff`, `syntax` | Source highlighting, code blocks and `DiffView` | [Code guide](CODE.md) and [example](examples/code.rt). Synchronous syntax uses bounded lookbehind. Diff cells display up to 4,096 bytes. The host owns file changes. |
| `code_editor` | Code editor, read-only view, line numbers, folds and gutter controls | [Source editor](src/editor/README.md). The host owns editable state. Initial wrapping is synchronous. Accessibility uses an excerpt above 64 KiB. |
| `line_selection`, `search` | Virtual selections, Unicode folding and `FindBar` | [Search guide](SEARCH.md). The app wires selection and virtual rows. Offscreen copy is bounded to 10,000 rows or 4 MiB. The primary clipboard is untouched. |
| `tree`, `sortable` | Virtual tree and file explorer, keyboard and pointer reordering | [Navigation guide](NAVIGATION.md). The app owns committed moves. Reordering is local to a control. Named groups use eager rows. |
| `ansi_log` | Read-only ANSI text, search and selection | [Log guide](src/log/README.md). Control strings never execute. Callers should bound individual line lengths. |
| `timeline` | Frame-based tracks, scrubbing, editing, snapping and trim transactions | [Timeline guide](src/timeline/README.md). Applications own decoding, playback and persistent undo. Clip queries can scan the model. There is no per-clip focus tree. |
| `number_pad`, `wheel_picker`, `swipe_row`, `controls/shortcut_recorder` | Numeric and date pads, wheels, swipe actions, shortcut capture, copy, link and icon buttons | [Helper controls](CONTROLS.md). Shortcuts are local. Clipboard and link requests go to the host. Full swipes can be disabled for actions requiring confirmation. |
| `scroll_bar`, `scroll_overflow` | Single- and dual-axis scroll bars and horizontal paging arrows | [Scroll bars](src/scroll_bar/README.md) and [overflow arrows](src/scroll_overflow.rt) share the viewport’s geometry. Choose one style per viewport and set the reading direction first. |
| `tokens`, `budget` | Seeded palettes, text roles, contrast, scaling, control dimensions, local styles and theme extensions | [Theme guide](THEMES.md), [contrast tests](src/tokens/legible_tests.rt) and [appearance tests](src/tokens/control_tests.rt). Views manage their own cache limits. Themes set shared dimensions. Individual controls can supply colors and styles. |
| `fx` | Composable functions and named decorators | [Registry tests](src/fx.rt). Effects work on typed elements. There is no process-wide shader registry. |
