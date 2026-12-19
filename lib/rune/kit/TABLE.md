# Tables and inline editing

Give each view a stable key and each row a stable ID. The application
provides a row count and two small callbacks to read IDs and cells.
It can page, sort or replace the underlying records independently of the
widget. The [lake survey](examples/table.rt) renders a 100,000-row table
and a second, editable worksheet with one application-owned undo log.

```rattle
#![dialect(Rust)]

use rune_kit::{Cell, Kit, Table, TableColumn, TableState};
use rune_runtime::{Env, Runtime};

fn main() {
    let mut ui = Runtime::new(
        TableState::new().key("catalog").multi_select(true),
        |s, cx| Table::new(|s: &TableState| s, |s| s, |_| 100_000, |_, i| i.to_string())
            .name("Catalog")
            .column(TableColumn::new("name", "Name").flex(1.0))
            .column(TableColumn::new("size", "Pages").width(90.0))
            .cell(|_, i, col| match col {
                "name" => Cell::text(format!("Notebook {i}")),
                _ => Cell::text("96").mono(),
            })
            .build(s, &Kit::new(cx.dark())),
        (420.0, 240.0),
        Env::default(),
    );
    ui.frame(0.0);
    assert!(ui.focus("catalog"));
}
```

Run `bazelisk test //lib/rune/kit:table_demo_test` or render a PNG without
a display using `bazelisk run //lib/rune/kit:table_demo -- /tmp/survey.png dark edit`.
Omit `dark` for the light theme. Replace `edit` with `invalid` to see a rejected draft.

## Layout and selection

- Give the table a bounded height. The header stays visible as the body
  scrolls. `virtual_rows` only asks for rows in and around the viewport.
  Use `virtual_row_heights` for known point heights or `auto_row_height(true)`
  for wrapped text. Bump `virtual_row_heights_version` when a reorder
  invalidates earlier measurements.
- Use `scroll_wide(true)` for horizontal scrolling with the trackpad
  or Shift+wheel. `virtual_columns(true)` also skips offscreen cell
  renderers. Combine `frozen_columns` and `frozen_trailing_columns` to pin
  columns on either edge. Hidden columns retain widths and order slots.
- `on_sort` receives the column ID and direction. Sort the application rows
  there. `SortDir::apply` reverses an ordering when needed. In `on_reorder`,
  pass the visible positions and the declared columns to `TableState::move_column`.
- Drag a divider to resize its two neighbors. `ColumnResizeMode::Single`
  adjusts only the left column. Double-click to reset, or use
  `fit_on_double_click(true)`. `keyboard_resize(true)` makes dividers
  focusable. Use arrows, Shift for larger steps, Enter to finish and Escape
  to undo the resize. A custom `Cell::el` can specify its own `label` and `fit_width`.
- Arrow keys, Home, End and Page Up/Down navigate. Shift extends a range.
  With multi-selection, Ctrl or the primary shortcut modifier toggles rows
  and Ctrl+A selects all IDs. Double-click or Enter invokes `on_open`.
  For a tree, supply the flattened visible rows, `row_nesting` and `on_toggle`.

## Editable cells

Keep a `GridEditState` per sheet. Pass it through the first two lenses of
`EditableGrid::new`. `cell_text` supplies plain values for editing and copy,
even when `cell` shows a styled value. `GridColumn::editable(false)` protects a
column. Use `editable` for a per-cell policy.

- Click or navigate to a cell. Enter, F2 or a double-click edits the value.
  Typing replaces it. Tab traverses cells, Enter traverses rows, and Shift
  reverses both directions. Escape cancels the draft. Composition stays
  with the text editor.
- `validate` returns an optional diagnostic for the inline draft. Invalid
  drafts block a cell switch or sort. `on_commit_cell` receives changed edits.
  If only `on_commit_batch` is installed, it receives single edits as well.
- Shift+arrows or dragging selects a rectangle. Copy and cut quote tabs,
  quotes and line breaks. A one-cell paste fills a selected range.
  Paste, cut and clear skip read-only cells. `on_commit_batch` receives the
  complete set of changed cells with previous values. Apply application
  validation and undo policy to the batch there. The host delivers paste
  through `Event::Paste`. The widget never reads the system clipboard.

## Caveats / Unsupported

- The host supplies focus, keyboard, clipboard and accessibility delivery.
  Roles, labels, selection, expanded state and validation descriptions are
  exposed. Platform-specific grid coordinates and active-descendant links
  are not represented by this runtime.
- `selectable_cells(true)` copies complete table cells. It does not support
  partial character selection across cells. The app owns its data and
  column definitions. Use unique nonempty IDs and keep an edit's source
  row and column stable until commit or cancellation.
- Double-click fitting samples up to 256 visible rows and 8 KiB of text per
  cell. Before first layout it samples across the data. For compound custom
  elements supply `fit_measure` or `fit_width`. The row height estimate is
  refined when a row mounts.
- Clipboard plans cap rectangles at 1,048,576 cells and copied or replicated text
  at 32 MiB. Selecting all row IDs explicitly visits the full collection.
  Sorting and keyboard navigation use display order. A reordered selection
  may require an ID lookup.

The component contracts follow Rune Kit and Rune Headless under the
[Rune license](../LICENSE).
