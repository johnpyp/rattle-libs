# Protocol coverage

This native Rattle implementation follows [gRPC over HTTP/2](https://github.com/grpc/grpc/blob/master/doc/PROTOCOL-HTTP2.md). [rattle_http2](../http2) handles the connection preface, SETTINGS, HPACK, HTTP/2 framing, stream windows and control frames. gRPC adds message boundaries, metadata, status and call lifetimes. It does not depend on Python, a generated schema or an application runtime.

| Behavior | Implementation and checks |
| --- | --- |
| Request | POST, HTTP or HTTPS scheme, case-sensitive service path, TE trailers, optional timeout, message type and user agent. Unsupported media types get HTTP 415. [Field tests](src/tests/fields.rt) |
| Response | Informational responses skipped, initial metadata, independent DATA frames, mandatory status in trailers or trailers-only. Missing status uses [the HTTP mapping](https://grpc.github.io/grpc/core/md_doc_http-grpc-status-mapping.html). Invalid media cannot turn a discarded body into a successful response. [Wire tests](src/tests/wire.rt) |
| Framing | A one-byte flag and four-byte big-endian size prefix each message. Empty messages, split prefixes, several messages per frame and END_STREAM independent of messages. A declared size never allocates its entire payload in advance. [Wire tests](src/tests/wire.rt) |
| Metadata and status | Duplicate values preserve order. Binary fields accept padded, unpadded and comma-joined Base64. The header budget applies before and after splitting joined values. Outbound encoding omits padding. Percent-decoding preserves malformed escapes. All 17 status codes, reset mappings and binary status details are covered. [Field tests](src/tests/fields.rt) |
| Compression | Per-message [gzip and zlib-wrapped deflate](https://github.com/grpc/grpc/blob/master/doc/compression.md) with independent contexts, asymmetric negotiation and opt-out. Unsupported request coding returns UNIMPLEMENTED and advertises supported codings. Unsupported response coding returns INTERNAL. Both compressed and expanded sizes are limited. [Compression tests](src/tests/compression.rt) |
| Backpressure | Partial writes and fair scheduling by DATA frame. A paused call retains stream credit while returning connection credit. It can buffer the bytes already permitted by its HTTP/2 window. An active decoder can assemble one message up to the configured limit. [Flow tests](src/tests/flow.rt) and [multiplexed transfers](src/tests/multiplex.rt) |
| Lifetime | Monotonic deadlines, cancellation, early completion, refused streams, EOF and [graceful shutdown](https://grpc.io/docs/guides/server-graceful-stop/). Client transport loss maps to UNAVAILABLE, server loss to CANCELLED. [Lifecycle tests](src/tests/lifecycle.rt) |
| Transport | Arbitrary application-provided chunks or a bounded [nonblocking adapter](src/driver.rt). Partial reads, writes and flushes, interruptions and disconnects. [Driver tests](src/tests/driver.rt) |

## Timing and shutdown

Without a timeout a call may remain active indefinitely. A finite timeout is rounded upward to fit the wire's eight-digit field. The local deadline retains the requested precision. `open_at` and `next_event_at` accept explicit monotonic clock readings. Pass a consistent clock and poll regularly. The transport owner also sets its own I/O timeouts.

Automatic [keepalive](https://grpc.io/docs/guides/keepalive/) probes are opt-in on both roles. Set `Config.keepalive` to `Some(Keepalive::new(interval))` after coordinating the interval with the peer. The client minimum is ten seconds. The default probe timeout is twenty seconds. Probes normally require an active call, and any incoming bytes count as progress. The default server `PingPolicy` permits the first PING between replies, allows further probes at five-minute intervals during a call and two-hour intervals while idle, and sends GOAWAY after three strikes. Response headers or DATA reset the strike count. See [gRFC A8](https://github.com/grpc/proposal/blob/master/A8-client-side-keepalive.md).

For graceful shutdown, keep driving the connection through `is_drained()` or `Step::Closed`. An absolute shutdown deadline stops remaining RPCs. The application owns any final write timeout and closes the transport. Without periodic polling no deadline or keepalive can fire.

## Scope and limits

- The transport uses native gRPC over HTTP/2. gRPC-Web, HTTP/1 upgrades, TLS negotiation, service configuration, credentials, name resolution, load balancing and retry policy belong outside this byte API.
- The default content type is `application/grpc`. A caller selecting a custom `application/grpc+format` supplies both codecs. The typed services package handles Protobuf.
- A binary status detail is checked for valid Protobuf framing and matching code fields. The application interprets any nested details.
- HTTP/2 rejects raw whitespace at field edges under [RFC 9113 section 8.2.1](https://www.rfc-editor.org/rfc/rfc9113.html#section-8.2.1). Outgoing status messages percent-encode those spaces. In loopback checks grpcio 1.86.1 emitted raw edge spaces for such messages, causing a stream protocol error on receipt. The Python sender test uses interior spaces and the Rattle sender test exercises both edges.

## Verification

Run the deterministic tests and the separate README example with

```sh
bazelisk test //lib/grpc/...
bazelisk run //lib/grpc/examples:echo
```

The optional [Python exchange](interop/check.py) requires `grpcio`, `protobuf` and `googleapis-common-protos`. It uses ephemeral loopback sockets with the independent grpcio C core and generated `google.protobuf.BytesValue` messages.

```sh
bazelisk build //lib/grpc/interop:exchange
python3 lib/grpc/interop/check.py bazel-bin/lib/grpc/interop/exchange
```

Both roles exercise all four RPC shapes, empty and large payloads, compression, binary metadata, UTF-8 errors and rich status. Additional cases cover eight concurrent calls, a 1.2 MB duplex exchange, cancellation, a deadline and subsequent connection reuse. These are focused interoperability checks inspired by the [official scenarios](https://github.com/grpc/grpc/blob/master/doc/interop-test-descriptions.md). They use a local echo service. The [typed service suite](services) also checks generated bindings, health and reflection.
