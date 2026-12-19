# rattle_http

Use one blocking client for HTTP/1.1 and HTTP/2. It verifies HTTPS,
pools connections by origin and decodes responses as they arrive.
The same package includes an [HTTP/1.1 server](#serve-requests).

```rattle
#![dialect(Rust)]
use std::time::Duration;
use rattle_http::{Client, Request};

fn main() {
    let client = Client::new();
    for url in std::env::args().skip(1) {
        let request = Request::get(&url).timeout(Duration::from_secs(5));
        match client.execute(&request) {
            Ok(reply) => println!("{} ({} bytes)", reply.status, reply.body.len()),
            Err(error) => eprintln!("{error}"),
        }
    }
}
```

Add `//lib/http:rattle_http` and `@rattle//library/std` to a hosted target's dependencies. Set `cc_deps = []` on the binary to link the [TLS backend](../tls/README.md).
Check `reply.is_success()` or `reply.status` even when the exchange succeeds.
The client re-exports [Response and Headers](../http1/README.md#send-requests).
Inspect `body`, `headers` and `trailers` or use `header(name)`, `header_values(name)`,
`media(type)` and `retry_after()`.

Run both sides on loopback with `bazelisk run //lib/http/examples:roundtrip`.
The [example](examples/src/main.rt) sends two POST requests to a temporary server.

## Serve requests

```rattle
#![dialect(Rust)]
use rattle_http::server::{Limits, Response, Result, Server};

fn main() -> Result<()> {
    let server = Server::bind("127.0.0.1:8080", Limits::default())?;
    server.serve(|request| {
        if request.method == "POST" && request.path() == "/echo" {
            Response::new(200).with_body(request.body)
        } else {
            Response::text(404, "Post a message to /echo.")
        }
    })
}
```

A client `Request` borrows a URL, headers and body. A `server::Request` owns
the parsed request target and bytes. Both sides share `Headers` and `Response`.
Use `Limits` for pooled exchanges and `server::Limits` for connection and
message bounds on the server. See the [server guide](../http1/guide.md)
for streaming, backpressure and upgrades.

## Drive a connection

Use `http1::Connection::connect(authority, limits)` for one plaintext TCP
connection or `http1::codec` for buffered I/O on a caller-owned transport.
Use `http2::Connection` to manage frames and stream credit. Decode
[server-sent events](../http1/guide.md#stream-server-sent-events) with
`sse::Decoder` over arbitrary body fragments.

For a smaller dependency graph, select [`//lib/http1:rattle_http1`](../http1/README.md)
or [`//lib/http2:rattle_http2`](../http2/README.md) directly. Both protocol
libraries build independently of TLS, compression and the client pool.

## Reuse connections

```rattle
use std::time::Duration;
use rattle_http::{Client, Limits, PlainHttp, PoolConfig, Request, Response, Result};

fn api() -> Client {
    Client::new()
        .plain_http(PlainHttp::Deny)
        .pool(PoolConfig { max_connections_per_origin: 2, ..PoolConfig::default() })
        .limits(Limits { max_buffered_bytes: 65536, ..Limits::default() })
}

fn submit(client: &Client, url: &str, json: &[u8]) -> Result<Response> {
    let request = Request::post(url)
        .header("Content-Type", "application/json")
        .body(json)
        .connect_timeout(Duration::from_secs(2));
    client.execute(&request)
}
```

Use `header(name, value)` for one field or `headers(&pairs)` to borrow a slice
of `(String, String)` pairs. Both append in call order and borrow the strings.
Mixed and repeated calls share the same size and reserved-field checks.
Duplicate names, including case variants, fail before the client dials.

Clone a configured client to share its pool across threads. HTTP/1.1 borrows
one socket for each exchange. HTTP/2 multiplexes independent streams on a
connection. A caller waiting for pool capacity can time out or cancel.
`Request::execute()` creates a fresh client for a single request.

| `PoolConfig` field | Default | Scope |
| --- | ---: | --- |
| `max_connections` | 64 | All origins, including pending dials |
| `max_connections_per_origin` | 8 | One scheme, host and port |
| `max_http2_streams` | 64 | Each connection, also limited by peer SETTINGS |
| `max_idle` | 16 | Least recently used idle sockets are evicted first |
| `idle_timeout` | 20 s | Checked on pool access |

The first three limits must be positive. A zero idle limit or timeout disables
idle retention. Use `idle_connections()` to count idle sockets and `close_idle()`
to release them. `shutdown()` also cancels pending and active exchanges and
rejects new work across clones. Changing transport settings creates a new pool.

## Choose a protocol and trust policy

| `Client::protocol` | HTTPS via ALPN | Plain HTTP |
| --- | --- | --- |
| `Protocol::Auto` (default) | Offer `h2` and `http/1.1`. Use HTTP/1.1 if the server omits ALPN. | HTTP/1.1 |
| `Protocol::Http1` | Offer only `http/1.1`. Allow omitted ALPN. | HTTP/1.1 |
| `Protocol::Http2` | Require `h2` before sending the request. | HTTP/2 prior knowledge |

HTTPS verifies the certificate and hostname. Use `.ca_bundle(path)` to trust
only a private PEM bundle. Plaintext defaults to `PlainHttp::Loopback`.
Choose `Deny` for HTTPS only or `Allow` for a trusted plaintext service.

`Client::public_only()` rejects a DNS result containing a local, private or
special address, even when plaintext is allowed. `client.origin(url)` and
`client.resolve(base, reference)` validate URLs without resolving hostnames.
Supply credentials per request and compare origins before sharing them.

### Resolve a job status link

An API may return `202 Accepted` with a relative `Location`. Validate the
destination before constructing a follow-up request. This example requires
one nonempty location and the original origin. It performs no I/O and
forwards no headers.

```rattle
use rattle_http::{Client, Error, Response, Result};

fn status_url(client: &Client, submitted_to: &str, reply: &Response)
    -> Result<String>
{
    if reply.status != 202 {
        return Err("expected an accepted job".into());
    }
    let location = reply.headers.unique("location")
        .map_err(|_| Error::from("ambiguous job location"))?
        .filter(|value| !value.is_empty())
        .ok_or_else(|| Error::from("missing job location"))?;
    let next = client.resolve(submitted_to, location)?;
    if client.origin(&next)? != client.origin(submitted_to)? {
        return Err("job location changed origin".into());
    }
    Ok(next)
}
```

Keep the polling deadline separate from each request timeout. Apply the
service's path and credential policy to the resolved URL before sending.

### Open a separate upgrade socket

For an [HTTP/1.1 upgrade](../http1/guide.md#upgrade-a-connection),
`let endpoint = client.endpoint(url)?;` applies this URL policy. Build the
request with `endpoint.authority()` and `endpoint.path()`, then call
`endpoint.connect(timeout, stop)`. This opens an independent socket with
HTTP/1.1 ALPN for HTTPS. [rattle_websocket](../websocket/README.md)
supplies the WebSocket handshake and message protocol.

## Stream both directions

```rattle
use std::io::{Read, Write};
use rattle_http::{Client, Request, Response, Result};

fn transfer(
    client: &Client, url: &str, input: &mut dyn Read,
    output: &mut dyn Write, stop: &dyn Fn() -> bool,
) -> Result<Response> {
    let request = Request::new("PUT", url);
    client.upload_stream(&request, input, None, stop, |head, bytes| {
        if !head.is_success() { return Ok(false) }
        output.write_all(bytes).map_err(|error| error.to_string())?;
        Ok(true)
    })
}
```

`Some(n)` consumes exactly the next n bytes. `None` streams to EOF using
HTTP/1.1 chunks or HTTP/2 DATA frames. Use `upload` to buffer the reply,
`send` for a buffered request and reply, or `read` to stream just the reply.
With `Expect: 100-continue`, an early final response leaves the reader untouched.

The callback gets final headers and an empty slice first. Later chunks can
split a UTF-8 character or an [SSE event](../http1/guide.md#stream-server-sent-events).
The returned response has an empty body and includes trailers after complete
consumption. Returning `Ok(false)` ends the transfer early. Returning `Err(failure)`
passes the same failure to the caller. Either closes HTTP/1.1 or cancels
the affected HTTP/2 stream. Other streams remain usable.

### Finishing an event stream

A terminal SSE event can arrive before the last HTTP chunk or compression
trailer. Returning `Ok(false)` stops immediately and skips any remaining
checks. To verify the full response, keep returning `Ok(true)` and wait for
the read to succeed.

For an open-ended feed, decide how long to wait after a terminal event.
You can stop processing events while continuing to read within the original
deadline and byte budget. Treat a cancelled or incomplete read as unverified,
especially for compressed bodies.

## Decode responses

`Client::new()` defaults to `Decompression::Auto`. It offers `gzip, deflate`
or requests `identity` for a byte range. An explicit `Accept-Encoding` header
always wins. The client decodes supported response codings regardless of who
set the request header. Headers retain the server’s original `Content-Encoding`
and `Content-Length`. The latter measures encoded bytes.

Use `Client::new().decompression(Decompression::Identity)` to request identity
and reject encoded bodies. Choose `Decompression::Raw` to leave negotiation
to the caller and receive the encoded body after HTTP framing.

The [streaming decoder](../compression/README.md#decode-incoming-fragments)
supports gzip (including `x-gzip` and concatenated members) and zlib-wrapped
HTTP `deflate`. It reverses stacked codings and verifies every trailer.
Unsupported codings and encoded partial responses (206) require raw mode.
An unsupported coding fails before the first callback. If HTTP framing
completes but compressed data is incomplete or corrupt, the client returns
`ErrorKind::Invalid`. A failed transfer can leave a decoded prefix in the
sink. Treat that output as provisional until a successful full read.

`max_buffered_bytes` and `max_streamed_bytes` bound bytes delivered to the
application. Set `max_encoded_bytes` to limit the body before decoding
(default unlimited). Stacked encodings default to four layers with a hard
ceiling of eight. Tune `max_decoding_layers` and `max_intermediate_bytes`
(default 64 MiB per intermediate layer) for those responses.

## Set limits

`Limits` defaults to 32 MiB each for requests and buffered replies. Streamed
replies have no default byte cap. Other limits cover URLs (16 KiB), headers
(64 KiB and 100 fields), HTTP/1.1 chunk metadata (16 MiB) and informational
responses (8). HTTP/2 also applies the engine's header list limits.

The default 30-second total timeout includes up to 10 seconds for a new
connection, including TLS and the initial HTTP/2 settings. The stop predicate
interrupts network waits. `Error.kind` distinguishes cancellation, timeout,
interruption, certificate errors and invalid exchanges. `retryable()` identifies
timeouts and interruptions. A peer may have acted already and a reader may
be partially consumed. Check whether replay is safe before retrying.

Run `bazelisk test //lib/http/...` for the loopback and [private TLS tests](tests/https.py).

## Caveats / Unsupported

- The [server](../http1/README.md#caveats--unsupported) accepts plaintext
  HTTP/1.1 on Linux. Client TLS and HTTP/2 settings apply only to outbound calls.
- No automatic retry, protocol downgrade on error, redirects, proxies, HTTP/2
  server push, cross-origin connection coalescing or HTTP/1.1-to-h2c upgrade.
- The pool checks idle sockets on demand. A peer can still close a socket
  between checkout and the first write. A failed exchange may have reached
  the server, even when no response arrived.
- Reuse keeps the original DNS result, TLS verification and negotiated
  protocol. To apply changed trust roots to every request, retire the old
  client and its clones and create a fresh client.
- Use ASCII URLs with a lowercase `http://` or `https://` scheme and no
  embedded credentials or fragments.
- Request headers must have unique names across all `header` and `headers`
  calls, ignoring case. Values accept printable ASCII and tabs. Leading and
  trailing spaces and tabs are stripped. The client reserves `Host`,
  `Content-Length`, `Transfer-Encoding`, `Connection` and `Upgrade`.
- `Expect: 100-continue` requires an upload reader. Before sending a body,
  the client waits for acceptance or a final response until the request deadline.
- Callers drive HTTP/2 I/O. A blocking reader or callback can delay its own
  cancellation and timeout. If all callers on a connection block in
  application code, that connection makes no progress until one returns.
- The client tries up to 16 resolved addresses in order. A cancelled lookup
  may still occupy one of 32 shared background connection slots.
- `Endpoint::connect` always uses the HTTP/1.1 upgrade profile, even on a
  client configured for HTTP/2 requests. The caller owns the socket after
  setup, including deadlines and protocol checks. Initial I/O timeouts are
  50 ms. Configure them through `Socket::tcp()` and use `Socket` for all TLS data.
- [Automatic decoding](#decode-responses) applies to responses only. It rejects
  Brotli, Zstandard, preset dictionaries and raw DEFLATE labeled as HTTP
  `deflate`. Use `Decompression::Raw` to supply a decoder or handle encoded
  byte ranges yourself.
- When forwarding a decoded body, remove `Content-Encoding` and recalculate
  or omit `Content-Length`. HEAD and 304 can carry both fields without
  supplying a body.
- The [TLS backend](../tls/README.md#caveats--unsupported) uses system
  OpenSSL on hosted x86-64 Linux. The targets use `proved = False`.
