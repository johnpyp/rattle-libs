"""Test HTTP/2 over loopback TLS with fresh local server identities."""

from contextlib import contextmanager
from pathlib import Path
import select
import socket
import ssl
import subprocess
import sys
from tempfile import TemporaryDirectory


def identity(root, name):
    cert, key = root / (name + ".pem"), root / (name + ".key")
    subprocess.run([
        "openssl", "req", "-x509", "-newkey", "ec",
        "-pkeyopt", "ec_paramgen_curve:prime256v1", "-nodes", "-days", "1",
        "-subj", f"/CN={name}", "-addext", "subjectAltName=DNS:server.test",
        "-keyout", key, "-out", cert,
    ], check=True, stderr=subprocess.PIPE, timeout=10)
    return cert, key


@contextmanager
def server(binary, cert, key, success):
    with subprocess.Popen([binary, "server", cert, key], stdout=subprocess.PIPE,
                          stderr=subprocess.PIPE) as peer:
        try:
            assert select.select([peer.stdout], [], [], 4)[0], "Listener startup timed out"
            endpoint = peer.stdout.readline().decode().strip()
            assert endpoint.startswith("127.0.0.1:")
            yield endpoint
            _, err = peer.communicate(timeout=5)
            assert (peer.returncode == 0) == success, err
        finally:
            if peer.poll() is None:
                peer.kill()


def roundtrip(binary, cert, key, roots, host, success):
    with server(binary, cert, key, success) as endpoint:
        client = subprocess.run(
            [binary, "client", endpoint, roots, host], capture_output=True, timeout=5,
        )
        assert (client.returncode == 0) == success, client.stderr
        if not success:
            assert b"certificate verification" in client.stderr


def client_requires_h2(binary, cert, key, protocols):
    context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    context.load_cert_chain(cert, key)
    context.set_alpn_protocols(protocols)
    with socket.create_server(("127.0.0.1", 0)) as listener:
        listener.settimeout(4)
        endpoint = "127.0.0.1:" + str(listener.getsockname()[1])
        with subprocess.Popen([binary, "client", endpoint, cert, "server.test"],
                              stderr=subprocess.PIPE) as peer:
            with listener.accept()[0] as tcp:
                tcp.settimeout(4)
                with context.wrap_socket(tcp, server_side=True) as tls:
                    assert tls.selected_alpn_protocol() is None
                    assert tls.recv(24) == b"", "Sent a preface without h2"
            _, err = peer.communicate(timeout=4)
            assert peer.returncode != 0 and b"ALPN" in err, err


def server_requires_h2(binary, cert, key, protocols):
    context = ssl.create_default_context(cafile=cert)
    context.set_alpn_protocols(protocols)
    with server(binary, cert, key, False) as endpoint:
        with socket.create_connection(("127.0.0.1", int(endpoint.split(":")[1])), 4) as tcp:
            try:
                with context.wrap_socket(tcp, server_hostname="server.test") as tls:
                    assert not protocols
                    assert tls.recv(24) == b"", "Sent SETTINGS without h2"
            except ssl.SSLError:
                assert protocols


def main(binary):
    with TemporaryDirectory() as directory:
        root = Path(directory)
        cert, key = identity(root, "local")
        other, _ = identity(root, "other")
        roundtrip(binary, cert, key, cert, "server.test", True)
        roundtrip(binary, cert, key, other, "server.test", False)
        roundtrip(binary, cert, key, cert, "wrong.test", False)
        for offer in ([], ["http/1.1"]):
            client_requires_h2(binary, cert, key, offer)
            server_requires_h2(binary, cert, key, offer)


if __name__ == "__main__":
    main(sys.argv[1])
