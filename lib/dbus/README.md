# D-Bus

```rattle
#![dialect(Rust)]
use rattle_dbus::{Message, Result};

fn main() -> Result<()> {
    let signal = Message::signal(
        1, None, "/player", "org.example.Player", "Progress", &("Prelude", 42u32),
    )?;
    let wire = signal.to_wire_bytes()?;
    let received = Message::from_wire(&wire, Vec::new(), false)?;
    let (track, seconds): (String, u32) = received.decode_body()?;
    assert_eq!((track.as_str(), seconds), ("Prelude", 42));
    Ok(())
}
```

Add `//lib/dbus:rattle_dbus` to use the Linux client, object server and
wire codec. The example above runs entirely in memory.

## Connect and serve

`Connection::connect_address(address, timeout)` opens the supplied Unix
address, authenticates with EXTERNAL and performs Hello. `Connection::session`
and `Connection::system` opt into the corresponding environment and standard
socket locations. A cloned connection shares its socket and unique name.

Pass top-level arguments as a tuple. For one argument use `&(value,)` and
for one structure use `&((first, second),)`. `Vec<u8>` encodes as `ay`,
`VarDict` as `a{sv}`, `Value` as `v`. Use `ObjectPath` and `Signature` to
distinguish those wire types from ordinary strings.

Implement `Interface`, register it with `serve_at` and poll `as_fd()`.
Call `pump_incoming()` on readable events. Combine that descriptor with a
`Wakeup` or `wake_channel` to stop an idle service or publish updates.
`call` can dispatch callbacks while waiting for a reply. Keep application
locks outside calls. `close` interrupts pending operations on all clones.

## Caveats / Unsupported

- Linux LP64 Unix sockets only, including abstract addresses. No TCP,
  autolaunch, browser transports or fallback to a password mechanism.
- Synchronous calls use caller-provided deadlines. There is no background
  event loop or automatic bus reconnection.
- Descriptor passing requires successful negotiation. Incoming frames,
  arrays, dispatch depth and signal queues have bounded capacities.
  Clearing a message buffer does not erase copies held by an application.

Adapted from [Rune D-Bus](https://github.com/anomalyco/rune/tree/95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415/crates/rune-dbus)
under the [MIT license](LICENSE). The implementation uses the Rattle
standard library and Linux system C ABI. Run `bazelisk test //lib/dbus:all`.

The test suite starts its own isolated `dbus-daemon` for names, methods,
properties and signal delivery. It uses Unix socket pairs for the remaining
transport tests and never attaches to the desktop bus.
