# Rune Kit overlays

Try the [Field guide](examples/overlays.rt) in a Linux window with `bazelisk run //lib/rune/kit:overlays`. Search for **Cedar** in the trail picker. Hover over **Trail report**, then follow **View stops** into a drawer. Use **Map options → Units** to try a nested menu. Resize below 640 logical points and choose **Display settings** to use a bottom sheet.

To inspect the same view offscreen, use the compiled example with Rune’s [script and capture flags](../README.md#try-an-interaction-without-a-display).

```sh
bazelisk test //lib/rune/kit:rune_kit_test //lib/rune/kit:overlays_test
bazelisk build //lib/rune/kit:overlays
bazel-bin/lib/rune/kit/overlays --scene stops --settle --snap stops.png
printf '%s\n' '[{"type":"tap","key":"options"},{"type":"tap","key":"units"}]' > units.json
bazel-bin/lib/rune/kit/overlays --dark --script units.json --snap units.png
```

## Let the application own the choice

Add `//lib/rune/kit:rune_kit`, `//lib/rune/runtime:rune_runtime` and `@rattle//library/std` to a binary with `cc_deps = []`. The state reference describes this frame. The closure locates the same state when an event arrives. A control returns its trigger and appends panels to `overlays`. Mount those panels last under a full-window root so scroll containers cannot clip them.

```rattle
#![dialect(Rust)]

use rune_kit::{Combobox, ComboboxOption, ComboboxState, Kit};
use rune_runtime::{Cx, El, Env, Event, KeyEvent, Mods, Runtime, col};

#[derive(Default)]
struct Routes {
    picker: ComboboxState,
    chosen: String,
}

fn view(s: &Routes, cx: &mut Cx<Routes>) -> El<Routes> {
    let k = Kit::new(cx.dark());
    let entries = [
        ComboboxOption::new("ridge", "Juniper Ridge").detail("7.4 km"),
        ComboboxOption::new("lake", "Mirror Lake").detail("4.8 km"),
        ComboboxOption::new("pass", "Windy Pass").disabled(true),
    ];
    let mut overlays = Vec::new();
    let trigger = Combobox::new("trail", &s.picker, |s: &mut Routes| &mut s.picker, &entries)
        .label("Trail")
        .current(&s.chosen)
        .on_choose(|s, _, id| s.chosen = id.to_owned())
        .build(&k, cx, &mut overlays);
    col().w_full().h_full().child(trigger).children(overlays)
}

fn main() {
    let mut ui = Runtime::new(Routes::default(), view, (380.0, 300.0), Env::default());
    ui.frame(0.0);
    assert!(ui.focus("trail"));
    ui.key_down(KeyEvent::new("Enter", Mods::NONE));
    ui.frame(0.0);
    ui.event(Event::Text("lake".to_owned()));
    assert!(ui.state.chosen.is_empty());
    ui.key_down(KeyEvent::new("Enter", Mods::NONE));
    ui.frame(0.0);
    assert_eq!(ui.state.chosen, "lake");
    assert_eq!(ui.focused(), Some("trail"));
}
```

Provide `.current(id)` to render a single selected value. IDs must be unique and stable even when a provider replaces, reorders or translates its results. Search ranks case-insensitive subsequences of labels and details, favoring word starts and consecutive letters. Arrow keys and Page Up/Down move the highlight while typing continues in the search field. IME composition takes priority. Enter commits the enabled row and Escape cancels.

For a tag picker, `.selected(&s.tags)` enables multiple selection. Update the application’s ID list in `on_choose` and remove IDs in `on_remove`. Backspace on an empty query removes the last tag. Left from the closed trigger focuses a chip, Left/Right moves between chips and Delete removes one. `selected_labels` keeps names available when a filter omits selected options.

For remote search, send work from `on_query`, publish results through the window handle, and discard stale responses in the application. `.external_filter(true)` accepts the provider’s order. Use `.loading(true)` to withhold stale rows. For local ranking, `filter_with` takes the options and query and returns indices. Duplicate and out-of-range indices are ignored.

## Commands and previews

- `Menu::new(key, &state, access)` supplies a button or accepts `.trigger(element)`. Give each command a stable `MenuItem::key`. Add `group_label` and `separator` for structure. `checked` and `radio` display application values. `close_on_select(false)` is useful for toggles. A `shortcut` is a hint. Register the actual shortcut on the owning view.
- Open a `submenu` by pointing at it or pressing Right. Up and Down wrap past disabled items, Home and End jump, and a letter cycles through matching labels. Left or Escape returns one level. An outside click closes the whole menu without activating anything underneath.
- For a context menu, store `tx.pointer` from `on_secondary_press`, call `MenuState::open` and use `.at(x, y).build_overlay(k, cx, overlays)`. Use `.boundary("pane")` to constrain a popup to one keyed pane.
- `Tooltip` is a pointer-transparent text hint. `HoverCard` accepts rich children and stays open while the pointer or keyboard focus is inside. The default open and close delays are 280 and 150 milliseconds. `.beside(true)` prefers a side placement. `Popover` is a modal, explicitly opened surface with Escape and outside dismissal.

## Keep the editor in charge of suggestions

Run `bazelisk run //lib/rune/kit:menus` to try the [local project switcher](examples/menus.rt). Press **Ctrl+K**, type **reg**, then press **Enter** to choose Harbor. Use **Alt+G** to open **Go** and **Right** to visit recent projects. The same view runs offscreen with `bazelisk test //lib/rune/kit:menus_test`.

For completion lists, let the editor handle keystrokes. It can update the active index, preview an item or commit its ID. `PopupList` only builds visible rows and a small band on either side. Here a headless window jumps directly to a distant row.

```rattle
#![dialect(Rust)]
use rune_kit::{Kit, PopupItem, PopupList};
use rune_runtime::{Env, Runtime};

fn main() {
    let mut ui = Runtime::new(
        Some(8_400usize),
        |active, _| {
            PopupList::new("branches", "")
                .label("Branches")
                .viewport_key("results")
                .max_height(160.0)
                .active(*active)
                .from_count_keyed(
                    10_000,
                    |i| format!("ref-{i}"),
                    |i| PopupItem::new(format!("ref-{i}"), format!("Branch {i}")),
                )
                .on_active(|active, i| *active = Some(i))
                .build_list(&Kit::new(false))
        },
        (280.0, 180.0),
        Env::default(),
    );
    ui.frame(0.0);
    assert!(ui.visible_rows("results").unwrap().contains(&8_400));
    ui.update(|active| *active = Some(75));
    ui.frame(0.0);
    assert!(ui.find("branches:option:ref-75").is_some());
}
```

- `build_list` embeds the list, header and footer. For a floating list, pass a measured editor key to `PopupList::new` and call `.build(k, cx, overlays)`. Use `.anchor_rect(rect)` for a caret, `.side(PopupSide::Bottom)` to prefer below and `.boundary("pane")` to keep it in one pane. The popup can flip, slide and shrink. Give custom headers and footers explicit heights.
- `.on_choose(|s, id, tx| ...)` receives the item ID. Close the list on commit if desired. `.on_active` fires when a moving pointer enters an enabled row. `.on_hover_change` also clears on leave and unmount. Scrolling under a stationary pointer preserves the preview. The `_tx` forms support `tx.live_only()` for live values.
- Eager `.items(...)` accepts options, section headers and dividers. A `.trailing_action(|s| ...)` mounts a separate control beside the option. Interactive slots are factories because a virtual row can be mounted many times. For lazy rows, supply `.row_is_option(...)` for active-index validation and `.row_is_composite(...)` for action rows. The latter gives the outer row a distinct `:row:` key, preserving `:option:` for the option.
- Declare fixed row sizes with `PopupItem::height`. `.auto_row_height(true)` treats them as minima. For lazy heterogeneous rows, `.virtual_row_heights(...)` can seed offscreen sizes independently of the view factory. This costs a pass over the height hints. Bump `.virtual_row_heights_version(...)` after reordering or changing hints. Selection changes reveal the new row. Use `.reveal_selected(false)` to manage the camera manually.
- With `.on_close(...)`, Escape or an outside press dismisses the popup. `.non_blocking_dismiss(true)` lets that press reach the underlying control. `.on_outside_press(...)` runs before close in this mode. Exempt a toggle button with `.exclude_anchor_press(true)` or another keyed subtree with `.exclude_dismiss_key(...)`. For blocking dismissal, `.modal_wheel_outside(true)` closes and forwards an outside wheel movement.

## Share commands across a menu bar

Keep a `MenubarState` in the application. Construct `Menubar::new("main", &s.menus, |s| &mut s.menus)` and add a `MenubarMenu::new("file", "File").access_key('F')` with ordinary `MenuItem` commands. A stable menu key identifies its active slot, and switching slots clears the previous submenu path. Use `.on_open_change(...)` to react to user changes, such as hiding the completion list.

- `.build(k, cx, overlays)` returns the trigger row. For a clipped title bar, call `build_triggers(k, cx)` on the mutable builder and then `build_overlay(k, cx, overlays)`. Mount the returned overlays after the title bar. `.compact_trigger(element)` uses one anchor and keeps all enabled menus available.
- Press a trigger and slide to another menu. **F10** or a standalone **Alt** tap focuses the first enabled trigger. Press a mnemonic or use **Alt** with the mnemonic directly. **Escape** closes the deepest submenu first and returns keyboard focus on exit. `.focus_return("editor")` chooses an explicit destination. `.reading_direction(Direction::Rtl)` reverses horizontal navigation. Disable keyboard activation with `.alt_activation(false)` when another window control owns these bindings.
- `MenuItem::keybind(Keybind::new("mod+k"))` takes Rune Runtime’s `Keybind`. The bar registers enabled leaf commands in the window's current modal scope. A focused editor can claim the shortcut first. `.keybind_shortcuts(true)` renders the hints as keycaps.
- Outside presses dismiss and consume the press by default. Opt into click-through with `.non_blocking_dismiss(true)`. For blocking menus, `.wheel_dismiss_outside(true)` closes and forwards an outside wheel event.

## Panels and notifications

`Drawer::new(key, &state, access)` and `Sheet::new(key, &state, access)` only append overlays. Keep their builders in the view and call `open` or `close` on their states. A fixed footer stays reachable while the body scrolls. Use `outside_dismiss(false)` to ignore scrim presses. With `dismissible(false)`, supply a deliberate close action inside the panel.

- Drag a drawer’s title toward its edge to dismiss it. `.pointer_edge_drag(true)` reserves a strip along the closed edge for opening. The default width is 300 points capped at 85% of the window.
- Use `SheetState::open_at(SheetDetent::Large)` to start high. Drag or activate the grabber, or press Up and Down to change detents. Use `fractions` to set the two stops and `bottom_inset` to leave room in logical points. Above the breakpoint a sheet becomes a dialog. Choose `SheetPresentation::Popover` with `anchor_key` for a floating panel, or `SheetPresentation::Sheet` to keep both stops on desktop.

```rattle
#![dialect(Rust)]

use rune_kit::{Kit, ToastRegion, ToastStack};
use rune_runtime::{Env, Runtime, col};
use std::time::Duration;

fn main() {
    let mut notes = ToastStack::<String>::new();
    let life = Some(Duration::from_secs(3));
    let id = notes.show("save", "Saving".to_owned(), life, 0.0);
    assert_eq!(notes.show("save", "Saved".to_owned(), life, 0.2), id);
    let mut ui = Runtime::new(
        notes,
        |s, cx| {
            let k = Kit::new(cx.dark());
            let region = ToastRegion::new("alerts", s, |s: &mut ToastStack<String>| s)
                .build(&k, cx);
            col().w_full().h_full().children(region)
        },
        (400.0, 200.0),
        Env::default(),
    );
    ui.frame(0.2);
    assert!(ui.find("alerts").is_some());
    ui.frame(3.1);
    assert!(ui.state.is_empty());
}
```

Use `tx.time` or `cx.time()` for live events and `None` for persistent messages. A repeated key updates the front message and renews its timer. A repeat deeper in the stack moves to the front with a fresh ID. Keep the ID when dismissing from a callback. The region expands over the pointer and pauses expiry during interaction or descendant focus. Hosts can call `set_hidden` on visibility changes. For an Undo action, store an application payload in `ToastStack<T>` and use `ToastRegion::build_with` to render a `Toast` with a button per entry.

## Caveats / Unsupported

- These surfaces live inside one window. The menu does not create a native desktop menu or a separate OS window.
- Anchors use the previous presented frame. Mount a trigger before programmatically opening its popup. Supply a point for a menu opened without a trigger.
- The combobox renders all matching rows. Use `PopupList` for a large or lazy result set and supply keyboard navigation in the application. Toast rows use a common `item_height`. Choose enough space for custom content.
- Menu access keys depend on the host forwarding Alt and F10. Desktop environments may reserve particular shortcuts. Lazy list accessibility exposes the mounted rows. Offscreen options have no accessibility nodes until they are revealed.
- The drawer’s edge opening gesture is opt-in because that pointer strip intercepts controls underneath. Supply `bottom_inset` explicitly when an on-screen keyboard covers the bottom edge.

Adapted from Rune’s [Kit overlays](https://github.com/anomalyco/rune/tree/95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415/crates/rune-kit-core/src/overlays) and `rune-headless`. See the [MIT notice](../LICENSE).
