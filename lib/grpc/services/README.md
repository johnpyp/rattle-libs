# rattle_grpc_services

One typed method can serve both ends of a Protobuf RPC. This [runnable example](examples/src/main.rt) sends the actual gRPC bytes through an in-memory connection.

```rattle
#![dialect(Rust)]

use rattle_grpc_services::{Client, Kind, Method, Result, Router};
use rattle_serde::{Describe, Serde};

#[derive(Serde, Describe)]
struct Greeting {
    #[serde(id = 1)]
    text: String,
}

fn greet(name: &str) -> Result<String> {
    let hello = Method::<Greeting, Greeting>::new("/demo.Greeter/Hello", Kind::Unary)?;
    let mut routes = Router::new();
    routes.unary(&hello, |_, request| {
        Ok(Greeting {
            text: format!("Hello, {}!", request.text),
        })
    })?;

    let mut server = routes.server();
    let mut client = Client::new("localhost");
    let input = Greeting {
        text: name.to_owned(),
    };
    let call = client.request(&hello, &input)?;

    // This small call fits in one exchange over an in-memory byte stream.
    server.receive(&mut &client.take_output()[..])?;
    client.receive(&mut &server.take_output()[..])?;
    let reply = call.response(&mut client)?.unwrap();
    Ok(reply.message.text)
}

fn main() -> Result<()> {
    println!("{}", greet("Ada")?);
    Ok(())
}
```

Run `bazelisk run //lib/grpc/services/examples:greeter`. Depend on `//lib/grpc/services:rattle_grpc_services` and `@rattle//library/std`. For handwritten records, also depend on `//lib/serde:rattle_serde` and assign stable [Protobuf field numbers](../../protobuf).

## Generated services

Use the [Rattle Protobuf generator](../../protobuf/codegen) with `grpc = True` and `descriptor_set = True`. The [Meter schema](interop/exchange.proto) and [Bazel target](interop/BUILD.bazel) produce `MeterMethods::new()?`, a generated `MeterServer` trait and `FILE_DESCRIPTOR_SET`. Use `methods.router(service)?` for a complete implementation or select individual handlers on a `Router`. The [server](interop/src/server.rt) and [client](interop/src/client.rt) exercise every mode.

| Protobuf RPC | Server registration | Client call | Read the response |
| --- | --- | --- | --- |
| Unary | `router.unary(&methods.echo, handler)` | `methods.echo(&mut client, &request)` | `call.response(&mut client)?` |
| Server stream | `router.server_streaming(&methods.count, produce)` | `methods.count(&mut client, &request)` | `call.next(&mut client)?` |
| Client stream | `router.client_streaming(&methods.sum, start, add, finish)` | `methods.sum(&mut client)` | `call.response(&mut client)?` |
| Bidirectional | `router.bidi(&methods.chat, reply)` | `methods.chat(&mut client)` | `call.next(&mut client)?` |

For request streams, check `call.can_send(&client)` before `call.send(&mut client, &item)?`. Call `call.half_close(&mut client)?` after the last item. The typed client holds at most one unread streaming message per call. After taking a message, drive the client again, even with empty input. Check `call.status(&client)` for the final status and trailers. A unary result stays pending until successful trailers arrive. A late failure returns `Error::Status`.

## Drive the connection

Each `Client` or `Server` owns one [gRPC connection](..) and its calls. The application supplies transport, TLS and scheduling. Use `Client::https()` on an already secured channel. No retries, server registrations or network operations happen implicitly.

- With nonblocking I/O, wrap either endpoint in `Driver::new(endpoint)`. Poll the same duplex stream until `Step::Pending`. Wait for reads, writes when `wants_write()` is true, the next deadline or a producer wake-up. Client events identify calls by ID. The server dispatches callbacks directly.
- With your own byte loop, flush `take_output()` at startup and after every turn. Feed modest transport chunks such as 16 KiB into `receive(&mut input)`. Supply empty input after draining output, consuming a response, reaching `next_deadline()` or waking an application handler. Report EOF with `disconnected()`. Send all remaining output before closing a drained transport.
- Use `Client::timeout` for defaults and `client.prepare(&method)` with `request_with` or `stream_with` for per-call options. Set client and router hooks with `intercept`. Server handlers see request metadata and the deadline through `Context`. Set `initial_metadata()` before the first response, call `flush_initial_metadata()` to send it early, and use `trailing_metadata()` until completion.
- Dropping an open handle cancels its call on the next client turn. Use `call.cancel(&mut client)?` for explicit cancellation. `shutdown(deadline)` stops new calls and expires stragglers at the deadline. No socket is closed by the service library.

## Stateful streaming

`server_streaming` pulls an iterator of `RpcResult<Output>` as capacity becomes available. `client_streaming` owns a per-call accumulator. `bidi` replies once per received request. For other patterns, use `router.stream(&method, make)` and implement `Stream<Input, Output>`. Keep callbacks short and nonblocking.

A stream's `message` receives one input at a time. For single-request methods, delivery waits for half-close to validate cardinality. `poll` returns `Next::Message(value)` for another response, `Last(value)` for a final response, `Done` for successful trailers, or `Pending` to await more input or a wake-up. A producer pauses further request delivery while emitting messages. Return `Next::Paused` to keep requests paused while waiting for external work. Return an error status to stop the RPC. The `cancelled` callback lets an application release pending work.

### Reject an oversized stream before producing it

A report service can cap work per call and produce records on demand.
The request and response use a single numbered Protobuf field. Rejecting
the request returns a gRPC status without constructing an output list.

```rattle
use rattle_grpc_services::{Code, Kind, Method, Result, Router, Status};
use rattle_serde::{Describe, Serde};

#[derive(Serde, Describe)]
struct Page {
    #[serde(id = 1)]
    number: u32,
}

fn pages(routes: &mut Router) -> Result<Method<Page, Page>> {
    let method = Method::<Page, Page>::new("/demo.Report/Pages", Kind::ServerStreaming)?;
    routes.server_streaming(&method, |_, request| {
        if request.number > 100 {
            return Err(Status::new(Code::InvalidArgument, "at most 100 pages"));
        }
        Ok((1..=request.number).map(|number| Ok(Page { number })))
    })?;
    Ok(method)
}
```

On the client, `call.next(&mut client)?` returning `None` means the inbox
is empty. Check `call.status(&client)` for a terminal outcome. A request
for zero pages completes successfully with no messages. A request for
101 pages finishes with `Code::InvalidArgument`.

## Health and discovery

```rattle
use rattle_grpc_services::{Result, Router, health::Health, reflection::Reflection};

fn publish(routes: &mut Router, descriptor_set: &[u8]) -> Result<Health> {
    let reflection = Reflection::from_descriptor_set(descriptor_set)?;
    let health = Health::new();
    health.register(routes)?;
    reflection.register(routes)?;
    Ok(health)
}
```

Call `publish(&mut routes, meter_api::FILE_DESCRIPTOR_SET)?` after
registering the application methods. Finish initialization before calling
`health.set_serving("example.v1.Meter")` and `health.set_serving("")`.
On shutdown, `health.set_all_not_serving()` announces the change to
watchers. Drain the connections separately.

The [health protocol](https://github.com/grpc/grpc-proto/blob/a0515b76877ff1298b0f430198043705a216541d/grpc/health/v1/health.proto) supports Check, List and Watch. The empty name represents the whole server and starts as `NOT_SERVING`. Unknown names give `NOT_FOUND` on Check and a live `SERVICE_UNKNOWN` watch. Clones share a registry. Wake each affected server after changes.

Install [reflection](https://github.com/grpc/grpc-proto/blob/a0515b76877ff1298b0f430198043705a216541d/grpc/reflection/v1/reflection.proto) last to capture the active service names. `register` exposes v1 and v1alpha. `register_v1` exposes v1 only. Both answer file, symbol, extension and list queries. Supply import-complete descriptor sets for the services you want clients to inspect.

On the client, `ServerReflectionMethods` opens a bidirectional reflection stream. Add returned files to `Reflection::new()` with `add_files`. Use `method(path)` to look up request and response type names and streaming modes.

## Verification

Run `bazelisk test //lib/grpc/services/...`. The standard descriptors and regeneration commands are [documented here](proto). To cross-check against independent Python gRPC peers, install `grpcio`, `grpcio-tools`, `grpcio-health-checking` and `grpcio-reflection` in a development environment, then run

```sh
bazelisk build //lib/grpc/services/interop:grpc_service_peer
python3 lib/grpc/services/interop/check.py bazel-bin/lib/grpc/services/interop/grpc_service_peer
```

The [loopback check](interop/check.py) generates Python bindings independently and tests both client and server roles over TCP, including duplex ordering, compressed messages, binary trailers, remote errors, health transitions and discovery. It also builds and calls an RPC from a reflected schema. Python is only used by this optional test.

## Caveats / Unsupported

- Typed methods use binary Protobuf over native HTTP/2 gRPC (`application/grpc` or `application/grpc+proto`). There is no gRPC-Web or ProtoJSON adapter. Applications manage credentials, connection establishment, load balancing and retries. See [transport coverage](../CONFORMANCE.md).
- Default [transport limits](..) allow 100 concurrent calls, 8 KiB per header section and 4 MiB per message before and after compression. Peers can impose tighter limits. The [Protobuf codec](../../protobuf/guide.md#schema-export-and-limits) separately defaults to 16 MiB and depth 64. Check both `Config` and `Method::with_limits` when increasing message sizes.
- Calls have no deadline by default. Callbacks run on the connection owner. Blocking a callback stalls other RPCs, cancellation and timers. A paused stream can retain bytes already allowed by its HTTP/2 window in addition to the client's one unread message.
- Health is application-reported. `Health::with_limits` defaults to 1,024 entries per List and 16 queued changes per Watch. An overrun ends that RPC with `RESOURCE_EXHAUSTED`. The application must resubscribe after a watch falls behind.
- Reflection uses one registry for every host. Every loaded file is queryable, including any embedded source information. Use a router interceptor to restrict access. Listing a service does not guarantee that its descriptor was supplied. Discovery checks imports, symbols and registered streaming modes where descriptors exist. It cannot verify handwritten payload types or build dynamic codecs.
- A reflection registry accepts up to 16 MiB of serialized descriptors, 262,144 symbols and 1,024 bytes per qualified symbol. A file reply includes its transitive imports and must also fit the connection's message limit.
