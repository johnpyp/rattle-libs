# HTTP/2

```rattle
#![dialect(Rust)]

use rattle_http2::{Connection, Event, Headers, Result};

fn main() -> Result<()> {
    let mut client = Connection::client();
    let mut server = Connection::server();
    let request = Headers::request("GET", "https", "example.org", "/hello");
    let id = client.open(&request, true)?;

    for event in server.receive(&client.take_output())? {
        if let Event::Headers { stream_id, .. } = event {
            server.send_headers(stream_id, &Headers::response(200), false)?;
            assert_eq!(server.send_data(stream_id, b"hello", true)?, 5);
        }
    }
    for event in client.receive(&server.take_output())? {
        if let Event::Data { stream_id, data, .. } = event {
            assert_eq!(stream_id, id);
            assert_eq!(data, b"hello");
            client.release_capacity(id, data.len())?;
        }
    }
    server.receive(&client.take_output())?;
    Ok(())
}
```

Run the [in-memory exchange](examples/src/main.rt) with `bazelisk run //lib/http2/examples:roundtrip`. Add `//lib/http2:rattle_http2` and `@rattle//library/std` to your target. The core implements [HTTP/2](https://www.rfc-editor.org/rfc/rfc9113.html) with [HPACK](../hpack). It owns the protocol state for one ordered duplex byte stream. The caller chooses the transport, authentication policy, deadlines and scheduling.

## Drive a connection

- A new client or server already has a preface queued. Forward `take_output()` immediately and after each turn, including reads that yield no events. Preserve byte order across short writes. On a binary WebSocket bridge, split the output to fit its message limit. Incoming chunks can split or combine frames at any byte.
- Use `while let Some(event) = connection.next_event(&mut input)?` to handle one event at a time. The method consumes bytes from a slice and retains a partial frame. `receive(bytes)` collects all events from a small read.
- Call `open` on the client and `send_headers` on the server. Supply lowercase field names. Use `append_sensitive` to keep additional fields out of HPACK indexing. Authorization and cookie fields receive this treatment automatically.
- `headers.get_all_bytes("set-cookie")` yields each value in wire order, preserving commas and opaque bytes. Use `get_bytes` for the first occurrence. For an optional singleton, `unique_bytes` returns `Error::InvalidHeaders` on any repetition, even identical values.
- `send_data` accepts at most one frame. Retain the suffix, give other streams a turn and retry after output drains or peer credit arrives. A zero result for nonempty input signals backpressure. Passing `true` closes the sending half only when the entire slice fits. Finish with `send_data(id, &[], true)` or `send_trailers`.
- Return consumed payload bytes with `release_capacity`, even inside larger application messages. The connection handles padding and terminal credit. To pause one stream, `release_connection_capacity` keeps other streams moving. A later `release_capacity` counts that credit only once.
- `reset(id, Code::CANCEL)` terminates one stream. `goaway(Code::NO_ERROR)` stops new work while accepted streams finish. `Event::Goaway` exposes the last locally initiated ID the peer might have processed. There is no automatic replay. At EOF, `finish()` reports incomplete frames and exchanges. On a connection error, flush the queued GOAWAY if possible and close the transport.

### Send a body larger than one window

Track one pending slice per live stream. This helper queues at most one
DATA frame and returns whether the entire body, including END_STREAM,
has been accepted into the connection's output queue.

```rattle
use rattle_http2::{Connection, Result, StreamId};

fn send_turn(http: &mut Connection, id: StreamId, rest: &mut &[u8]) -> Result<bool> {
    let accepted = http.send_data(id, rest, true)?;
    *rest = &rest[accepted..];
    Ok(rest.is_empty())
}
```

Start after sending headers with `end_stream = false`. Remove the entry on
`Ok(true)` or a peer reset. On `Ok(false)`, give other streams a turn,
drain output and process peer updates before retrying. A zero-byte write
of a nonempty slice leaves the slice intact. The peer releases capacity
as its application consumes data.

## Settings and extensions

`Connection::new(role, config)` accepts a `Config`. Defaults allow 100 concurrent peer streams, 16 KiB frames, a 4 KiB HPACK table, 64 KiB per decoded header list, 65,535 bytes of stream credit and 1 MiB of connection credit.

`peer_settings()` exposes the latest peer limits. `update_settings` permits one outstanding change, effective on acknowledgement. Use `increase_window(0, amount)` for extra connection credit. `stream_state` distinguishes idle, reserved, open, half-closed and closed streams.

Set `enable_push` on clients to receive same-origin GET or HEAD promises. Servers can `push` when `supports_push()` is true. Reservations have a separate budget of 16 by default. For [extended CONNECT](https://www.rfc-editor.org/rfc/rfc8441.html), set `enable_connect_protocol` on servers and wait for `supports_connect_protocol()` on clients. See the [WebSocket adapter](../websocket/http2).

## Blocking I/O and TLS

`Session::new(connection, transport)` drives a blocking `Read + Write` transport. Use `session.connection` for protocol operations. The driver owns pending bytes, including across timeouts. Call `session.flush()` to send and `session.next_event()` to flush before waiting for input. Set socket timeouts explicitly.

The optional `//lib/http2/tls:rattle_http2_tls` adapter requires ALPN `h2` before HTTP/2 begins. Set `cc_deps = []` on binaries and tests linking it. Pass the intended DNS or IP identity to `connect` independently of the socket address. Configure the trusted CA bundle on the [TLS client](../tls). `accept` uses the server certificate and key. The application controls client authorization. See the [tested endpoints](tls/tests/endpoint.rt).

## Conformance

Run `bazelisk test //lib/http2/... //lib/tls/...` for native tests and loopback TLS. The optional [duplex interop test](interop/check.py) uses Python only as an independent peer.

```sh
bazelisk build //lib/http2/interop:exchange //lib/http2/interop:loopback_server
uv run --isolated --with h2==4.4.1 python lib/http2/interop/check.py bazel-bin/lib/http2/interop/exchange
```

For the [h2spec](https://github.com/summerwind/h2spec) RFC 7540 and HPACK checks, start `bazel-bin/lib/http2/interop/loopback_server` and run `h2spec --strict -p PORT` with the printed loopback port. Stop the server after the run.

## Caveats / Unsupported

- Start cleartext connections with prior knowledge of HTTP/2 or use TLS with ALPN `h2`. There is no HTTP/1.1 Upgrade handshake or automatic fallback.
- The caller schedules streams, sets deadlines and enforces any keepalive policy. The library validates legacy priorities but provides no dependency tree or priority scheduler. `Session` uses blocking I/O. Drive `Connection` directly for an event loop.
- Clients must opt in to server push. Promises are limited to same-origin, bodyless GET and HEAD requests. The application decides whether to accept or cache a push. CONNECT carries bytes after a successful response. The application implements the tunneled protocol.
- Header lookups match lowercase names exactly. `get` returns `None` when the field is absent or its first value is invalid UTF-8. Use `get_bytes` or `get_all_bytes` to distinguish those cases.
- The local HPACK table and decoded field list each have a 1 MiB configuration ceiling. A field block exceeding 256 fragments or `64 KiB + 4 × max_header_list_size` encoded bytes closes the connection. Exceeding only the decoded list budget resets the affected stream.
- A DATA write accepts up to 16 KiB, even if the peer permits larger frames. Payload writes pause when queued output reaches 256 KiB. At 1 MiB, local writes return `OutputFull`. Processing more peer frames with 3 MiB already queued terminates the connection. Drain control replies even when application writes are paused.
- The connection keeps the last 128 stream closures to distinguish late frames from cancellation races. For older closed streams it maintains compression and connection credit, then discards late data.
