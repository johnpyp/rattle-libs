# rattle_websocket

This example starts a loopback echo server on an available port. It
checks one text message and the closing handshake in both directions.

```rattle
#![dialect(Rust)]

use rattle_websocket::{Client, Message, Result, Server};
use std::net::TcpListener;
use std::time::Duration;

fn echo(url: &str) -> Result<()> {
    let mut ws = Client::new().connect(url)?;
    ws.send_text("hello")?;
    assert_eq!(ws.read()?, Message::Text("hello".into()));
    ws.close(None)?;
    assert_eq!(ws.read()?, Message::Close(None));
    Ok(())
}

fn main() -> Result<()> {
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let url = format!("ws://{}/echo", listener.local_addr()?);
    let server = std::thread::spawn(move || -> Result<()> {
        let (socket, _) = listener.accept()?;
        let timeout = Some(Duration::from_secs(5));
        socket.set_read_timeout(timeout)?;
        socket.set_write_timeout(timeout)?;
        let mut ws = Server::new().accept(socket)?;
        let message = ws.read()?;
        ws.send(message)?;
        assert_eq!(ws.read()?, Message::Close(None));
        Ok(())
    });
    echo(&url)?;
    server.join().expect("loopback server panicked")
}
```

Add `//lib/websocket:rattle_websocket` and `@rattle//library/std` to a hosted target’s dependencies and set `cc_deps = []`. Run the [standalone example](examples/src/main.rt) from the source checkout.

```sh
bazelisk run //lib/websocket/examples:roundtrip
bazelisk test //lib/websocket/...
```

## Connect

`Client::new()` permits `ws://` on loopback and verifies certificates and hostnames for `wss://`. Configure `.ca_bundle(path)` for private roots or `.plain_http(PlainHttp::Deny)` for TLS only. To use the [HTTP client's](../http/README.md) address restrictions, pass `.transport(rattle_http::Client::public_only())`. Each connection gets a fresh stream and nonce. The client never follows redirects or retries a request.

```rattle
use rattle_websocket::{Client, PlainHttp, Result, Stream, WebSocket};

fn events(url: &str, token: &str, stopping: &dyn Fn() -> bool)
    -> Result<WebSocket<Stream>>
{
    Client::new()
        .plain_http(PlainHttp::Deny)
        .protocol("events.v2")
        .protocol("events.v1")
        .require_protocol(true)
        .header("authorization", &format!("Bearer {token}"))
        .connect_with(url, stopping)
}
```

Use a configured `wss://` endpoint for authenticated connections.
Read `ws.protocol()` to select the wire format before calling
`ws.send_binary(bytes)?`. Both client and server must implement the
selected protocol.

`connect_with` checks cancellation through the opening handshake. Set `.limits(rattle_http::http1::Limits { .. })` to change the default 10-second connection budget, 30-second read timeout and 5-second write timeout. After connecting, configure the socket via `ws.get_ref().tcp()`. Keep TLS sockets nonblocking and read and write through the WebSocket.

`Error::Rejected(reply)` exposes the HTTP status and headers. To inspect an application error body, opt in with `.rejection_body_limit(16384)`. Only a complete body within the limit becomes `Some(bytes)`. The error’s display and debug output omit the response fields and bytes.

## Accept

```rattle
use rattle_http::server::{RequestHead, Response};
use rattle_websocket::{Result, Server, WebSocket};
use std::io::{Read, Write};

fn accept_events<S: Read + Write>(
    stream: S, authorize: impl FnOnce(&RequestHead) -> bool,
) -> Result<Option<WebSocket<S>>> {
    let server = Server::new()
        .allow_origin("https://example.test")
        .protocol("events.v2")
        .require_protocol(true);
    let pending = server.receive(stream)?;
    if pending.request().path() != "/events" {
        pending.reject(Response::new(404))?;
        return Ok(None);
    }
    if !authorize(pending.request()) {
        pending.reject(Response::new(403))?;
        return Ok(None);
    }
    Ok(Some(pending.accept()?))
}
```

Add `//lib/http:rattle_http` for the request and response types. The
authorization callback can check both the intended authority and the
caller's credentials. `Ok(None)` means an HTTP rejection was already sent.
Hand off only an accepted socket to the event producer.

`Server::receive` parses a bounded [HTTP/1.1](../http1/guide.md#upgrade-a-connection) request. Check its route, authority and credentials before accepting. `Server::accept(stream)` combines receipt and acceptance for a dedicated public endpoint. For a shared HTTP port, enable `allow_upgrade()` and call `Server::upgrade(exchange, &head)` from the route handler.

By default, requests without Origin are accepted and browser origins are denied. Add exact origins with `allow_origin`, require the field with `require_origin(true)`, or explicitly accept all with `any_origin()`. Non-browser clients can supply their own Origin. Keep authentication independent of [origin checks](https://www.rfc-editor.org/rfc/rfc6455.html#section-10.1).

On either side, set transport deadlines before passing an existing `Read + Write` stream to `Server::receive` or `Client::handshake(stream, authority, target)`. For a TLS server, first accept with [rattle_tls::ServerConfig](../tls/README.md) offering `http/1.1`. See the [TLS test peer](tests/probe.rt).

## Exchange messages

`read()` returns one complete `Text`, `Binary`, `Ping`, `Pong` or `Close` message. It replies to Ping and Close automatically. `send_text_fragment(part, last)` and `send_binary_fragment(part, last)` let you stream a message and interleave control frames. After initiating close, keep reading until Close or a deadline, then release the transport. A read timeout preserves partial frames. A write failure ends the connection.

`Config` defaults to 1 MiB per data frame, 16 MiB per message, 4,096 data fragments and 32 MiB of pending application output. Large messages fragment automatically. See the [protocol guide](guide.md) for partial I/O, [permessage-deflate](guide.md#compression) and [WebSocket over HTTP/2](http2/README.md).

## Caveats / Unsupported

- The URL client uses HTTP/1.1 and the hosted x86-64 Linux [TLS backend](../tls/README.md). The [HTTP/2 adapter](http2/README.md) runs on a caller-owned HTTP/2 connection. There is no automatic version fallback, proxy negotiation or HTTP/3.
- The blocking adapter uses one stream owner. Applications drive keepalives, cancellation after opening, reconnection and total message deadlines. Incoming data messages are assembled in memory up to the configured limit.
- The HTTP/1.1 codec uses ASCII fields. Only [RFC 6455 version 13](https://www.rfc-editor.org/rfc/rfc6455.html) and optional [permessage-deflate](https://www.rfc-editor.org/rfc/rfc7692.html) are negotiated. Explicit fragment sends stay uncompressed. The message limit applies before and after decompression.
- The [optional Autobahn run](guide.md#repeat-the-interoperability-checks) uses Kosoku, 16 MiB frames, up to 100,000 fragments and forced compression when negotiated. The regular Bazel suite tests the default policy separately. All network checks use loopback. The targets use `proved = False`.
