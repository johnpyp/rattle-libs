# Rune Kit source editor

Keep one `CodeEditorState` per open document and one stable key per mounted
surface. The application owns the text, undo history, folds and viewport.
The editor never opens the file, saves changes or executes the document.
The same view runs in a Linux window and Rune's headless runtime.

The [rainfall example](../../examples/editor.rt) includes an editable source
buffer, a warning, a fold toggle, a wrap switch and a live cursor readout.
The example executable writes a PNG without opening a window.

```sh
bazelisk run //lib/rune/kit:editor_demo -- /tmp/rainfall.png
bazelisk run //lib/rune/kit:editor_demo -- /tmp/rainfall-dark.png dark 2x
bazelisk test //lib/rune/kit:rune_kit_test //lib/rune/kit:editor_demo_test
```

## Edit a document

Add `//lib/rune/kit:rune_kit`, `//lib/rune/runtime:rune_runtime` and
`@rattle//library/std` to a hosted Rattle target. Use `cc_deps = []` on
the binary or test for native text linking. The editor is available from
`rune_kit` and `rune_kit::editor`.

```rattle
#![dialect(Rust)]

use rune_kit::{CodeEditor, CodeEditorState, Kit};
use rune_runtime::{Env, Event, KeyEvent, Mods, Runtime};

struct Document {
    source: CodeEditorState,
    dirty: bool,
}

fn main() {
    let doc = Document {
        source: CodeEditorState::new("fn main() "),
        dirty: false,
    };
    let mut ui = Runtime::new(doc, |s, cx| {
        CodeEditor::new("main", &s.source, |s: &mut Document| &mut s.source)
            .label("main.rs")
            .language("rust")
            .tab_width(2)
            .auto_close_pairs(true)
            .scroll_bar(true)
            .on_change(|s, _| s.dirty = true)
            .build_with(&Kit::new(cx.dark()), cx)
    }, (480.0, 200.0), Env::default());

    ui.frame(0.0);
    assert!(ui.focus("main"));
    ui.event(Event::Text("{".into()));
    ui.key_down(KeyEvent::new("Enter", Mods::NONE));
    assert_eq!(ui.state.source.edit.text(), "fn main() {\n  \n}");
    assert!(ui.state.dirty);
}
```

`CodeEditor::from_edit(key, &edit, &layout, access)` accepts an existing
`TextEdit` and `CodeLayoutHandle`. Set `.multiline(true)` on the model when
creating it. `build(k)` draws a steady caret. `build_with(k, cx)` also uses
the window clock and reduced-motion preference for caret and scrollbar
animations. In a column, give the parent a width such as `.w_full()`.
`.rows(8)` is the editor default. Use `.height(points)`, `.max_height(points)`,
`.wrap(true)` and `.wrap_anywhere(true)` to fit a smaller viewport.

| Input | Effect |
| --- | --- |
| Tab and Shift+Tab | Move to the next indent stop or shift the selected source lines. `.use_tabs(true)` selects tabs. |
| Enter | Copy leading whitespace and indent a new block. Between paired brackets the two outer lines stay aligned. |
| Ctrl+Enter | Submit through `.on_submit`. `.handle_enter(false)` delegates plain Enter to the model's return-key policy. |
| Ctrl+click or Ctrl+D | Toggle a secondary caret or select the next occurrence. `.multi_caret_click(MultiCaretClick::Alt)` changes the click modifier. |
| Double or triple click | Select a word or a full line. Drag to extend. Escape cancels a captured gesture. |
| Number-lane drag | Select complete lines, including the body of a collapsed fold. Shift extends from the prior anchor. |
| Ctrl+C, X, V, Z or Y | Copy, cut, paste, undo or redo through the host's ordinary Rune events. |

A right click, the Linux Menu key or Shift+F10 invokes `.on_secondary_press`.
The callback receives a source byte, a logical line and a local position for
the host's actions. The editor suppresses repeated menu keys.

A physical key-down carries a command. Printable input arrives once as
`Event::Text`, and a clipboard paste arrives as `Event::Paste`. Composition
uses `Event::Preedit`. While composing, the input method owns Enter and
candidate navigation. A click settles the visible composition before moving
the caret. `.on_key`, `.on_input_press` and `.on_input_paste`
can claim their event by returning `true`. The editor reports text changes
and directed selection changes separately. `.read_only(true)` preserves
selection and copy. `.disabled(true)` prevents interaction.

## Review a folded source

A `CodeView` has no edit lens. Use `CodeView::shared(Arc<str>)` for a large
immutable buffer. Give it a layout handle in application state when you
need its scroll offset, persistent syntax cache, source selections or
overlay geometry. For automatic wrapping without an external handle, use a
stable `.key(...)` with `.build_with(k, cx)` to read the mounted width. Use
`.wrap_width(Some(points))` for exact first-frame wrapping when the text
column width is known.

`.by_line(true)` allows unchanged lines to keep their measured
breakpoints after an edit, including a shift in line number.
A `LineNumberGutter` can stand beside your own content
using the same style, offsets, fold ranges and wrap width.

```rattle
#![dialect(Rust)]

use rune_kit::{
    CodeLayoutHandle, CodeView, FoldRange, GutterMarker, Kit, MarkerTone,
    TextDecoration, toggle_fold,
};
use rune_runtime::{Env, Runtime};

struct Review {
    layout: CodeLayoutHandle,
    folds: Vec<FoldRange>,
    comment: Option<String>,
}

fn main() {
    let state = Review {
        layout: CodeLayoutHandle::new(),
        folds: vec![FoldRange::expanded(0, 2)],
        comment: None,
    };
    let mut ui = Runtime::new(state, |s, cx| {
        let k = Kit::new(cx.dark());
        CodeView::new("fn run() {\n    work();\n}")
            .key("review")
            .layout_handle(&s.layout)
            .language("rust")
            .first_line(41)
            .folds(&s.folds)
            .on_fold_toggle(|s: &mut Review, line, _| {
                toggle_fold(&mut s.folds, line);
            })
            .markers([GutterMarker::new("note", 1, '●')
                .tone(MarkerTone::Info)
                .label("Open review note")])
            .on_marker_press(|s, event, _| s.comment = Some(event.id))
            .text_decoration(TextDecoration::underline(15..19)
                .wavy().color(k.c.warning.fg))
            .build(&k)
    }, (400.0, 150.0), Env::default());
    ui.frame(0.0);
    let snapshot = ui.state.layout.snapshot().unwrap();
    assert_eq!(snapshot.visible_line(1).unwrap().line_number, 42);
    assert_eq!(snapshot.line_col_to_byte(1, 4), 15);
}
```

Fold and marker callbacks address zero-based logical lines even when a
chunk starts at a different printed number. A fold range includes its end
line and keeps its first line visible. Hiding a parent preserves its
children's fold states. A marker wins its line and lane by priority, with
the first declaration winning ties. `GutterEvent::to_line_event` converts
a gutter drag into the shared one-based `LineSelection` protocol. Return
`true` on its down phase to claim the entire gesture.

`.language(...)` uses Kit's incremental syntax session. The lexer advances
through the last visible source line, including any folded context before
it. `.spans(...)` adds spans over syntax colours. `.highlight_spans(f)`
accepts an application highlighter over the displayed source.
`.highlight_key(version)` authorizes reuse across frames when that version,
text, language and theme agree. Change the version when the callback's
other inputs change. Use `.text_highlight(...)` for search hits and
`.line_fill(...)` for line backgrounds. Decorations include solid, double,
dotted, dashed and wavy strokes.

## Restore a source position

Byte offsets and columns are UTF-8 bytes. A `VisualRow` is one wrapped
row. `VisibleLineMetrics` covers all rows of one visible logical line.
A `SourceAnchor` follows its authored line and byte column when wrapping,
font size or folds change. Its pixel offset retains partial rows.

```rattle
#![dialect(Rust)]

use rune_kit::{CodeLayoutOptions, CodeLayoutSnapshot, FoldRange};
use rune_runtime::TextStyle;

fn main() {
    let source = "header\nλ = 3\nend";
    let opts = CodeLayoutOptions::new(TextStyle::new(14.0, 400.0).mono().lh(20.0));
    let open = CodeLayoutSnapshot::build(source, &[], opts);
    let anchor = open.anchor_at_scroll_y(23.0);
    assert_eq!(anchor.line, 1);
    assert_eq!(open.scroll_y_for_anchor(anchor), 23.0);
    let folded = CodeLayoutSnapshot::build(source, &[FoldRange::collapsed(0, 1)], opts);
    assert_eq!(folded.y_for_byte(anchor.byte), 0.0);
    assert_eq!(folded.scroll_y_for_anchor(anchor), 3.0);
    assert_eq!(open.line_col_to_byte(1, 1), "header\n".len());
}
```

Use `handle.read_anchor()` before replacing a layout and
`handle.set_anchor(anchor)` to restore the built-in viewport.
`handle.glide_to_anchor(tx, anchor)` eases the built-in viewport into place
when using `build_with`. Reduced motion jumps immediately. Scrolling or
editing stops the animation.
`handle.scroll_to_anchor(tx, key, anchor)` also forwards the position to an
outer scroller. `snapshot.position_for_byte` gives text-local logical
points. To place a popup, add the origin returned by `handle.text_rect()`
and subtract `handle.scroll_offset()`. `.on_hover_offset` reports a source
byte only over a glyph, and `None` over the gutter or trailing blank space.

## Caveats / Unsupported

- The host owns file access, folding policy, diagnostic updates, persistence,
  clipboard service, context menus and spell checking. Adjust externally
  supplied byte and line ranges when edits move their targets. The sample
  markers illustrate presentation only. The sample folds track their
  declarations by name and open automatically when typing inside a fold.
  Folding only changes presentation. Copying a source selection can include
  hidden text.
- The native editor uses Rune Text's Linux fonts and shaping. Geometry uses
  the base code font. Spans that change font metrics can shift glyphs
  relative to unstyled positions. Unwrapped offscreen rows need no shaping.
  The source and row index remain in memory. Initial wrapped measurement is
  synchronous, and a jump late into a document can require lexing its prefix.
- Clipboard and drop hooks handle plain text. Multiline code commands
  preserve authored CRLF, while ordinary text input follows `TextEdit`'s
  normalization. For transformed fields, layout and decoration ranges index
  the visible text before editor folds. Hover and press callbacks report
  underlying model bytes. The bracket heuristic scans at most 64 KiB in either
  direction. It recognizes common quotes and short character literals
  without parsing a language grammar.
- The accessibility bridge exposes visible code as a read-only text
  projection with selection and named controls. Over 64 KiB it uses the
  viewport excerpt, omitting text if that excerpt alone exceeds the cap.
  Password fields are masked and disabled on this surface. Use a dedicated
  secure entry control for secrets. There is no platform-specific spelling,
  dictionary or rich clipboard integration in this component.
- This port is unproved. Native tests exercise the editing commands,
  runtime event routing, accessibility, folding, resizing and raster output.
  They do not establish pixel identity across font installations.

Adapted from [Rune Kit's source editor](https://github.com/anomalyco/rune/tree/95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415/crates/rune-kit-core/src/code_editor)
by Anomaly. The [Rune MIT notice](../../../LICENSE) applies to this port.
