# Rune accessibility on Linux

Give a screen reader access to one Rune window. Choose a stable application name and create the bridge when the window attaches. This example checks the button headlessly unless you pass `--window`.

```rust
#![dialect(Rust)]

use rattle_rune::{AppSpec, Env, Window, col};
use rattle_rune::kit::{Button, Kit};
use rune_a11y::LinuxBridge;

fn main() -> Result<(), String> {
    let app = AppSpec::new("Inbox", (340.0, 170.0), || false, |read, cx| {
        let kit = Kit::new(cx.dark());
        let action = if *read { "Mark unread" } else { "Mark read" };
        col().w_full().h_full().center().child(
            Button::new(action).key("mark").primary()
                .on_press(|read: &mut bool| *read = !*read).build(&kit)
        )
    }).accessibility(|| LinuxBridge::new("Example").map_err(|e| e.to_string()));

    if std::env::args().nth(1).as_deref() == Some("--window") {
        let mut window = Window::open(app.window.clone())?;
        app.attach(&window)?.run(&mut window)
    } else {
        let mut window = app.test_window(Env::default(), None)?;
        window.tap("mark")?;
        assert!(*window.state());
        Ok(())
    }
}
```

The [Inbox example](examples/inbox.rt) also checks a semantic press and the resulting label. To try it, run `bazelisk test //lib/rune/a11y:inbox_test` or `bazelisk run //lib/rune/a11y:inbox -- --window`. With desktop accessibility enabled, activate **Mark read** and look for **Mark unread** on the same control.

For the imports above, use `//lib/rune:rattle_rune`, `//lib/rune/a11y:rune_a11y` and `@rattle//library/std`. The facade also reexports `rattle_rune::a11y::{LinuxBridge, Status}`. Set `cc_deps = []` on final binaries and tests to carry native link dependencies. The bridge uses Linux [sd-bus](https://www.freedesktop.org/software/systemd/man/latest/sd-bus.html) from `libsystemd.so.0`.

## Choose the local session

`LinuxBridge::new` reads `DBUS_SESSION_BUS_ADDRESS` once. A worker watches `org.a11y.Status.IsEnabled` on that session and obtains the accessibility bus address from `org.a11y.Bus`. It publishes the tree only on that dedicated local bus. Missing or invalid session addresses leave the bridge unavailable. A service disconnect causes a retry. Disabling accessibility drops the tree and pending operations. The headless driver never runs the bridge factory.

For a managed host that provisions its own trusted accessibility bus, `at_address` bypasses the desktop switch. Use an explicit operator setting and leave the bridge off when the setting is absent.

```rust
#![dialect(Rust)]

use rune_a11y::LinuxBridge;
use std::io::{self, ErrorKind};

fn provisioned(address: Option<&str>) -> io::Result<Option<LinuxBridge>> {
    address.map(|bus| LinuxBridge::at_address("Inbox", bus)).transpose()
}

fn main() -> io::Result<()> {
    assert!(provisioned(None)?.is_none());
    let rejected = provisioned(Some("tcp:host=example.invalid"));
    assert!(matches!(rejected, Err(e) if e.kind() == ErrorKind::InvalidInput));
    Ok(())
}
```

Only accept a single local Unix D-Bus address. Clients admitted to that bus can read exposed content and activate controls. Keep credentials out of labels, descriptions and titles. Use password fields for secrets and `aria_hidden(true)` for decorative subtrees. A modal focus trap exposes only its active subtree. Passwords expose no text, selection or editable interface even while visually revealed.

## Integrate a custom host

The [Rune runtime](../runtime/README.md) owns the live controls. A custom surface can use `AppSpec::attach` or drive `AccessibilityBridge` on the UI thread.

1. Check `active()` every draw. On activation or changes, send `window(title, origin, focused)` with the physical screen origin of the client area if known. `status()` reports `Starting`, `Disabled`, `Unavailable` or `Active`. `bus_name()` gives the temporary unique name while active.
2. Drain `poll()` with a per-frame bound. For each `(ticket, request)` call `reply(ticket, runtime.accessibility_request(request))`. Rune rechecks the live target, disabled state and modal scope. The worker holds at most 32 outstanding requests and expires queued work after 1.5 seconds.
3. On activation and after changes, lay out a frame. Pass `runtime.accessibility_layouts(&nodes)` to `text_layouts` immediately before `present(size, scale, nodes)`, where `nodes` comes from `runtime.accessibility_tree()`. The latest pending snapshot wins.

The worker serves [AT-SPI interfaces](https://github.com/GNOME/at-spi2-core/tree/main/xml) for application, accessible objects, cache, actions, components, selection, numeric values, text and editable text. It translates Unicode character offsets to Rune's UTF-16 selections and UTF-8 layout positions. Clients receive tree, state, focus, property and text change signals.

Portals appear once under the physical host. When a different logical owner is exposed in the same frame, `Accessible.GetRelationSet` reports [`NODE_CHILD_OF` and `NODE_PARENT_OF`](https://gnome.pages.gitlab.gnome.org/at-spi2-core/libatspi/enum.RelationType.html) in the respective directions. A missing or hidden owner has no relation. Re-query after the exposed tree changes.

`bazelisk test //lib/rune/a11y:all` includes a [real window test](tests/desktop.py) using Xvfb, a private D-Bus session, the AT-SPI bus launcher and registry, `libatspi.so.0`, `busctl` and `gdbus`. The test edits text containing an emoji, checks both directions of a portal relation and the full text of a shortened label, exercises a modal, disables and restores the bridge, then closes the window through an accessibility action.

## Caveats / Unsupported

- Each attached window registers its own application object. Screen coordinates require a host with a known screen origin, such as Rune's X11 host. Text geometry requires a matching shaped layout.
- Edits accept up to 64 KiB of UTF-8 per request and one selection. Clipboard operations, arbitrary key injection, forced geometry changes and exact point scrolling are unavailable. Selection containers support individual activation and queries, with no generic bulk selection or deselection.
- Role names are English. Only portal ownership relations are published. Rich text attributes, collection searches and specialized table, document, image and hypertext interfaces are absent. The integration test uses the Linux client library and wire protocol. It does not assess how a particular screen reader announces the UI.
