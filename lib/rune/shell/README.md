# Rune shell

```rattle
#![dialect(Rust)]
use rune_shell::{Tray, TrayError, TrayEvent, TrayIcon, TrayItem, TraySpec};

fn main() -> Result<(), TrayError> {
    let icon = TrayIcon::rgba(16, 16, [51, 112, 196, 255].repeat(16 * 16));
    let spec = TraySpec::new("org.example.Desk", "Desk", icon)
        .tooltip("Ready")
        .menu([TrayItem::action("show", "Show window")]);

    let Some(address) = std::env::args().nth(1) else { return Ok(()) };
    let tray = Tray::new(spec.bus_address(address), |event| {
        if let TrayEvent::Menu(id) = event { println!("Selected {id}"); }
    })?;
    println!("Tray registered as {}. Press Enter to exit.", tray.bus_name());
    std::io::stdin().read_line(&mut String::new())?;
    Ok(())
}
```

Add `//lib/rune/shell:rune_shell` to your Linux application.
Run the [example](examples/desk.rt) with
`bazelisk run //lib/rune/shell:desk -- "$DBUS_SESSION_BUS_ADDRESS"`
from the desktop where you want the icon to appear. The example
stays offline unless you supply a D-Bus address as its first argument.
An application using `Tray::new` without `bus_address` chooses its own
session bus. The service needs no window, display connection or UI loop.

## Lifetime and callbacks

Keep `Tray` alive while the icon should be available. Dropping it closes
its dedicated connection, even during an outstanding registration request.
`tray.handle()` gives another thread a cloneable update handle without
extending the registration. `host_shown()` is initially unknown, then
reports the watcher's panel availability. The worker registers again when
a watcher starts later or is replaced.

Callbacks run on the worker thread. Send UI actions to the application's
event loop. Use `Tray::with_handle(spec, |handle, event| ...)` for a
synchronous `handle.set_menu(...)` on `TrayEvent::MenuOpened`. An
`Activate` event takes the most recent Wayland activation token once.

Use `TrayItem::check` for application-controlled state and `submenu` for
nested actions. Disabled parents suppress every descendant. Keep action
ids unique within a menu. Reordering and renaming actions preserves their
wire ids. A `Shortcut` is a display hint. Register global shortcuts separately.

## Caveats / Unsupported

- Linux StatusNotifierItem and dbusmenu v3 only. No legacy XEmbed, global
  key registration, taskbar theme detection, file drops or icon geometry.
  The panel controls presentation and whether the primary click opens a menu.
- Label underscores are escaped. Submenus past 16 levels are empty.
  PNG images are bounded to 8192 pixels per side. All exported bitmap
  representations together must fit the D-Bus array limit.
- A session bus disconnect ends the service. Recreate the tray on the new
  bus. Keep callbacks short, as a blocked callback delays other requests.

Adapted from [Rune shell](https://github.com/anomalyco/rune/tree/95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415/crates/rune-shell)
under the [MIT license](../LICENSE). Run `bazelisk test //lib/rune/shell:all`.
Live tests use a private, non-activating D-Bus daemon.
