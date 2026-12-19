# Rune file dialogs

The application starts a request from a local user action. Keep the operation
with the window that owns it. This example uses an injected backend, so it
does not open a window or access a file.

```rattle
#![dialect(Rust)]

use rune_dialog::{
    Cancellation, FileDialogBackend, FileDialogOutcome, FileDialogRequest,
    FileDialogResult,
};
use std::sync::mpsc;
use std::time::Duration;

struct Cancel;

impl FileDialogBackend for Cancel {
    fn choose(self, _: &FileDialogRequest, _: &Cancellation) -> FileDialogResult {
        Ok(FileDialogOutcome::Cancelled)
    }
}

fn main() {
    let (tx, rx) = mpsc::channel();
    let request = FileDialogRequest::open_files().title("Attach files");
    let handle = request.start_with(Cancel, move |r| tx.send(r).unwrap()).unwrap();
    let result = rx.recv_timeout(Duration::from_secs(2)).unwrap();
    assert_eq!(result, Ok(FileDialogOutcome::Cancelled));
    drop(handle);
}
```

Add `//lib/rune/dialog:rune_dialog` and `@rattle//library/std` to a hosted
Rattle binary's dependencies. Set `cc_deps = []` for native linking.
Call `.start(callback)` to use the platform picker. The callback runs on
a worker. Send its value back to the owning UI thread.

Alternatively, `.show()?` returns a future you can await or poll with
`.try_take()` on the UI loop. Both forms support `.cancel()`. Dropping a
pending handle requests cancellation and suppresses undelivered callbacks.

## Linux

The native backend uses `libdbus-1.so.3` and a private session bus connection
for each [FileChooser](https://flatpak.github.io/xdg-desktop-portal/docs/doc-org.freedesktop.portal.FileChooser.html)
request. A pending operation sends [Request.Close](https://flatpak.github.io/xdg-desktop-portal/docs/doc-org.freedesktop.portal.Request.html)
on cancellation. Initial setup runs on the worker. Waiting for user input has
no timeout. Each operation carries its own [parent window](https://flatpak.github.io/xdg-desktop-portal/docs/window-identifiers.html).

If no portal is available on X11, the backend can load
[GTK 3](https://docs.gtk.org/gtk3/class.FileChooserDialog.html) on a dedicated
thread. Denial and cancellation never cause a retry through another picker.
Use `.fallback(Fallback::PortalOnly)` to require the portal. The automatic
policy skips GTK for Wayland sessions, Flatpak and Snap markers, explicit
portal preferences and processes already exposing GTK symbols.

`bazelisk test //lib/rune/dialog:all` exercises a private D-Bus service and
two native file choosers under Xvfb. These tests use the system Python with
D-Bus and GLib bindings, dbus-run-session, Xvfb, Xauth, GTK 3 and XTest.
The tests supply their own display, bus and temporary home directory.

## Caveats / Unsupported

- Native presentation currently targets Linux. Other hosts can implement
  `FileDialogBackend`. Wayland parenting requires a live exported xdg-foreign
  handle. Pass `ParentWindow::Standalone` if none is available. On X11 pass
  the actual X window ID, distinct from the host toolkit's window number.
- The session bus must have a local Unix address. For a sandbox outside the
  detected environments, explicitly choose `Fallback::PortalOnly`. GTK
  fallback shares the process-wide default GLib main context and assumes a
  Rune host that does not already run a separate GTK event loop.
- A picker returns paths only. The caller decides whether to open, upload or
  save anything. Filters guide selection. Validate chosen files independently.
- Native options cover file and folder selection, multiple items, save names,
  initial directories, confirmation labels, extensions and MIME filters.
  Mixed folder/file selection, checkbox results and image-library pickers
  are unsupported.
