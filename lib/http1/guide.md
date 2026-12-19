# Streaming HTTP and controlling the wire format

[Quick start](README.md)

## Upload from a reader

Pass a file, pipe or any other `std::io::Read` to `upload`. Leave `request.body` empty. Use `upload_into` to stream the response into a writer as well. This example sends two records from one reader to the [echo server](README.md#start-a-server).

```rattle
#![dialect(Rust)]
use rattle_http1::{Connection, Limits, Request, Result};

fn main() -> Result<()> {
    let mut client = Connection::connect("127.0.0.1:8080", Limits::default())?;
    let mut source = &b"firstsecond"[..];
    let first = Request::new("POST", "/echo").with_header("Expect", "100-continue");
    let reply = client.upload(first, &mut source, Some(5))?;
    assert_eq!(reply.body.as_slice(), b"first");

    let mut second = Request::new("POST", "/echo");
    second.trailers.append("X-Record", "2");
    let mut sink = Vec::new();
    let reply = client.upload_into(second, &mut source, None, &mut sink)?;
    assert_eq!(reply.status, 200);
    assert_eq!(sink.as_slice(), b"second");
    Ok(())
}
```

- `Some(n)` sends exactly the next `n` bytes with Content-Length. An early EOF is `Error::Truncated`. Supplying trailers selects chunked framing while keeping the exact byte count.
- `None` selects chunked framing until EOF. The client counts decoded bytes and chunk metadata independently. At the body limit it reads one more byte to distinguish EOF from overflow.
- `Expect: 100-continue` defers reading the source. A final reply before the interim 100 leaves the reader untouched and retires the connection.
- Local validation errors, including a known oversize body or conflicting framing, preserve the source and connection. Once transmission begins, a source, sink or protocol failure closes the socket. A failed chunked upload never sends a successful terminator.

Socket deadlines apply to network operations. The caller controls timeouts on the supplied reader and writer.

## Inspect before accepting a body

`serve_dispatch` takes a shutdown predicate, an error renderer, an admission callback and a handler. Check credentials and choose a route limit in the admission callback. Return `Admission::Reject(response)` to close the connection with a final reply. On `Admission::Read`, the server checks the length before acknowledging `Expect: 100-continue`, then reads the body without holding a worker. The handler receives the chosen context and the original head. `receive` transfers ownership of the decoded bytes and trailers.

```rattle
#![dialect(Rust)]
use rattle_http1::{Admission, Limits, Response, Result, Server};

fn main() -> Result<()> {
    let server = Server::bind("127.0.0.1:8080", Limits::default())?;
    server.serve_dispatch(
        || false,
        |error| Response::text(error.status(), error.message()),
        |head| {
            if head.method == "POST" && head.path() == "/echo" {
                Admission::Read { limit: 4096, context: () }
            } else {
                Admission::Reject(Response::text(404, "Use POST /echo."))
            }
        },
        |(), exchange, head| {
            let request = exchange.receive(head, 4096)?;
            exchange.send(Response::new(200).with_body(request.body))
        },
    )
}
```

To stream uploads directly to a file, use `serve_with(stopping, errors, handler)`. Its handler receives the head before any body. After authorization, call `exchange.receive_into(limit, &mut sink)` to consume the body on that worker and return decoded trailers. An early final reply closes a connection with an unread body, including a chunked body awaiting its terminator.

`exchange.send(response)` moves the owned body into the output queue. `exchange.send_bytes(status, headers, &bytes)` copies a borrowed body. Both release the worker when the handler returns.

## Stream a download

Use a reader for an existing file or a writer for a generated response. This handler works with `Server::serve_with`. A production application can substitute `std::fs::File` for the sample archive.

```rattle
use std::io::Write;
use rattle_http1::{Exchange, Headers, RequestHead, Response, Result};

fn report(exchange: &mut Exchange, head: RequestHead) -> Result<()> {
    if !matches!(head.method.as_str(), "GET" | "HEAD") || head.path() != "/visitors.csv" {
        return exchange.send(Response::new(404))
    }
    let mut headers = Headers::new();
    headers.set("Content-Type", "text/csv");
    if head.query() == Some("archive") {
        let mut rows = &b"date,count\n2026-09-12,42\n"[..];
        let length = rows.len();
        return exchange.send_reader(200, headers, &mut rows, Some(length))
    }
    let mut stream = exchange.chunked(200, headers)?;
    stream.write_all(b"date,count\n")?;
    writeln!(stream, "2026-09-13,{}", 131)?;
    stream.finish(&Headers::new())
}
```

`send_reader` consumes exactly the next `Some(n)` bytes. Pass `None` to stream chunks until EOF. The body limit, chunk metadata budget and write timeout apply to the complete transfer. The caller controls blocking reads. Invalid framing or a known oversize body fails before reading. An early EOF for a fixed length or a read failure closes the socket without completing the message.

`Chunks` implements `std::io::Write`, so you can use `std::io::copy` and formatting macros. `write_all` splits long buffers to fit the per-send limit. `flush` keeps the stream open. Always call `finish` to end it. Each `send` has its own byte limit and write deadline. Both `chunked` and `send_reader` keep a worker for the transfer. Use [`stream`](#stream-server-sent-events) when the source waits for events.

For `HEAD`, `send_reader` leaves the source untouched. A generated response suppresses all body bytes, the chunk terminator and trailers. Skip expensive generation in the handler if it is unnecessary for computing headers. See [HTTP/1.1 message lengths](https://www.rfc-editor.org/rfc/rfc9112.html#section-6.3).

## Use the codec without TCP

`codec::read_request` and `codec::read_response` take a `BufRead`. Keep that reader across messages. `codec::write_request` and `codec::write_response` take a `Write`. All four take `&Limits` as their last argument. The response operations also require the original request method to handle HEAD correctly.

```rattle
#![dialect(Rust)]
use rattle_http1::{Limits, Request, Result, codec};

fn main() -> Result<()> {
    let limits = Limits::default();
    let request = Request::new("GET", "/status").with_header("Host", "local");
    let mut bytes = Vec::new();
    codec::write_request(&mut bytes, &request, &limits)?;
    let mut input = bytes.as_slice();
    let message = codec::read_request(&mut input, &limits)?.unwrap();
    assert_eq!(message.target, "/status");
    assert!(codec::read_request(&mut input, &limits)?.is_none());
    Ok(())
}
```

A clean EOF between requests yields `Ok(None)`. Truncated bodies produce `Error::Truncated`. The codec handles one message at a time, including informational responses. The TCP wrappers handle the 100 Continue handshake. Discard the channel after a codec error.

To decode directly into a file or another writer, use `codec::read_request_into(&mut input, &mut sink, &limits)` or `codec::read_response_into(&mut input, method, &mut sink, &limits)`. The return value has an empty body and preserves headers and trailers. The sink may contain a prefix after an error. Publish its contents only after the complete message validates.

To make a request on an existing `Read + Write` stream, use `exchange(stream, &request, &limits, receive)`. The callback receives the final head with an empty slice first, then decoded body chunks. Return `Ok(false)` to stop early. For a borrowed stream, `exchange_reusable` also returns a boolean indicating whether the next request can use it. Set short I/O timeouts and wrap the stream in `Deadline::new(stream, budget, &stopping)` to check cancellation and a total budget between retries.

For different upload and download budgets, construct `PreparedRequest::bytes(request, bytes, &upload_limits)` or `PreparedRequest::upload(request, &mut reader, length, &upload_limits)` with an empty `request.body`. This validates the outgoing message before dialing. Call `.exchange(&mut stream, &download_limits, receive)` once. It returns the response and a connection reuse flag. The [URL client](../http/README.md) handles dialing, verification, deadlines and this flag for you.

## Upgrade a connection

Opt in with `Server::bind(address, limits)?.allow_upgrade()`. Check the route, authority and credentials in `serve_dispatch` and return `Admission::Upgrade(context)` for a bodyless Upgrade offer. The handler gets a separate, capped thread for the handoff. With `serve_with`, all valid offers use this pool and the handler checks credentials. A handler can decline with the usual `exchange.send(response)`. The connection then closes, so bytes sent for the new protocol cannot become a subsequent HTTP request.

For [absolute HTTP or HTTPS upgrade targets](https://www.rfc-editor.org/rfc/rfc6455.html#section-4.2.1), the parser checks that the authority matches Host, accounting for the scheme’s default port, and presents the path and query to the handler. Percent escapes are preserved.

For [WebSockets](../websocket/README.md), call `rattle_websocket::Server::new().upgrade(exchange, &head)?` after authorization. A rejected offer returns `None` after sending the HTTP error. A successful offer returns a blocking WebSocket scoped to the request handler.

For another protocol, verify its handshake and pass response headers including `Connection: Upgrade` and the selected `Upgrade` value to `exchange.upgrade(&headers)`. This sends 101 and returns an `Upgraded` stream that includes any bytes already buffered by HTTP. Its timeouts apply to each read and write. `stopping()` reports server shutdown. Returning from the handler releases the connection.

On an existing transport, `upgrade::read_request`, `write_request`, `read_response` and `write_response` handle the HTTP/1.1 handshake. Preserve the buffered reader. The caller validates protocol-specific fields and decides how to handle non-101 statuses. Use `upgrade::read_rejection_body` for a bounded HTTP error body, then discard the stream.

## Stream server-sent events

The [events example](examples/events.rt) registers a bounded queue and a standard `Waker` for each subscriber. Set `Content-Type: text/event-stream` and call `exchange.stream(200, headers, source)`. The source returns promptly with a `StreamStep` on each poll.

| Step | Server action |
| --- | --- |
| `Data(bytes)` | Write one nonempty chunk. Poll again after the socket accepts it. |
| `Wait(delay)` | Release the worker until a notification or the delay expires. The minimum delay is 1 ms. |
| `End` | Send the chunk terminator. |
| `Last(bytes)` | Send the final data and terminator together. |

Capture `exchange.waker()` before calling `stream`. Publish the update first, then call `wake()`. Notifications coalesce and may arrive during a poll. Use `into_waker()` for a producer that accepts `std::task::Waker`. Keeping either handle does not retain the source. A source can use a timer to send a heartbeat.

A peer disconnect releases the source even while it waits. A failed source or expired write deadline closes the connection without completing a partial message. `HEAD` suppresses all source calls. When the server stops, a draining source receives `true` and may send one final chunk.

The `sse` module works on body bytes after HTTP transfer decoding. Create one decoder per connection and feed it each arriving buffer. The buffer can end between UTF-8 bytes, inside a line ending or after several complete events.

```rattle
#![dialect(Rust)]
use rattle_http1::sse;

fn main() -> Result<(), sse::Error> {
    let frame = sse::encode("progress", "reading\nready", Some("42"))?;
    let mut decoder = sse::Decoder::new(64 * 1024);
    for mut bytes in frame.as_bytes().chunks(3) {
        while let Some(event) = decoder.next(&mut bytes)? {
            assert_eq!(event.name, "progress");
            assert_eq!(event.data, "reading\nready");
            assert_eq!(event.last_event_id, "42");
        }
    }
    assert_eq!(decoder.last_event_id(), "42");
    Ok(())
}
```

Use LF to separate lines in data. The encoder rejects carriage returns in data, and line breaks or NUL in the event name and ID. The optional ID distinguishes retaining the current cursor from explicitly clearing it with `Some("")`.

The decoder follows the [event stream field rules](https://html.spec.whatwg.org/multipage/server-sent-events.html#parsing-an-event-stream). It recognizes LF, CRLF and CR, consumes one initial UTF-8 BOM, ignores comments, and tracks `id` and `retry`. An omitted event name defaults to `message`. Reconnection and retry scheduling belong to the caller. Drop the decoder on EOF, since a partial event has no closing blank line.

For a stream with resumable cursors, reconnect with the saved `Last-Event-ID` and create `Decoder::resuming(limit, saved_id)`. Heartbeats retain that cursor. An explicit empty `id` clears it.

This library uses strict UTF-8 and a caller-selected byte limit per record, counting ignored lines and treating CRLF as a single delimiter. Decoding errors stop that connection. The next call returns the same error. Use a fresh decoder for a new stream.

## Server resources

The Linux reactor handles readiness, deadlines and queued writes. Keep the shutdown predicate and error renderer short because the reactor calls them directly.

| Setting | Default | Purpose |
| --- | ---: | --- |
| `workers(n)` | 4 | Admission and ordinary request handlers |
| `stream_workers(n)` | 2 | Polls of independent response sources |
| `max_upgrades(n)` | 8 | Concurrent protocol handoffs, one thread each |
| `buffer_bytes(n)` | Greater of 64 MiB and twice `max_body_bytes` | Combined decoded request bytes and queued response payload bytes |

The byte limit counts received data as it arrives. A declared length reserves no storage. Each socket can have one outstanding write with its own deadline. Framing, socket buffers and application queues use separate space. Keep application queues bounded. Stop long-running handlers cooperatively with `exchange.stopping()`.

The [stream tests](src/server/tests/streams.rt) use 256 subscribers by default. To run 4,096 subscribers locally, allow two open sockets per subscriber plus room for the listener and test process.

```sh
bazel test //lib/http1:rattle_http1_test --test_env=RATTLE_HTTP_STREAMS=4096
```

## Framing and limits

- Field names are case insensitive. Surrounding spaces and tabs are stripped from values. `Headers::get` returns the first value. `get_all` iterates every occurrence in wire order. For a singleton, `headers.unique(name)?` returns `None` for a missing field and rejects duplicates. `append` and `with_header` preserve repeated fields such as Set-Cookie, including commas inside expiry dates. `set` replaces all occurrences.
- The encoder derives Content-Length for buffered bodies. Set Transfer-Encoding to chunked or supply trailers to select chunked framing. Trailers remain separate on decode. The encoder validates the complete buffered message before emitting bytes.
- The decoder requires CRLF, token field names, ASCII field values and one valid Host on requests. It rejects whitespace before a colon, folded lines, repeated singleton fields, ambiguous lengths, unsupported transfer codings and sensitive trailer fields.
- HEAD and 304 may describe an unsent representation. The decoder leaves subsequent bytes untouched. For HEAD the encoder uses the supplied representation's length or an explicit Content-Length. It omits the length when both are absent. Informational responses and 204 forbid content framing. A 205 body must be empty. An ordinary response without a length or transfer coding ends at EOF and retires its connection.
- The TCP wrappers use plaintext HTTP/1.1 with origin-form targets and `OPTIONS *`. The decoder also accepts HTTP/1.0 responses without transfer coding and closes the connection after one such response. [Protocol upgrades](#upgrade-a-connection) require explicit opt-in. Use the [URL client](../http/README.md) for HTTPS. The TCP wrappers do not handle proxy routing, CONNECT, redirects or content decompression.

| `Limits` field | Default | Applies to |
| --- | ---: | --- |
| `max_header_bytes` | 32 KiB | Start line, fields and delimiters |
| `max_headers` | 100 | Each header or trailer section |
| `max_body_bytes` | 8 MiB | Decoded bodies, buffered output, a complete upload or reader response, or one generated chunk |
| `max_chunk_metadata_bytes` | 128 KiB | Chunk lines, delimiters and trailers per decoded message, buffered message or upload |
| `max_informational` | 8 | Interim replies before a client's final response |
| `max_connections` | 64 | Concurrent sockets, including idle keep-alive, event streams and upgrades |
| `max_requests_per_connection` | 1,000 | Requests a server accepts before closing a socket |
| `connect_timeout` | 10 s | TCP connection attempts after address resolution |
| `read_timeout` | 30 s | Reading a request or response, including server admission and partial reads |
| `write_timeout` | 5 s | A buffered message, client upload, reader response or one generated chunk |

`Error` identifies the failure without including request data. `status()` suggests an HTTP status for inbound failures and `into_io()` adapts an error to an I/O boundary.

The [codec tests](src/tests.rt) replay split messages at every byte boundary and inject interrupted reads and short writes. The [loopback tests](src/loopback.rt) exercise live sockets, ordered pipelines, admission and deadlines. The [upload tests](src/uploads.rt) check both ends of completed and aborted transfers, early rejection and connection reuse. The Bazel targets use `proved = False`.
