# Driving the protocol

[Quick start](README.md) · [HTTP/2](http2/README.md)

## Supply your own transport

`Connection` consumes and produces ordered bytes. You own polling, deadlines, buffering beyond its output queue, and the underlying stream. It gets client masking keys from the OS. Use `Client::request(authority, target)` and the returned verifier’s `finish(&response)` for a manually driven HTTP/1.1 handshake, or `Server::negotiate(&head)` and `rattle_http::http1::upgrade::write_response` on the server. Check credentials first.

You can also switch from a blocking handshake to your own event loop using `let (stream, mut ws, buffered) = socket.into_parts();`. Process `buffered` before reading the stream. For protocols negotiated elsewhere, `Connection::new(role, config)` assumes no extensions. Only pass agreed compression settings to `Connection::negotiated`.

```rattle
use rattle_websocket::{Connection, Message, Result};

fn consume(ws: &mut Connection, mut bytes: &[u8]) -> Result<()> {
    while let Some(message) = ws.next_message(&mut bytes)? {
        match message {
            Message::Text(text) => ws.send_text(&text)?,
            Message::Binary(data) => ws.send_binary(&data)?,
            Message::Ping(_) | Message::Pong(_) => {}
            Message::Close(_) => break,
        }
    }
    Ok(())
}
```

- Each call advances the slice through one message or the last available byte. A split header, masking key or Unicode scalar can end any read.
- Drain `ws.output()` and call `ws.consume_output(written)` after each successful partial write. Alternatively, transfer all pending bytes to the transport with `ws.take_output()`. Preserve byte order. A local send returning `Error::OutputFull` queued none of the attempted message.
- Drain after receiving, even on an error. The engine may have queued a Pong or a protocol Close. It reserves up to 262 bytes above the application limit for replies. Service the queue between messages and pause application writes under backpressure.
- `State::Closing` means the local Close has been queued. Keep receiving until the peer replies. After `State::Closed` or `State::Failed`, flush any remaining bytes and end the transport. Call `finish()` on EOF to distinguish an orderly exchange from truncation.

## Compression

Compression is off until both peers agree. Enable it with `.deflate(Deflate::default())` on each endpoint. Inspect `ws.deflate()` for the effective settings. The server checks each [RFC 7692 offer](https://www.rfc-editor.org/rfc/rfc7692.html#section-7.1) in order. Both directions support window sizes from 8 to 15 bits and start each message with fresh history by default.

Complete sends use [native DEFLATE](../compression/README.md) when the payload shrinks. Choose `ws.send_with(message, Compression::Never)` to keep a payload out of compression history. `Compression::Always` requires negotiation and compresses even short messages. Explicit fragment sends stay uncompressed. A compressed message may span many frames, with RSV1 on the first frame only. The message limit applies to both the accumulated wire payload and the decompressed output.

Avoid compressing secrets alongside untrusted input. Context reuse can also expose information across messages. See the [RFC security considerations](https://www.rfc-editor.org/rfc/rfc7692.html#section-12).

## Repeat the interoperability checks

The ordinary Bazel suite includes [independent Python TLS and zlib peers](tests/interop.py), an [HTTP/1.1 loopback server](src/tests/loopback.rt), and [HTTP/2 stream tests](http2/src/tests.rt). For the [Autobahn cases](https://github.com/crossbario/autobahn-testsuite), the optional [Kosoku](https://pypi.org/project/kosoku/) runner exercises both roles on temporary loopback ports.

```sh
bazelisk build //lib/websocket/interop:peer
uv run --isolated --python 3.11 --with kosoku==0.1.0 python lib/websocket/interop/check.py bazel-bin/lib/websocket/interop/peer
```

Pass `--role client` or `--role server` to check one direction, or append case patterns such as `'6.*' '7.*'`. The full suite runs 517 cases per role. The [test peer](interop/src/main.rt) allows 16 MiB data frames and 100,000 fragments to accommodate the performance cases. It requests client history resets and forces compression on negotiated connections, including messages that would grow. The default size-based compression policy is tested separately.
