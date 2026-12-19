"""Use a fresh test CA and a loopback-only TLS endpoint. No external network."""

import os
import select
import socket
import ssl
import subprocess
import sys
import time
from pathlib import Path
from tempfile import TemporaryDirectory


def certificates(root):
    def openssl(*command):
        subprocess.run(
            ["openssl", *command], cwd=root, check=True, stdout=subprocess.DEVNULL,
            stderr=subprocess.PIPE, timeout=10,
        )

    key = ["-newkey", "ec", "-pkeyopt", "ec_paramgen_curve:prime256v1", "-nodes"]
    for stem, name in (("ca", "Local Test CA"), ("other", "Unrelated CA")):
        openssl("req", "-x509", *key, "-days", "1", "-subj", f"/CN={name}",
                "-addext", "basicConstraints=critical,CA:TRUE",
                "-addext", "keyUsage=critical,keyCertSign",
                "-addext", "subjectKeyIdentifier=hash",
                "-keyout", f"{stem}.key", "-out", f"{stem}.pem")
    openssl("req", "-new", *key, "-subj", "/CN=unused.test",
            "-keyout", "server.key", "-out", "server.csr")
    (root / "extensions").write_text(
        "basicConstraints=critical,CA:FALSE\n"
        "keyUsage=critical,digitalSignature\n"
        "authorityKeyIdentifier=keyid:always\n"
        "extendedKeyUsage=serverAuth\n"
        "subjectAltName=DNS:server.test,DNS:*.example.test,IP:127.0.0.1,IP:::1\n"
    )
    openssl("x509", "-req", "-in", "server.csr", "-CA", "ca.pem", "-CAkey", "ca.key",
            "-days", "1", "-extfile", "extensions", "-out", "server.pem")


def check(binary, root, host, *, mode="normal", error=None, trusted=True, sni=None, tls12=False,
          protocols=("h2", "http/1.1"), selected="http/1.1", bundle="ca.pem"):
    context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    context.load_cert_chain(root / "server.pem", root / "server.key")
    if protocols:
        context.set_alpn_protocols(list(protocols))
    if tls12:
        context.maximum_version = ssl.TLSVersion.TLSv1_2
    names = []
    context.set_servername_callback(lambda sock, name, ctx: names.append(name))
    env = {"SSL_CERT_DIR": str(root / "empty")}
    if trusted:
        env["SSL_CERT_FILE"] = str(root / "ca.pem")
    with socket.create_server(("127.0.0.1", 0)) as listener:
        listener.settimeout(3)
        endpoint = "127.0.0.1:" + str(listener.getsockname()[1])
        with subprocess.Popen([binary, endpoint, host, mode, root / bundle, selected or ""], env=env,
                              stdout=subprocess.PIPE, stderr=subprocess.PIPE) as p:
            with listener.accept()[0] as tcp:
                tcp.settimeout(3)
                if not mode.endswith(("timeout", "cancel")):
                    try:
                        with context.wrap_socket(tcp, server_side=True) as tls:
                            assert tls.selected_alpn_protocol() == selected
                            if tls12:
                                assert tls.version() == "TLSv1.2"
                            if mode == "backpressure":
                                assert select.select([p.stdout], [], [], 3)[0]
                                count = int(p.stdout.readline())
                                for index in range(count):
                                    record = bytearray()
                                    while len(record) < 16384:
                                        chunk = tls.recv(16384 - len(record))
                                        assert chunk
                                        record.extend(chunk)
                                    assert record == index.to_bytes(8, "big") + bytes(16384 - 8)
                            if mode == "require" and selected is None:
                                # The handshake completed but no application data may pass.
                                assert tls.recv(4) == b""
                            else:
                                assert tls.recv(4) == b"ping"
                                if mode == "delay":
                                    time.sleep(0.15)
                                tls.sendall(b"pong")
                                if mode != "truncated":
                                    tls.unwrap().close()
                    except (ssl.SSLError, ConnectionError):
                        if not error:
                            raise
                _, detail = p.communicate(timeout=2)
                detail = detail.decode()
                if error:
                    assert p.returncode == 1 and error in detail, (mode, host, p.returncode, detail)
                else:
                    assert p.returncode == 0, (mode, host, p.returncode, detail)
                    assert names == [sni]


def server(binary, root, *, mode="server", protocols=("http/1.1", "h2"),
           selected="h2", error=None, key="server.key", tls12=False):
    # The endpoint accepting the TCP connection acts as the TLS client.
    context = ssl.create_default_context(cafile=root / "ca.pem")
    context.verify_flags |= ssl.VERIFY_X509_STRICT
    if protocols:
        context.set_alpn_protocols(list(protocols))
    if tls12:
        context.maximum_version = ssl.TLSVersion.TLSv1_2
    with socket.create_server(("127.0.0.1", 0)) as listener:
        listener.settimeout(3)
        endpoint = "127.0.0.1:" + str(listener.getsockname()[1])
        args = [binary, endpoint, root / "server.pem", mode, root / key, selected or ""]
        with subprocess.Popen(args, stdin=subprocess.DEVNULL, stderr=subprocess.PIPE) as peer:
            with listener.accept()[0] as tcp:
                tcp.settimeout(3)
                if not mode.endswith(("timeout", "cancel")):
                    try:
                        with context.wrap_socket(tcp, server_hostname="server.test") as tls:
                            assert tls.selected_alpn_protocol() == selected
                            if error:
                                assert tls.recv(4) == b""
                            else:
                                assert tls.recv(4) == b"ping"
                                tls.sendall(b"pong")
                                tls.unwrap().close()
                    except (ssl.SSLError, ConnectionError):
                        if not error:
                            raise
                _, details = peer.communicate(timeout=3)
                if error:
                    assert peer.returncode == 1 and error in details.decode(), details
                else:
                    assert peer.returncode == 0, details


def mqtt(binary, root):
    """Run the standalone example against a broker with ALPN and a private CA."""
    context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    context.load_cert_chain(root / "server.pem", root / "server.key")
    context.set_alpn_protocols(["http/1.1", "mqtt"])
    with socket.create_server(("127.0.0.1", 0)) as listener:
        listener.settimeout(3)
        endpoint = "127.0.0.1:" + str(listener.getsockname()[1])
        command = [binary, endpoint, "server.test", root / "ca.pem"]
        with subprocess.Popen(command, env={}, stdout=subprocess.PIPE, stderr=subprocess.PIPE) as process:
            with listener.accept()[0] as tcp:
                tcp.settimeout(3)
                with context.wrap_socket(tcp, server_side=True) as tls:
                    assert tls.selected_alpn_protocol() == "mqtt"
                    with tls.makefile("rb") as reader:
                        assert reader.read(14) == b"\x10\x0c\x00\x04MQTT\x04\x02\x00\x1e\x00\x00"
                        tls.sendall(b"\x20\x02\x00\x00")
                        assert reader.read(2) == b"\xc0\x00"
                        tls.sendall(b"\xd0\x00")
                        assert reader.read(2) == b"\xe0\x00"
            output, detail = process.communicate(timeout=3)
            assert process.returncode == 0, detail
            assert output.strip() == b"MQTT broker replied."


def main(binary, example):
    with TemporaryDirectory() as directory:
        root = Path(directory)
        (root / "empty").mkdir()
        certificates(root)
        for key in ("server.key", "other.key", "missing.key"):
            checked = subprocess.run(
                [binary, "validate", root / "server.pem", root / key],
                capture_output=True, timeout=5,
            )
            if key == "server.key":
                checked.check_returncode()
            else:
                assert checked.returncode == 1 and b"InvalidInput" in checked.stderr
        check(binary, root, "server.test", sni="server.test", tls12=True)
        check(binary, root, "server.test", sni="server.test", mode="backpressure")
        check(binary, root, "sub.example.test", sni="sub.example.test", mode="delay")
        check(binary, root, "127.0.0.1")
        check(binary, root, "::1")
        for host in ("unused.test", "unknown.test", "127.0.0.2", "deep.sub.example.test"):
            check(binary, root, host, error="PermissionDenied")
        check(binary, root, "server.test", error="PermissionDenied", trusted=False)
        for invalid in ("", ".test", "bad_name", "*.example.test"):
            check(binary, root, invalid, error="InvalidInput")
        check(binary, root, "server.test", error="InvalidData", mode="truncated")
        check(binary, root, "server.test", error="ConnectionAborted", mode="cancel")
        check(binary, root, "server.test", error="TimedOut", mode="timeout")

        # Explicit HTTP/1.1, protocol-neutral defaults, strict and optional ALPN.
        name = "server.test"
        check(binary, root, name, sni=name, protocols=(), selected=None)
        check(binary, root, name, sni=name, mode="generic", selected=None)
        check(binary, root, name, sni=name, mode="offer", selected=None)
        check(binary, root, name, sni=name, mode="require", protocols=("mqtt", "ftp"), selected="mqtt")
        check(binary, root, name, sni=name, mode="offer", protocols=("ftp",), selected="ftp", tls12=True)
        check(binary, root, name, mode="require", selected=None, error="InvalidData")
        check(binary, root, name, mode="require", protocols=(), selected=None, error="InvalidData")
        check(binary, root, name, mode="generic-cancel", error="ConnectionAborted")
        check(binary, root, name, mode="generic-timeout", error="TimedOut")

        # Replacing roots must never fall back to an ambient trust anchor.
        check(binary, root, name, sni=name, mode="bundle", trusted=False)
        check(binary, root, "unknown.test", mode="bundle", error="PermissionDenied")
        check(binary, root, name, mode="bundle", bundle="other.pem", error="PermissionDenied")
        check(binary, root, name, sni=name, mode="additional", bundle="other.pem")
        check(binary, root, name, sni=name, mode="additional", trusted=False)
        check(binary, root, name, mode="bundle", bundle="missing.pem", error="InvalidInput")
        check(binary, root, name, mode="additional", bundle="extensions", error="InvalidInput")
        mqtt(example, root)
        server(binary, root)
        server(binary, root, tls12=True)
        server(binary, root, protocols=("http/1.1",), selected="http/1.1")
        server(binary, root, mode="server-offer", protocols=(), selected=None)
        server(binary, root, mode="server-generic", selected=None)
        server(binary, root, protocols=(), selected=None, error="InvalidData")
        server(binary, root, protocols=("mqtt",), error="InvalidData")
        server(binary, root, key="other.key", error="InvalidInput")
        server(binary, root, key="missing.key", error="InvalidInput")
        server(binary, root, mode="server-timeout", error="TimedOut")
        server(binary, root, mode="server-cancel", error="ConnectionAborted")


if __name__ == "__main__":
    main(os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2]))
