# rattle_websocket_http2

Open a WebSocket stream between two in-memory HTTP/2 connections. The
example passes request and response bytes directly between peers. It
uses no socket, DNS lookup or TLS connection.

```rattle
#![dialect(Rust)]

use rattle_http2::{Config, Connection, Event, Role};
use rattle_websocket::{Client, Server};
use rattle_websocket_http2::{Error, Result, accept, open};

fn main() -> Result<()> {
    let mut client = Connection::client();
    let settings = Config { enable_connect_protocol: true, ..Config::default() };
    let mut server = Connection::new(Role::Server, settings)?;
    server.receive(&client.take_output())?;
    client.receive(&server.take_output())?;
    server.receive(&client.take_output())?;
    assert!(client.supports_connect_protocol());

    let subscriber = Client::new().protocol("events.v1").require_protocol(true);
    let pending = open(&mut client, &subscriber, "http", "example.test", "/events")?;
    let mut requests = server.receive(&client.take_output())?;
    let Some(Event::Headers { stream_id, headers, end_stream }) = requests.pop() else {
        return Err(Error::InvalidHandshake);
    };
    assert_eq!(headers.get(":path"), Some("/events"));
    let service = Server::new().protocol("events.v1");
    let incoming = accept(&mut server, &service, stream_id, &headers, end_stream)?;

    let mut replies = client.receive(&server.take_output())?;
    let Some(Event::Headers { stream_id, headers, end_stream }) = replies.pop() else {
        return Err(Error::InvalidHandshake);
    };
    let outgoing = pending.finish(stream_id, &headers, end_stream)?;
    assert_eq!(outgoing.stream_id(), incoming.stream_id());
    assert_eq!(outgoing.socket().protocol(), Some("events.v1"));
    Ok(())
}
```

Add `//lib/websocket/http2:rattle_websocket_http2` alongside [rattle_http2](../../http2/README.md) and [rattle_websocket](../README.md). Use `cc_deps = []`. The caller supplies a connected HTTP/2 session, chooses the destination and establishes any TLS. For [RFC 8441](https://www.rfc-editor.org/rfc/rfc8441.html#section-5), use `https` for secure WebSockets and `http` for plaintext.

Keep a `Client::new().protocol("events.v1").require_protocol(true)`
alive until the handshake finishes. Store the pending request by
`pending.stream_id()`. A request made before the peer advertises support
returns `Error::Unsupported`.

## Route the handshake

1. Set `enable_connect_protocol: true` in the server’s HTTP/2 config. Exchange prefaces and settings. The client waits for `http.supports_connect_protocol()` before calling `open`.
2. On the server’s request headers, authenticate and check the authority and path. Call `accept(&mut http, &server, id, &headers, end_stream)`. Success queues a 200 response and returns a `Tunnel`. On rejection, send an appropriate HTTP status and retire the stream.
3. On the client’s final response, call `pending.finish(id, &headers, end_stream)`. A successful CONNECT starts the WebSocket. An HTTP rejection leaves response handling to the caller.
4. Send through `tunnel.socket_mut()`. For each DATA event on this ID, call `tunnel.receive(&mut http, id, &data, end_stream, |socket, message| { /* handle or reply */ Ok(()) })`. This returns HTTP/2 receive credit, including for incomplete WebSocket frames. Retire the tunnel on an error or peer reset.
5. Call `tunnel.flush(&mut http)` after receives and sends, then drain `http.take_output()`. Each flush queues at most one DATA frame for fairness. Retry remaining output after a drain or window update. The close handshake ends the stream. Use `tunnel.cancel(&mut http)` for abrupt termination.

## Handle data without blocking other streams

The following server handler receives one routed DATA event. A complete
binary message gets one reply. The WebSocket engine handles Ping and Close.
The caller still drains the HTTP/2 connection after each turn.

```rattle
use rattle_http2::{Connection, StreamId};
use rattle_websocket::Message;
use rattle_websocket_http2::{Result, Tunnel};

fn echo_turn(
    http: &mut Connection, tunnel: &mut Tunnel, id: StreamId,
    data: &[u8], end_stream: bool,
) -> Result<()> {
    tunnel.receive(http, id, data, end_stream, |socket, message| {
        if let Message::Binary(bytes) = message {
            socket.send_binary(&bytes)?;
        }
        Ok(())
    })?;
    tunnel.flush(http)?;
    Ok(())
}
```

A successful flush can leave output queued. Schedule another turn when
the peer returns credit or the connection's output drains. Route each
incoming event once, including a zero-length DATA carrying END_STREAM.

See the [paired HTTP/2 tests](src/tests.rt) for one-byte receive windows, interleaved Ping, and independent cancellation.

## Caveats / Unsupported

- Both endpoints must support extended CONNECT. There is no automatic HTTP/1.1 fallback. Passing `https` sets the request scheme. The caller must establish [TLS with ALPN `h2`](../../http2/README.md#blocking-io-and-tls) and verify the destination before sending credentials.
- Each tunnel belongs to one stream on the original HTTP/2 connection. The caller routes events, handles resets and drains queued bytes. A blocked write needs another flush after HTTP/2 credit or output space becomes available.
- The Bazel tests use paired in-memory HTTP/2 connections. The [Autobahn checks](../guide.md#repeat-the-interoperability-checks) exercise WebSocket framing over HTTP/1.1 upgrades. They do not cover HTTP/2 negotiation or flow control. The adapter uses `proved = False`.
