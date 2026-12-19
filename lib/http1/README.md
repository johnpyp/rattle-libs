# rattle_http1

An HTTP/1.1 server, single TCP connection and message codec for Rattle.
For HTTPS, HTTP/2, cancellation and connection pooling, use
[rattle_http](../http/README.md). It exposes the same types under
`rattle_http::http1`. Use this smaller package on its own when you do not
need to link TLS, compression or HTTP/2.

## Start a server

Add `"//lib/http1:rattle_http1"` and `"@rattle//library/std"` to your target's `deps`.

```rattle
#![dialect(Rust)]
use rattle_http1::{Limits, Response, Result, Server};

fn main() -> Result<()> {
    let address = std::env::args().nth(1).unwrap_or_else(|| "127.0.0.1:8080".into());
    let server = Server::bind(&address, Limits::default())?;
    server.serve(|request| {
        if request.path() == "/echo" && request.method == "POST" {
            Response::new(200).with_body(request.body)
        } else {
            Response::text(404, "Use POST /echo.")
        }
    })
}
```

The server and client default to loopback on port 8080. To choose
a different port, pass the same `127.0.0.1:PORT` argument to both programs.

`path()` returns the raw path. `query()` returns the text after the first `?`,
including repeated parameters. Both preserve percent escapes.

One reactor handles socket readiness. By default, four workers handle requests
and two poll response sources. Idle keep-alive sockets and waiting event streams
occupy no worker.

Use `serve_dispatch` for [admission before uploads](guide.md#inspect-before-accepting-a-body),
[server-sent events](guide.md#stream-server-sent-events) or
[WebSocket upgrades](guide.md#upgrade-a-connection). The request read deadline
includes time spent waiting for admission. Idle keep-alive sockets close quietly
on timeout.

`serve_until(stopping, handle)` adds a shutdown predicate. On shutdown the
server stops accepting connections, closes idle sockets and gives active
responses up to `write_timeout` to drain.

## Send requests

```rattle
#![dialect(Rust)]
use rattle_http1::{Connection, Limits, Request, Result};

fn main() -> Result<()> {
    let address = std::env::args().nth(1).unwrap_or_else(|| "127.0.0.1:8080".into());
    let mut client = Connection::connect(&address, Limits::default())?;
    let request = Request::new("POST", "/echo")
        .with_header("Content-Type", "text/plain")
        .with_body(b"hello".to_vec());
    let reply = client.request(request)?;
    assert_eq!(reply.status, 200);
    assert_eq!(reply.body.as_slice(), b"hello");
    Ok(())
}
```

`Connection::connect` takes an authority such as `localhost:8080` or `[::1]:8080`.
It defaults to port 80 and supplies the Host field. Use
`client.get("/path?query")` for a GET. Targets retain their original percent escapes.

The TCP client holds one connection and sends one request at a time.
`client.reusable()` reports whether framing permits another request. The peer
can still close an idle socket. The client never retries an operation automatically.

The TCP and [URL clients](../http/README.md) share `Response`. Check
`reply.is_success()` or `reply.status`. Use `reply.media("text/plain")` to
compare the media type while ignoring parameters. `reply.header(name)` returns
the first occurrence. Iterate repeated fields with `reply.header_values("set-cookie")`
or reject duplicates with `reply.headers.unique(name)?`.

To avoid buffering a response, use `client.request_into(request, &mut sink)`
with any `std::io::Write`. It returns a response with headers, trailers and an
empty body. A failing transfer can leave a prefix in the sink. Publish the
sink's contents only after success.

`reply.retry_after()` returns `None` for missing, repeated or unparseable fields.
HTTP dates use the local clock and past dates give zero. A numeric delay can
reach `u64::MAX` seconds. Check the delay against your deadline before retrying.

## Refresh a cached representation

Use [`If-None-Match`](https://www.rfc-editor.org/rfc/rfc9110.html#section-13.1.2)
with the stored ETag for this resource. This example distinguishes a 304
from fresh JSON and preserves other replies for the caller.
A repeated `ETag` fails the singleton check. Keep the previous representation
until the new body has also passed application validation.

```rattle
use rattle_http1::{Connection, Request, Response, Result};

enum Catalog {
    Unchanged,
    Fresh { bytes: Vec<u8>, etag: Option<String> },
    Unexpected(Response),
}

fn refresh(client: &mut Connection, etag: &str) -> Result<Catalog> {
    let request = Request::new("GET", "/catalog")
        .with_header("If-None-Match", etag);
    let reply = client.request(request)?;
    match reply.status {
        304 => Ok(Catalog::Unchanged),
        200 if reply.media("application/json") => {
            let etag = reply.headers.unique("etag")?.map(str::to_owned);
            Ok(Catalog::Fresh { bytes: reply.body, etag })
        }
        _ => Ok(Catalog::Unexpected(reply)),
    }
}
```

## Run the examples

The [chunked upload](examples/src/main.rt) and [event stream](examples/events.rt)
each start a loopback server, run a client and stop the server.

```sh
bazel run //lib/http1/examples:roundtrip
bazel run //lib/http1/examples:events
bazel test //lib/http1/...
```

For [incremental builds](../../tools/dev/README.md), run `bazel run //lib/http1/examples:dev`.
Each save updates `.local/roundtrip`. See the [streaming guide](guide.md) for
uploads, [response readers and writers](guide.md#stream-a-download), the codec
and [framing limits](guide.md#framing-and-limits).

## Caveats / Unsupported

- The [reactor](src/server/ready.rt) targets x86-64 Linux and uses `epoll` and
  `eventfd`. The server speaks plaintext HTTP/1.1. It has no TLS termination,
  HTTP/2, HTTP/3 or `CONNECT` tunnels.
- Ordinary requests take an origin-form target such as `/files?id=1` or
  `OPTIONS *`. The codec requires CRLF and ASCII header values. It supports
  only `chunked` transfer coding and leaves content decompression to the caller.
- Pipelined requests run in order. A long-lived response holds up later requests
  on the same socket. Idle sockets, event streams and upgrades share
  `max_connections` (64 by default). At capacity the server attempts an error
  response (429 by default) and closes the new socket. Allow enough file
  descriptors when [raising the limit](guide.md#server-resources).
- The shutdown predicate and error renderer can run on the reactor. Blocking
  either stalls all connections. Direct body reads in `serve_with` and responses
  through `send_reader` or `chunked` keep a worker during synchronous I/O.
  Socket deadlines cannot interrupt application code. A blocked handler can
  outlive server shutdown.
- `serve`, `serve_until` and `serve_dispatch` buffer admitted request bodies.
  `buffer_bytes` counts decoded request bytes and queued response payloads.
  Budget separately for framing, socket buffers and application queues.
- `Exchange::stream` queues one chunk per socket. Return promptly from each
  poll so other sources can run. Notifications coalesce, so keep pending data
  in a bounded queue. A failed source or expired write deadline closes the
  connection without a final chunk terminator.
- Upgrades require explicit opt-in and a bodyless offer. Absolute HTTP or HTTPS
  targets require a matching Host. Authenticate and validate the handshake in
  the application. Declining closes the connection. Each upgrade handler owns
  a separate thread until it returns, with eight concurrent handoffs by default.
- The TCP client's connect timeout starts after name resolution. Even with a
  sink, `max_body_bytes` (8 MiB by default) applies to the whole response.
  For `Exchange::stream` and `Chunks::send` it applies per chunk. The application
  sets any limit on the total generated stream.
- [Stream](src/server/tests/streams.rt) and [upgrade](src/upgrade/tests.rt)
  tests use loopback without an intermediary or TLS terminator. The HTTP
  targets use `proved = False`.
