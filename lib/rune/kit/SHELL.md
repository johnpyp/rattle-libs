# Application shell

[Fieldbook](examples/shell.rt) opens a route beside a field journal. On a
narrow screen the same route appears in a drawer. Render either layout
without a display server, then run the interaction test.

```sh
bazelisk run //lib/rune/kit:shell_demo -- /tmp/fieldbook.png
bazelisk run //lib/rune/kit:shell_demo -- /tmp/waypoint.png compact dark waypoint
bazelisk test //lib/rune/kit:shell_demo_test //lib/rune/kit:rune_kit_test
```

## Keep two panes readable as a window narrows

[Apricot Press](examples/panes.rt) is a small record collection. A wide
window shows the shelf, the selected record and its liner notes. A narrow
window lets you preview the shelf and opens the notes on their own page.

```sh
bazelisk build //lib/rune/kit:panes_demo
app=bazel-bin/lib/rune/kit/panes_demo
"$app" --snap /tmp/records.png
"$app" --size 412x840 --snap /tmp/pocket.png
"$app" --size 412x840 --scene preview --snap /tmp/preview.png
"$app" --dark --scene wild-rice --snap /tmp/night.png
bazelisk test //lib/rune/kit:panes_demo_test
```

To try it interactively on a Linux display, run the binary with no flags.
Choose a record, select a track or save a favourite. Drag either divider,
or focus it with Tab and use the arrow keys. Ctrl+Shift+B and the top
left button share the same action. Choices last until you close the demo.

A `SplitView` owns the layout around a main surface. Its `PaneState` values
belong to your application. A `MasterDetail` inside that main surface
can stack two pieces of content independently of the surrounding shell.
This standalone program depends on `//lib/rune/kit:rune_kit` and
`//lib/rune/runtime:rune_runtime`.

```rattle
#![dialect(Rust)]

use rune_kit::{Kit, MasterDetail, PaneState, SidebarPeek, SplitView};
use rune_runtime::{Env, Runtime, text};

fn main() {
    let mut ui = Runtime::new(PaneState::new(216.), |menu, cx| {
        let k = Kit::new(cx.dark());
        let body = MasterDetail::new(text("Orders"), text("Invoice"))
            .key("orders")
            .master_width(220.)
            .stacked_master_max_height(144.)
            .build(&k);
        SplitView::new(body)
            .span(cx.size.w)
            .sidebar(menu, |state| state, text("Folders"))
            .sidebar_peek(SidebarPeek::new())
            .main_min_width(400.)
            .grip_tab_stop(true)
            .reduced_motion(true)
            .build(&k, cx)
    }, (940., 480.), Env::default());
    ui.frame(0.);
    assert_eq!(ui.rect("orders-master").unwrap().w, 220.);
    ui.resize(420., 640., 1.);
    ui.frame(0.);
    assert_eq!(ui.rect("sidebar-pane").unwrap().w, 0.);
    assert!(ui.state.is_open());
    assert_eq!(ui.rect("orders-master").unwrap().w, 404.);
}
```

* `MasterDetail` compares its own measured border-box width with the
  sum of the master width, gap and minimum detail width. At the default
  596 points the panes still sit side by side. Below it the master sits
  above the detail. Put a long list in a scrollable element and set
  `stacked_master_max_height` to limit its share of the screen. Slot
  keys stay stable so focus, edits and scroll offsets survive resizing.
* `SplitView::main_min_width` suppresses the inspector first and then
  the sidebar. Widening restores panes that the user still wants open.
  A deliberate resize can close the opposite pane. Escape during a
  drag rolls back both changes. Use `inspector_fits(cx)` to decide when
  to open a separate `Page` for details.
* Use `.span(cx.size.w)` for an exact first layout in a full window, or
  pass the known width of a nested shell. If you omit it, the shell
  starts with the window width and updates its decision after measuring
  its own container. Give each shell a distinct `.key(...)`. Customize
  the pane, grip and toggle keys when addressing several shells by name.
* `PaneState::new(248.).range(160., 480.).with_width(288.)` starts with
  a saved width of 288 points. Home, Enter, Space and a double click
  restore 248. End expands to the allowed maximum. Shift uses the
  coarse arrow step. Keyboard resizing requires `.grip_tab_stop(true)`.
  The same width callbacks receive assistive and pointer changes.
* Enable `SidebarPeek` to show a floating sidebar after resting on the
  leading edge or toggle. Escape and window deactivation dismiss it.
  `SidebarToggle::bind(Keybind::new("mod+shift+b"))` registers an
  unclaimed chord and describes it to accessibility clients. Use
  `.shortcut(label)` to describe an application-owned binding instead.
* `Page` shares the main panel, titlebar and toolbar options. An explicit
  `Toolbar::window_drag` setting takes priority over either container.

### Width rules in custom controls

`El::when_narrower_than` gives a pure layout callback the container style
and a slice of direct child styles in declaration order. It includes
absolutely positioned children and excludes portal roots. It runs only
for positive widths strictly below a finite positive threshold. Each
solve starts from the authored styles, resolves outer rules before inner
ones and measures siblings against the same baseline. A rule changing
its own width cannot flip itself back. Each nesting level that changes
geometry adds one layout pass. Static views pay no additional passes.

## Start with a split

The application owns the split ratio. Here it starts at half the width
available after the divider. Right Arrow gives the first pane another
two percent. The same callback handles a pointer drag or an assistive
technology changing the separator value.

```rattle
#![dialect(Rust)]

use rune_kit::{Kit, SplitPane};
use rune_runtime::{Env, KeyEvent, Mods, Runtime, text};

fn main() {
    let mut window = Runtime::new(0.5f32, |ratio, cx| {
        SplitPane::horizontal(*ratio, text("Journal"), text("Route"))
            .key("work")
            .with_cx(cx)
            .min_sizes(320., 240.)
            .tab_stop(true)
            .on_change(|ratio, value| *ratio = value)
            .build(&Kit::new(false))
    }, (900., 600.), Env::default());

    window.frame(0.);
    assert!(window.focus("work-handle"));
    window.key_down(KeyEvent::new("ArrowRight", Mods::NONE));
    assert!((window.state - 0.52).abs() < 0.001);
}
```

Use `.span(points)` for a nested split. `.with_cx(cx)` uses the whole
window's span along the split axis. Hold Shift for the larger step or
use Home and End for the limits. Escape during a drag restores the
starting ratio.

Fieldbook uses `.overlay_below(740.)` and keeps a separate drawer ratio
so changing the drawer leaves the wide layout alone. In overlay mode
the first pane fills the window and the second floats above it.
`.on_overlay_dismiss(...)` catches a backdrop press or Escape. Its
callback hides the drawer by changing the application's state.
`.overlay_scrim(color)` adds a tint. Omit both to keep the exposed part
of the first pane interactive.

## Put documents in the titlebar

`WindowTitlebar::default().tabs(strip)` gives the strip the space between
the leading and trailing controls. Use `.title(...)` or `.center(...)`
to replace it. Use `ChromeInsets` to reserve physical space for window
controls. `Toolbar` supports the same leading, trailing and centered
groups. Give a custom center an accessible `.label(...)` and use
`.window_drag(false)` for an in-page toolbar.

Fieldbook's `titlebar` function uses each document name as a stable tab
ID, even when it shortens the visible label. Keep IDs unique. Supply
`.active(...)`, `.on_select(...)` and `.on_close(...)` to control the
open documents. For reordering, pass one `TabDragState` per strip to
`.drag_state(...)` and commit each `.on_reorder(...)` using
`rune_kit::shell::geometry::apply_tab_reorder`. Place pinned tabs first.
`TabBreak` and `TabGroup` describe partitions and group headers.

* Arrow keys follow the strip orientation and reading direction. Home
  and End select the first and last visible tabs. Alt plus an arrow
  reorders within a partition. Delete or a middle click closes a
  closable tab.
* Use `.with_cx(cx)` for the live scroll offset, hover and dwell timing.
  Pass `.viewport_width(Some(width))` or `.viewport_height(Some(height))`
  for an accurate first layout in a smaller region.
* For large collections, `.lazy_tabs(slots, build)` takes inexpensive
  `TabSlot` descriptions and builds the visible band plus retained items.
  Set the slot width when using variable widths. An unmeasured slot
  defaults to 120 logical points before applying the width bounds.

## Keep a route stack in the application

Fieldbook's `details` function binds `NavigationStackState<Option<usize>>`
to `NavigationStack`. `None` identifies the overview and `Some(i)` a
waypoint. A button calls `NavigationStack::push(&mut s.pages, Some(i), tx)`.
The stack handles the back button, Browser Back, Escape and edge drags.
`.initial_focus("route-back")` selects the back button on entry.
`.focus_return(...)` names the control to restore on a bound back action.

Pass `.with_cx(cx)` and `.bind(...)` to animate and settle transitions
on the window clock. Set `.width(points)` for a stack inside another pane.
Covered pages stay mounted with input and accessibility disabled. Use
`.fit_content()` to measure the active page instead of filling the parent.

## Caveats / Unsupported

* A nested `SplitView` with an unknown initial width can need a second
  frame to update which controls are present. Supply `.span(points)` when
  the first frame needs to match a known container width. `MasterDetail`
  resolves its orientation during the first layout.
* The width rule changes layout geometry only. Keep input and scroll
  policies, reading direction, portal membership and child creation in
  the view. Nested rules can add measurement work on constrained screens.
* Titlebars draw inside the app. Rune's SDL host registers draggable
  regions on supporting Linux backends. Interactive controls and overlays
  cut rectangular holes in those regions. The compositor manages window
  movement and decorations. `SystemMaterial` samples the app's own surface.
* Tab tear-out reports a gesture. The app owns window creation, document
  transfer and destination selection. Mount `build_layered` overlays
  outside the strip's scroll clip. Supply `.screen_origin(...)` only when
  the host has a reliable global origin. The destination can feed local
  points to `set_incoming` and read `incoming_slot` or `incoming_target`.
* An unbound `.on_back(...)` stack reports a completed back gesture on
  release. Interactive page tracking requires a bound stack. The pointer
  edge band is a Rune control, independent of system back gestures.
