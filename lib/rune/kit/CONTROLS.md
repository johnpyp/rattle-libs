# Rune Kit input controls

The [field session planner](examples/controls.rt) uses the same view for a Linux window and a scripted run. In the window, click **Focus keypad**, record a shortcut and press it again to enter a group size. Use the arrow keys on the date and time wheels. Swipe **Field guide** to the right or open its menu to pack it. **Copy plan** sends the current summary to the host.

```sh
bazelisk run //lib/rune/kit:controls_demo
```

To try the same controls without a display, build the example and use Rune's [capture flags](../README.md#try-an-interaction-without-a-display). The scripted host uses an in-memory clipboard.

```sh
bazelisk test //lib/rune/kit:rune_kit_test //lib/rune/kit:controls_demo_test
bazelisk build //lib/rune/kit:controls_demo
bazel-bin/lib/rune/kit/controls_demo --scene swipe --snap tray.png
printf '%s\n' '[{"type":"tap","key":"menu-1"}]' > controls.json
bazel-bin/lib/rune/kit/controls_demo --dark --script controls.json --snap menu.png
```

## Choose a value

This standalone example skips unavailable options and stores the selected value. Use a hosted Rattle target with `cc_deps = []` and dependencies on `//lib/rune/kit:rune_kit`, `//lib/rune/runtime:rune_runtime` and `@rattle//library/std`.

```rattle
#![dialect(Rust)]

use rune_kit::{Kit, WheelOption, WheelPicker, WheelPickerState};
use rune_runtime::{Env, KeyEvent, Mods, Runtime};

#[derive(Default)]
struct Plan {
    wheel: WheelPickerState,
    minutes: u8,
}

fn main() {
    let options = [
        WheelOption::new(15, "15 min"),
        WheelOption::new(30, "30 min").disabled(true),
        WheelOption::new(45, "45 min"),
    ];
    let initial = Plan { minutes: 15, ..Plan::default() };
    let mut ui = Runtime::new(initial, move |s, cx| {
        WheelPicker::new("duration", &s.wheel, &options, |s: &mut Plan| &mut s.wheel)
            .label("Session length")
            .value(s.minutes)
            .visible_count(3)
            .on_change(|s, minutes| s.minutes = minutes)
            .build(&Kit::new(cx.dark()))
    }, (164.0, 132.0), Env::default());
    ui.frame(0.0);
    assert!(ui.focus("duration"));
    ui.key_down(KeyEvent::new("ArrowDown", Mods::NONE));
    assert_eq!(ui.state.minutes, 45);
}
```

The state reference describes this frame. The closure locates the same field when input arrives. `on_live_change` previews enabled rows during a drag. `on_change` commits on release and on discrete selections made by keyboard, scroll, tap or accessibility actions. Escape cancels a drag. With `animate(cx)`, the wheel glides to its target after the change callback. Use `WheelPicker::shared` with an `Rc<[WheelOption<T>]>` for long lists to avoid copying the options on each frame.

The default spin button exposes the active label and an adjustable index. `rune_kit::controls::WheelRole::ListBox` exposes visible options. Up and Down traverse the column. Home, End, Page Up, Page Down and typing a label prefix also select rows. Left and Right move between columns in a composite picker.

`DateWheel` clamps the day when changing months or years, including leap years. The default year range is 1900 through 2100. Set `range` for inclusive bounds. `TimeWheel` stores 24-hour civil values, supports a 12-hour display and can carry minutes into the next hour. A time-only wheel wraps at midnight. The host decides whether to change a separate date, how to interpret local time and which time zone to use.

## Edit a draft

The planner's keypad edits the string shown next to the observer count.

```rattle
let pad = NumberPad::bind(&s.people, |s: &mut App| &mut s.people)
    .key("group")
    .label("Group size")
    .max_len(3)
    .clear_key(true)
    .hold_state(|s| &mut s.hold)
    .backspace_hold(BackspaceHold::Repeat)
    .key_height(48.0)
    .gap(8.0)
    .build(k);
```

Use `decimal(true)`, `locale` or `decimal_separator` for fractional input. `NumberPad::new().on_key(...)` delivers a `PadKey` to the application for a custom destination. A binding always edits the explicit target, even when `keeps_focus(true)` leaves keyboard focus in a sibling editor. `focusable_keys(true)` provides individual button navigation. A held Backspace needs a `NumberPadState` on the host. It can clear once, repeat deletion or behave as a tap.

Bind `DatePadBuffer`, `TimePadBuffer` or `DateTimePadBuffer` directly for fixed-slot entry. The buffer disables digits that cannot lead to a valid value within its bounds. Display `formatted()` while editing and read `value()` for the validated result. An action key allows an explicit submit. Require `Some(value)` before accepting a submission.

## Record a shortcut

`ShortcutRecorder` captures physical keys while focused. Escape cancels, Backspace clears and a modified Escape or Backspace can become the shortcut. Unmodified ordinary keys require `allow_unmodified()`. Use `on_validate` to check a candidate against existing bindings. An error such as `ShortcutRejection::Conflict` leaves the previous binding intact. The planner checks `shortcut.matches_key(event)` in its window. Applications own any system-wide registration and permission requests.

## Reveal row actions

Share one `SwipeState<Id>` per list and use stable row IDs. Reuse a `SwipeActions` declaration for both `SwipeRow` and `swipe_context_menu`. Mount the menu last under the window root so it can escape scroll clipping. Right-click, long press or Shift+F10 opens the menu. The menu can also serve rows without a swipe tray. Arrow keys reveal a tray and focus its first enabled action. Escape closes the tray. Leading and trailing follow the supplied reading direction.

A full swipe invokes the first action on that side only when enabled. For actions that require deliberate confirmation, set `trailing_full_swipe(false)` or `leading_full_swipe(false)` and confirm in the callback. The state machine exposes arm and commit events for host feedback.

## Small actions

`IconButton` takes a visible glyph and an accessible name. `Link` activates an explicit application callback. The application decides which URLs or destinations are allowed. `CopyButton::lazy` resolves text only on activation. Returning `None` skips the request and feedback. Bind a separate `CopyButtonState` to each keyed button for transient confirmation. The checkmark acknowledges a request to the host, whose clipboard policy determines whether it reaches a system clipboard.


## Caveats / Unsupported

- The recorder requires physical key codes for new bindings. It cannot grant system permissions or install global shortcuts. See [Rune input](../runtime/README.md#identity-and-input) and [runtime limits](../runtime/README.md#caveats--unsupported).
- Keypads always have an explicit destination. They do not inject keystrokes into another window or synchronize with an input method.
- Date and time controls operate on local civil values. Applications handle time zones, daylight-saving changes and any date change across midnight.
- Swipe menus are in-window overlays. The host can use arm events for feedback. The library does not drive haptic hardware. See [overlay limits](OVERLAYS.md#caveats--unsupported).

Adapted from Rune’s [Kit](https://github.com/anomalyco/rune/tree/95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415/crates/rune-kit-core/src) and `rune-headless`. See the [MIT notice](../LICENSE).
