# rattle_grpc

Send one encoded Protobuf message through an in-memory HTTP/2 connection and echo it back.

```rattle
#![dialect(Rust)]

use rattle_grpc::{Connection, Event, Request, Result, Status};
use std::time::Duration;

fn echo() -> Result<()> {
    let mut client = Connection::client();
    let mut server = Connection::server();
    let request = Request::new("localhost", "/demo.Echo/Repeat").timeout(Duration::from_secs(5));
    let id = client.open(&request)?;
    client.send(id, vec![8, 42])?;
    client.half_close(id)?;

    for event in server.receive(&client.take_output())? {
        match event {
            Event::Message { id, data } => server.send(id, data)?,
            Event::HalfClosed { id } => server.finish(id, Status::ok())?,
            _ => {}
        }
    }
    let (mut payload, mut outcome) = (None, None);
    for event in client.receive(&server.take_output())? {
        match event {
            Event::Message { id: call, data } if call == id => payload = Some(data),
            Event::Finished { id: call, status } if call == id => outcome = Some(status),
            _ => {}
        }
    }
    assert_eq!(outcome, Some(Status::ok()));
    assert_eq!(payload, Some(vec![8, 42]));
    Ok(())
}

fn main() -> Result<()> {
    echo()
}
```

Run [the example](examples/src/main.rt) with `bazelisk run //lib/grpc/examples:echo`. Depend on `//lib/grpc:rattle_grpc` and `@rattle//library/std`. Use [rattle_grpc_services](services) for typed Protobuf methods, generated bindings, routing, health checks and reflection.

## Own the transport

Each `Connection` owns one HTTP/2 session. The application owns the byte stream, transport security, authentication and scheduling. Both peers must see the same ordered, unmodified bytes. A read can end anywhere, including inside a header or length prefix. Pass an empty authority to omit `:authority` on a hostless transport. The client and server can run on either end of a socket, pipe or binary WebSocket tunnel.

**Nonblocking streams.** Wrap the endpoint in `Driver::new(connection)` and call `driver.poll(&mut stream)?` with the same `dyn Read + Write` stream. Use `driver.connection` for RPC operations. The driver retains partial writes and handles interrupted I/O. Let it manage all input and output.

| Step | What to do |
| --- | --- |
| `Event(event)` | Handle the event and poll again. |
| `Progress` | Retry producers with capacity and poll again. |
| `Pending` | Wait for read readiness, write readiness when `wants_write()`, a producer wake-up or `connection.next_deadline()`. |
| `Closed` | All terminal events and pending writes have drained. Close the transport. |

**Custom byte loops.** Forward `take_output()` immediately after creating each connection and after every turn. Hand off bytes in order. For each read, loop on `connection.next_event(&mut input)?` until it returns `None`. Poll with an empty slice after draining output, resuming a call or reaching the next deadline. Continue until both events and output are empty. Use modest read batches such as 16 KiB. The convenience method `receive(bytes)` collects an entire batch.

On transport loss call `disconnected()` and drain events. A paused response whose final status already arrived can still be resumed. A protocol error from `next_event` ends the session. Forward any pending GOAWAY bytes if possible. When using TLS, negotiate HTTP/2 outside this library and use `Request::https()` to describe the established channel.

## Manage calls

The client opens a case-sensitive `/Service/Method` path and uses the returned ID on this connection only. Each `send(id, bytes)` accepts one complete application message. A zero-length message is distinct from `half_close(id)`. Pass the output of [Protobuf encode](../protobuf) directly, without a delimited length prefix.

| RPC | Client sends before half-close | Server sends before finish |
| --- | --- | --- |
| Unary | One message | One message on success |
| Server streaming | One message | Zero or more messages |
| Client streaming | Zero or more messages | One message on success |
| Bidirectional | Zero or more messages | Zero or more messages, independently |

The byte API leaves cardinality and codec validation to the service. The server receives `Request`, `Message` and `HalfClosed`. It may send initial metadata with `respond` before the first message. Call `finish(id, status)` even on success. The client receives `Metadata`, messages and `Finished`. An immediate trailers-only response skips initial metadata. Check the final status even if messages have arrived.

- Check `can_send(id)` before moving a message. Each call can hold one partially sent message. Half-close and final status wait for it. `pause(id)` withholds further delivery and receive credit for that call. `resume(id)` allows progress. Keep reading other streams and flow-control updates.
- Set `Request::timeout` to a positive duration. Wake the driver at `next_deadline()` even during silence. A deadline or remote cancellation yields `Finished` on affected live calls. Stop work owned by the application. Explicit `cancel(id)` requires no local acknowledgement.
- Use `goaway()` to drain accepted calls or `shutdown(deadline)` to terminate stragglers. Flush pending output before closing. Interrupted calls are never replayed automatically.
- Attach printable text via `metadata.append`, and unencoded bytes via `metadata.append_bin` with a `-bin` suffix. `Status::with_details` accepts a serialized `google.rpc.Status` for a non-OK outcome.
- Configure request compression with `Request::encoding` and response preference with `Config::response_encoding` or `respond_with`. Supported formats are identity, gzip and zlib-wrapped deflate. Use `send_uncompressed` to opt out for one message.

Defaults allow 100 concurrent calls, 8 KiB per header section and 4 MiB per message before and after compression. Tune them using `Config` with `client_with` or `server_with`.

## Feed a client stream under backpressure

For a client-streaming call, keep one producer iterator per open call.
This helper polls at most one message when the connection has room. It
preserves an empty message and half-closes only after exhaustion.

```rattle
use rattle_grpc::{CallId, Connection, Result};

fn upload_turn(
    rpc: &mut Connection, id: CallId, messages: &mut impl Iterator<Item = Vec<u8>>,
) -> Result<bool> {
    if !rpc.can_send(id) {
        return Ok(false);
    }
    if let Some(message) = messages.next() {
        rpc.send(id, message)?;
        Ok(false)
    } else {
        rpc.half_close(id)?;
        Ok(true)
    }
}
```

Stop polling that producer on `Ok(true)`, an error or a terminal event.
On `Ok(false)`, drain output and let other calls advance. Retry after a
progress event or when credit returns. A closed call can also report
`can_send(id) == false`. Keep processing events so cancellation removes
the producer. A successful half-close completes only the request side.
Use `Event::Finished` to decide whether to publish a streamed reply.

## Caveats / Unsupported

- Both peers must speak native gRPC over HTTP/2. gRPC-Web, HTTP/1 upgrades and server push are unsupported. A WebSocket tunnel must carry the complete HTTP/2 byte stream, including its preface.
- The application supplies TLS, credentials, name resolution, load balancing and retry policy. `Request::https()` sets the scheme only.
- The core delivers whole messages. Memory use scales with concurrent calls and message sizes. A paused call can still receive bytes already permitted by its HTTP/2 window. Use [typed services](services) for Protobuf decoding and message count checks.
- No background task drives timers. Calls have no default deadline, and automatic keepalive is off by default. Poll on time and set separate transport I/O timeouts.
- A peer sending a raw leading or trailing space in `grpc-message` causes an HTTP/2 stream error. This occurred with `grpcio` 1.86.1. Rattle percent-encodes those spaces.

See [protocol coverage and tests](CONFORMANCE.md) for wire rules, keepalive settings and the independent interoperability check.
