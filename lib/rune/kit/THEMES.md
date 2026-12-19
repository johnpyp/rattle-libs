# Themes and appearance

Construct a theme once, keep it with the window and resolve it in each
view. This example asks for a bright focus ring, larger text and touch
targets, even when the window uses the light palette.

```rattle
#![dialect(Rust)]

use rune_kit::{Button, KitEnv, KitTheme};
use rune_runtime::{Color, Env, Runtime};

fn main() {
    let theme = KitTheme::neutral().with_text_scale(1.25).with_touch_controls(true);
    let mut ui = Runtime::new(theme, |theme, cx| {
        let env = KitEnv::of(cx).accent(Color::srgb(0x00698b));
        let mut kit = theme.kit(&env);
        kit.metrics.focus_width = Some(3.0);
        Button::new("Show details").key("details").build(&kit)
    }, (180.0, 44.0), Env::default());

    ui.frame(0.0);
    assert!(ui.focus("details"));
    assert!(ui.rect("details").unwrap().h >= 44.0);
}
```

The [image inspector](examples/inspect.rt) uses a custom palette and an
independent camera for its modal preview. The example writes a PNG with
the built-in software renderer.

```sh
bazelisk run //lib/rune/kit:inspect -- /tmp/spiral.png dark
bazelisk test //lib/rune/kit:inspect_test
```

## Inputs and ownership

- `KitEnv::of(cx)` reads the current light or dark preference. Supply an
  accent, increased contrast, text scale, hour cycle or touch preference
  explicitly if the application has those settings. `cx.themed(&theme)`
  uses this default environment with `KitCx` in scope.
- `KitTheme::new` takes a function of the environment. The function
  chooses the palette and typography and can opt into `increased_contrast`.
  Unless the builder sets them explicitly, the hour cycle and touch mode
  follow the environment. Time fields and wheels prefer a per-control
  hour cycle, then an applicable locale, then the theme.
- The four most recent environments are cached and shared by theme clones.
  Keep the builder deterministic. Replace the theme if an input outside
  the environment changes. `KitTheme::fixed(kit)` ignores the environment.
- Add application tokens with `theme.with_ext(value)`. `theme.ext::<T>(&kit)`
  borrows an override if present or runs `T::derive(&kit)` from `KitExt`.
  Overrides are keyed by type, copied only on change and scoped to a theme.
- For named element decorators, create `Effects<S>` and `install` a function
  that takes and returns `El<S>`. Call `effects.watch(cx)` while building
  the view and `effects.apply("name", element)` to use the current function.
  Removal restores the undecorated element. Share a clone to propagate
  changes across views. The registry never evaluates source strings.

## Text and controls

`Kit::from_palette_focus` takes page, foreground and accent colors plus a
focus-ring policy. Override `kit.roles` for metadata, links, code, additions,
removals and diagnostic text. Unset roles follow the palette. Call
`legible_text()` after edits for contrast correction. For custom surfaces,
pass `legible_text_on(&[page, panel, tint])`. The first color is the
opaque backdrop. Each subsequent translucent color is composited over
that backdrop. `text_short_of_floor_on` reports any remaining shortfalls.
Body text targets 4.5 or 7 with increased contrast. Faint text targets
3 or 4.5 respectively.

`with_text_scale` changes the base point size, line height and tracking.
Values are absolute and clamped to 0.5–3.0. Nonpositive or nonfinite
values select 1.0. Use `kit.text(style)` for a custom style in base points.
The styles in `kit.ty` are already scaled. The display backing scale is
a separate setting.

Use `ButtonMetrics::kit(&kit)` for editable defaults in base points.
Set `kit.metrics.button` to the resulting size table and read the effective
values with `kit.button_metrics(size)`. The touch option raises participating
targets to at least 44 points. Custom canvases, fixed row heights and
container widths stay application choices. Check narrow layouts at the
largest scale you plan to support.

## Customize one control family

Start with the active Kit’s dimensions and change the values you need.
This program sizes all segments in the group but changes the selected
color on just one control. The application still receives the original
option index when a disabled entry is skipped.

```rattle
#![dialect(Rust)]

use rune_kit::{Kit, SegmentedControl, SegmentedLook};
use rune_runtime::{Color, Env, KeyEvent, Mods, Runtime};

fn main() {
    let mut ui = Runtime::new(0usize, |current, cx| {
        let mut k = Kit::new(cx.dark());
        let mut metrics = k.segmented_metrics();
        metrics.height = 36.0;
        k.metrics.segmented = Some(metrics);

        let mut look = SegmentedLook::flat(&k);
        look.indicator_fill = Color::srgb(0x14536b);
        look.active_ink = Color::WHITE;
        SegmentedControl::new("period", &["Day", "Week", "Year"])
            .selected(*current)
            .unavailable([1])
            .look(look)
            .on_select(|s: &mut usize, _, next| *s = next)
            .build(&k)
    }, (320.0, 42.0), Env::default());

    ui.frame(0.0);
    assert!(ui.focus("period:0"));
    ui.key_down(KeyEvent::new("ArrowRight", Mods::NONE));
    assert_eq!(ui.state, 2);
}
```

| Controls | Shared dimensions | Local appearance |
| --- | --- | --- |
| Buttons | `button_metrics(size)` | `ButtonSkin::for_style` and `.skin(...)` |
| Text fields | `field_metrics()`, `text_area_metrics()` | `.large()`, `.font(...)`, `.height(...)` and `.plain(...)` |
| Checkboxes and switches | `checkbox_metrics()`, `switch_metrics()` | `CheckboxColors`, `SwitchLook` and `.description(...)` |
| Radio and segmented choices | `segmented_metrics()` for segments | `RadioLook` and `SegmentedLook` |
| Badges and shortcuts | `badge_metrics()`, `keybind_metrics()` | `BadgeVariant`, `.high_contrast()`, `Keybind::chord` and `KeybindVariant::Ghost` |
| Status and progress | `callout_metrics()`, `progress_metrics()` | `.banner()`, `.role(...)`, `.trailing(...)`, `.on_close(...)`, bar height and colors |
| Containers and images | `accordion_metrics()`, `image_zoom_metrics()` | Accordion item overrides and image backdrop fills |

The getters in this table except `button_metrics(size)` return unscaled
values. Set the matching field on `kit.metrics` to `None` to revert to
the current theme. `Divider::horizontal()` and `Divider::vertical()`
share `kit.metrics.divider_thickness`. Showing a keyboard shortcut
leaves the binding itself to the host.
