# Rune activation

```rattle
#![dialect(Rust)]

use rune_activation::{Application, Binding, Registration, Shortcuts};
use rune_host::Window;

fn open_notes(window: &Window) -> Result<Registration, String> {
    Application::new("dev.example.Notes")
        .files(true)
        .scheme("note")
        .listen(window)
}

fn palette() -> Result<Shortcuts, String> {
    Shortcuts::new([
        Binding::new("palette", "ctrl+alt+k")?.description("Show the note palette"),
    ])
}

fn main() {
    // Validation alone opens no window, bus or keyboard registration.
    let _notes = open_notes;
    let _shortcuts = palette().unwrap();
    assert!(Binding::new("write", "k").is_err());
}
```

Use `//lib/rune/activation:rune_activation` and `//lib/rune/host:rune_host`.
Run the [example](examples/notes.rt) with `bazelisk run //lib/rune/activation:notes`.
Its default entry point only validates the shortcut.

## Handle a desktop launch

Call `open_notes(&window)?` and keep the returned registration in the
application. Check `registration.status()` for `Starting`, `Active`,
`Failed(message)` or `Stopped`. The worker asks for the application ID
on the session bus without replacing a previous owner. Use `listen_at`
with an explicit private bus address when testing.

A launch arrives at the original window as `Event::Activate`. The host
does not focus a window on the app’s behalf. A desktop `Open` call
delivers one `Event::OpenUrl` per allowed link followed by one
`Event::OpenFiles` for local paths in their original order. The app must
decide which data to read and whether to send anything to another machine.
Treat all requests as untrusted.

## Register a global shortcut

After the user enables this command on X11, call `palette()?.x11(&window)?`.
The registration asks for those exact physical chords, including lock
variants. The chosen window receives `Event::Shortcut("palette".into())`
even when a different client has focus. Dropping the registration releases
its grabs. A conflict rolls back the batch.

For the desktop portal, use `palette()?.portal(&window)?` after the same
opt-in. The registration remains `Starting` while the user responds. It
accepts only a complete grant from the portal serving that session and
never falls back to an X11 grab. `cancel()` wakes a pending consent wait.
The portal may assign a different trigger to the same named action.

## Caveats / Unsupported

- Only Linux desktop integration is provided. Normal Rune windows do not
  need this package. Keep each registration for the lifetime of its window.
- The app must own its launch policy and desktop entry. This package does
  not install handlers, forward arguments by socket, execute named actions
  or consume activation tokens. `ActivateAction` requests a plain activation.
- Local file handling and each URL scheme are opt-in. Invalid or
  unsupported URIs reject the whole call. A call accepts up to 64 URIs
  and 256 KiB of URI data. Delivery uses the window’s bounded event inbox.
- The portal requires `org.freedesktop.portal.GlobalShortcuts`. Wayland
  requests have no parent token. Registration is asynchronous. Releasing
  a registration joins the worker and may wait for current bus setup.
  There is no automatic reconnection or session rebinding.
- X11 uses the Linux evdev physical layout on the window’s screen. The
  limit is 64 distinct shortcuts per registration. Modifier-only gestures
  and release callbacks are unsupported.
- Run `bazelisk test //lib/rune/activation:all` for a private Xvfb and
  D-Bus exercise. The portal test uses a simulated consent service.
  It does not interact with a real compositor or system permission UI.
  The Rattle compiler runs this package without proofs.

Adapted from [Rune’s desktop shell](https://github.com/anomalyco/rune/tree/95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415/crates/rune-shell)
under the [MIT license](../LICENSE).
