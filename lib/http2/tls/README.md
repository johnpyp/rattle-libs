# rattle_http2_tls

Open an [HTTP/2 session](../README.md) over a connected TCP socket. Both roles require `h2` in the TLS handshake. Run this program with the [disposable certificate command](../../tls/README.md#try-a-local-handshake) from the TLS guide. It starts its own loopback peer.

```rattle
#![dialect(Rust)]

use rattle_http2::Config;
use rattle_http2_tls::{accept, connect};
use rattle_tls::{ClientConfig, ServerConfig};
use std::io;
use std::net::{TcpListener, TcpStream};
use std::time::Duration;

fn main() -> io::Result<()> {
    let mut paths = std::env::args().skip(1);
    let (Some(cert), Some(key)) = (paths.next(), paths.next()) else {
        return Err(io::Error::other("expected server.pem and server.key paths"));
    };
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let tcp = TcpStream::connect(listener.local_addr()?)?;
    let (incoming, _) = listener.accept()?;
    let timeout = Duration::from_secs(5);
    let identity = ServerConfig::new(&cert, key);
    let peer = std::thread::spawn(move || -> io::Result<()> {
        let server = accept(incoming, identity, Config::default(), timeout, &|| false)?;
        assert_eq!(server.transport().negotiated_alpn(), Some(b"h2".as_slice()));
        Ok(())
    });

    let trust = ClientConfig::new().ca_bundle(cert);
    let session = connect(tcp, "server.test", trust, Config::default(), timeout, &|| false)?;
    assert_eq!(session.transport().negotiated_alpn(), Some(b"h2".as_slice()));
    peer.join().expect("loopback server panicked")
}
```

Add `//lib/http2/tls:rattle_http2_tls`, `//lib/http2:rattle_http2`, `//lib/tls:rattle_tls` and `@rattle//library/std` to your binary's dependencies. Set `cc_deps = []`. Pass the intended DNS name or IP without the port as `host`. Use `accept` with a `ServerConfig` for the server role. The [loopback example](tests/endpoint.rt) exercises both roles. Run `bazelisk test //lib/http2/tls:all`.

## Start a request on the verified channel

For the default trust roots pass `ClientConfig::new()`. For an internal service pass
`ClientConfig::new().ca_bundle(path)`. A socket connected to a specific IP
can still verify `inventory.example` and use `inventory.example:8443` as the
HTTP authority. Return a failed handshake to the caller before writing
HTTP bytes.

```rattle
use rattle_http2::{Headers, Session, StreamId};
use rattle_tls::Stream;
use std::error::Error;

fn start_check(session: &mut Session<Stream>, authority: &str)
    -> Result<StreamId, Box<dyn Error>>
{
    let request = Headers::request("HEAD", "https", authority, "/ready");
    let id = session.connection.open(&request, true)?;
    session.flush()?;
    Ok(id)
}
```

On a dedicated health-check connection, use `session.next_event()?` until
the matching final response or reset. Ignore informational status codes.
Treat EOF before a final response as a failed check. If this helper fails
after opening the stream, retire the session. For a shared connection keep
the ID before flushing and route events for other streams to their owners.

## Caveats / Unsupported

The explicit timeout and cancellation callback apply to the handshake. Set socket timeouts for subsequent I/O. This adapter uses the [OpenSSL backend](../../tls/README.md) on x86-64 Linux. Client certificates and HTTP/1.1 fallback are unavailable. The application is responsible for client authorization.
