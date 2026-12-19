# TLS client and server streams

`rattle_tls` wraps a connected TCP socket in a blocking `Read` and `Write` stream. The caller chooses the destination, the certificate identity and any application protocol. The library uses system OpenSSL 3 or 4 on hosted x86-64 Linux. Add `//lib/tls:rattle_tls` and `@rattle//library/std` to the binary's dependencies and set `cc_deps = []`. Install the CA bundle and development libraries for `libssl` and `libcrypto`.

## Try a local handshake

This program connects both ends on loopback, trusts one disposable server
certificate and exchanges four bytes. The certificate names `server.test`.
The client checks that identity without performing a DNS lookup.

```rattle
#![dialect(Rust)]

use rattle_tls::{ClientConfig, ServerConfig};
use std::io::{self, Read, Write};
use std::net::{TcpListener, TcpStream};
use std::time::Duration;

fn main() -> io::Result<()> {
    let mut paths = std::env::args().skip(1);
    let (Some(cert), Some(key)) = (paths.next(), paths.next()) else {
        return Err(io::Error::other("expected server.pem and server.key paths"));
    };
    let server = ServerConfig::new(&cert, key);
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let tcp = TcpStream::connect(listener.local_addr()?)?;
    let (incoming, _) = listener.accept()?;
    let timeout = Duration::from_secs(5);
    for socket in [&tcp, &incoming] {
        socket.set_read_timeout(Some(timeout))?;
        socket.set_write_timeout(Some(timeout))?;
    }
    let peer = std::thread::spawn(move || -> io::Result<()> {
        let mut tls = server.accept(incoming, timeout, &|| false)?;
        let mut message = [0; 4];
        tls.read_exact(&mut message)?;
        tls.write_all(&message)
    });

    let client = ClientConfig::new().ca_bundle(cert);
    let mut tls = client.connect(tcp, "server.test", timeout, &|| false)?;
    tls.write_all(b"ping")?;
    let mut reply = [0; 4];
    tls.read_exact(&mut reply)?;
    assert_eq!(&reply, b"ping");
    peer.join().expect("loopback server panicked")
}
```

After copying the program into the exported example's `src/main.rt`, run
the following from the directory containing its `BUILD.bazel`. The
subshell removes the test identity when it exits.

```sh
(
  set -eu
  certs=$(mktemp -d)
  trap 'rm -rf "$certs"' EXIT
  openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 \
    -nodes -days 1 -subj /CN=server.test -addext subjectAltName=DNS:server.test \
    -keyout "$certs/server.key" -out "$certs/server.pem"
  bazelisk run //:app -- "$certs/server.pem" "$certs/server.key"
)
```

For a deployed service start with `ClientConfig::new()` to trust system
roots. This client verifies the server and sends no application protocol
negotiation (ALPN) extension. For a cancellable handshake, pass a callback
that returns `true` once the operation should stop.

Supply the intended server identity without a port or brackets, even if the socket was dialed by IP address. DNS names use ASCII, including any IDNA encoding. A DNS connection sends [SNI and verifies the certificate name](https://docs.openssl.org/master/man3/SSL_set1_host/). IP literals match IP subject alternative names. Every client profile requires a trusted certificate and a matching identity. Both roles require TLS 1.2 or newer and preserve a higher system minimum.

## Choose the application protocol

[ALPN](https://www.rfc-editor.org/rfc/rfc7301.html) identifiers are opaque byte strings. Pass distinct names of 1 to 255 bytes in preference order. Configuration checks lengths before the handshake and copies the names, so a client can be reused across connections.

| Client | Negotiation |
| --- | --- |
| `ClientConfig::new()` | Sends no ALPN. |
| `ClientConfig::new().offer_alpn(&[b"mqtt"])?` | Accepts MQTT or a server that omits ALPN. An empty list clears earlier choices. |
| `ClientConfig::new().require_alpn(&[b"mqtt"])?` | Requires one of the offered protocols. A missing selection fails the connection before application data can be sent. |
| `ClientConfig::http1()` | Offers only `http/1.1` and allows servers that omit ALPN. Used by `Protocol::Http1` and HTTP/1.1 upgrades. |

Inspect `stream.negotiated_alpn()` for the [selected protocol](https://docs.openssl.org/master/man3/SSL_select_next_proto/) as `Option<&[u8]>`. With several choices, dispatch to the corresponding implementation before sending application data. Only offer protocols the application implements.

## Accept a connection

```rattle
use rattle_tls::{ServerConfig, Stream};
use std::{io, net::TcpStream, time::Duration};

fn identity(chain: &str, key: &str) -> io::Result<ServerConfig> {
    let server = ServerConfig::new(chain, key).require_alpn(&[b"h2"])?;
    server.validate()?;
    Ok(server)
}

fn accept_h2(server: &ServerConfig, tcp: TcpStream) -> io::Result<Stream> {
    let timeout = Duration::from_secs(5);
    tcp.set_read_timeout(Some(timeout))?;
    tcp.set_write_timeout(Some(timeout))?;
    server.accept(tcp, timeout, &|| false)
}
```

Run `identity` once during startup. Pass each socket from
`listener.accept()?` to `accept_h2`. If your application also needs the
HTTP/2 state machine, [rattle_http2_tls](../http2/tls/README.md) combines
the handshake and session setup.

Supply a [leaf-first PEM certificate chain and matching private key](https://docs.openssl.org/3.5/man3/SSL_CTX_use_certificate/). `validate()` checks the files and key match before the first connection. Each accept loads the files anew. Use an unencrypted PEM key readable only by the service account. The server never prompts for a password. This authenticates the server to clients. Authenticate clients and authorize operations in the application.

The default server does not negotiate ALPN. With `offer_alpn`, clients may omit the extension. With `require_alpn`, an omitted extension prevents application data. Both profiles use [server preference](https://www.rfc-editor.org/rfc/rfc7301.html#section-3.2) when the client sends a list and fail if there is no overlap. When either role is configured for `h2`, it disables TLS compression and renegotiation and restricts TLS 1.2 to ephemeral ECDH with AES-GCM or ChaCha20.

## Choose trust roots

The default uses [OpenSSL's trust paths](https://docs.openssl.org/master/man3/SSL_CTX_load_verify_locations/), including `SSL_CERT_FILE` and `SSL_CERT_DIR` in the host environment. For a private service, configure trust on a single client.

```rattle
use rattle_tls::{ClientConfig, Stream};
use std::{io, net::TcpStream, time::Duration};

fn broker(tcp: TcpStream, roots: &str, cancel: &dyn Fn() -> bool) -> io::Result<Stream> {
    let timeout = Duration::from_secs(5);
    tcp.set_read_timeout(Some(timeout))?;
    tcp.set_write_timeout(Some(timeout))?;
    let client = ClientConfig::new().ca_bundle(roots).require_alpn(&[b"mqtt"])?;
    client.connect(tcp, "broker.example", timeout, cancel)
}
```

- `ca_bundle(path)` trusts only CA certificates from this PEM file.
- `additional_ca_bundle(path)` trusts the default roots plus this PEM file.

The last trust setting wins. Each connection loads its own verification context. An unreadable file or a file with no usable certificates fails the connection. Neither option changes the process environment.

## Timeouts and retries

The handshake checks cancellation at most 25 ms apart while waiting on the socket. Its timeout starts after TCP connection setup. Read and write timeouts apply per operation. Set them on the socket before connecting or through `stream.tcp()`. Keep the underlying socket nonblocking and perform all data transfer through the TLS stream.

A timed-out write may have submitted part of a TLS record. [Retry the identical bytes](https://docs.openssl.org/3.5/man3/SSL_write/) or drop the stream. Reading or flushing during an incomplete write returns `WouldBlock`. Only a TLS close notification yields a clean end of input.

For a resumable write, keep a slice of the original payload. This helper
does one write and advances the slice only by the accepted byte count.

```rattle
use rattle_tls::Stream;
use std::io::{self, Write};

fn write_turn(tls: &mut Stream, pending: &mut &[u8]) -> io::Result<()> {
    if pending.is_empty() {
        return Ok(());
    }
    let n = tls.write(pending)?;
    if n == 0 {
        return Err(io::ErrorKind::WriteZero.into());
    }
    *pending = &pending[n..];
    Ok(())
}
```

On `TimedOut`, leave the slice unchanged and retry on the same stream
within the application deadline. If the deadline expires, drop the stream.
A successful write alone cannot tell you whether the peer processed the
application message.

## Run the MQTT example

[examples/mqtt.rt](examples/mqtt.rt) opens an anonymous [MQTT 3.1.1](https://docs.oasis-open.org/mqtt/mqtt/v3.1.1/mqtt-v3.1.1.html) clean session, checks a ping response and disconnects. Supply an IP socket address, a DNS name or IP identity, and optionally a PEM CA bundle. Use a broker that negotiates `mqtt` and accepts server-assigned client IDs.

```sh
bazelisk run //lib/tls:mqtt_example -- 127.0.0.1:8883 broker.example /absolute/path/to/ca.pem
```

For an offline run with a temporary broker and fresh certificates, run `bazelisk test //lib/tls:config_test //lib/tls:rattle_tls_test`. These tests use the `openssl` command and Python's `ssl` module. They cover protocol negotiation, trust isolation, DNS and IP identities, wildcard boundaries, cancellation, timeouts, truncated connections and write retries under backpressure.

## Caveats / Unsupported

- The backend requires system OpenSSL 3 or 4 on hosted x86-64 Linux. It wraps an already connected TCP socket with a blocking API. The caller handles DNS, TCP connection setup and socket timeouts.
- The server loads one PEM certificate chain and matching unencrypted PEM key per accept. There is no SNI-based identity switching, private-key password prompt, client certificate authentication (mTLS) or certificate pinning. The application must authenticate clients that need privileged access.
- Certificates need a matching [subject alternative name](https://docs.openssl.org/master/man3/X509_check_host/). A common name alone or a partial wildcard such as `api*.example.com` fails verification.
- The [pooled HTTP client](../http/README.md#choose-a-protocol-and-trust-policy) offers `h2` and `http/1.1` by default. Offering `h2` applies the HTTP/2 TLS restrictions to the entire handshake, even when HTTP/1.1 wins. A failed handshake ends the attempt. The [HTTP/2 adapter](../http2/tls/README.md) requires `h2` for both roles.
- ALPN and peer verification apply to the lifetime of a connection. Changes to CA bundles or server certificates take effect on new handshakes. Applications that pool streams must retire existing connections to apply those changes immediately.
- Cancellation applies only during the TLS handshake. It cannot interrupt synchronous loading of trust roots or server identity files. After the handshake, reads and writes can block indefinitely unless you set socket timeouts.
- Each `write` accepts at most 16 KiB. For resumable transfers, track the byte count from each successful write. A timed-out `write_all` can leave the offset unknown.
- Dropping a stream makes at most one nonblocking [TLS shutdown attempt](https://docs.openssl.org/master/man3/SSL_shutdown/). Read any required application acknowledgement before dropping the stream.
- The Rattle targets use `proved = False`. The [loopback tests](tests/tls.py) exercise the wrapper against a local peer and temporary certificates. They do not validate a deployment's trust roots or server configuration.
