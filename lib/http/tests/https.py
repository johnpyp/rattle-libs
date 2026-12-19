"""Independent TLS peers for protocol selection, connection reuse and cancellation."""

import gzip
import socket
import ssl
import struct
import subprocess
import sys
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from tempfile import TemporaryDirectory


class Echo(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def do_POST(self):
        assert self.connection.selected_alpn_protocol() == self.server.alpn
        assert self.headers["Expect"] == "100-continue"
        assert self.headers["Content-Length"] == "65537"
        data = self.rfile.read(65537)
        self.send_response(200)
        self.send_header("Content-Type", "application/octet-stream")
        self.send_header("Transfer-Encoding", "chunked")
        self.end_headers()
        for pos in range(0, len(data), 8192):
            chunk = data[pos : pos + 8192]
            self.wfile.write(f"{len(chunk):x}\r\n".encode() + chunk + b"\r\n")
        self.wfile.write(b"0\r\n\r\n")


def http1(cert, context, alpn):
    with ThreadingHTTPServer(("127.0.0.1", 0), Echo) as server:
        server.alpn = alpn
        server.socket = context.wrap_socket(server.socket, server_side=True)
        service = threading.Thread(target=server.serve_forever, args=(0.05,), daemon=True)
        service.start()
        try:
            url = f"https://127.0.0.1:{server.server_port}/echo"
            subprocess.run([sys.argv[1], url, cert, alpn or "none"], check=True, env={}, timeout=10)
        finally:
            server.shutdown()
            service.join()


# Fixed RFC 9113 frames keep this test independent of the Rattle codec.
DATA, HEADERS, RESET, SETTINGS, WINDOW_UPDATE = 0, 1, 3, 4, 8
END_STREAM, END_HEADERS = 1, 4


def frame(kind, flags, stream, body=b""):
    return len(body).to_bytes(3, "big") + struct.pack("!BBI", kind, flags, stream) + body


def expect(reader, kind, flags, stream):
    while True:
        header = reader.read(9)
        assert len(header) == 9
        size = int.from_bytes(header[:3], "big")
        body = reader.read(size)
        assert len(body) == size
        fields = struct.unpack("!BBI", header[3:])
        if fields[0] not in (SETTINGS, WINDOW_UPDATE):
            assert fields == (kind, flags, stream), (fields, kind, flags, stream)
            return body


def exchange(tls, reader):
    assert tls.selected_alpn_protocol() == "h2"
    assert reader.read(24) == b"PRI * HTTP/2.0\r\n\r\nSM\r\n\r\n"
    tls.sendall(frame(SETTINGS, 0, 0) + frame(SETTINGS, 1, 0))
    # Both requests must reach this one TLS connection before either reply.
    for stream in (1, 3):
        expect(reader, HEADERS, END_HEADERS | END_STREAM, stream)
    # HPACK static status 200, literal "gzip" for name 26 (content-encoding).
    for stream in (3, 1):
        tls.sendall(
            frame(HEADERS, END_HEADERS, stream, b"\x88\x0f\x0b\x04gzip")
            + frame(DATA, 0, stream, gzip.compress(b"decoded"))
            + frame(HEADERS, END_HEADERS | END_STREAM, stream, b"\x00\x07x-check\x03yes")
        )
    expect(reader, HEADERS, END_HEADERS | END_STREAM, 5)
    tls.sendall(frame(HEADERS, END_HEADERS, 5, b"\x88") + frame(DATA, 0, 5, b"prefix"))
    assert expect(reader, RESET, 0, 5) == struct.pack("!I", 8)  # CANCEL
    expect(reader, HEADERS, END_HEADERS, 7)
    assert expect(reader, DATA, END_STREAM, 7) == b"once"
    tls.sendall(frame(HEADERS, END_HEADERS, 7, b"\x88") + frame(DATA, END_STREAM, 7, b"complete"))


def http2(cert, context):
    with socket.create_server(("127.0.0.1", 0)) as server:
        server.settimeout(5)
        url = f"https://127.0.0.1:{server.getsockname()[1]}/echo"
        with subprocess.Popen([sys.argv[1], url, cert, "h2"], env={}) as process:
            try:
                connection, _ = server.accept()
                with connection, context.wrap_socket(connection, server_side=True) as tls:
                    tls.settimeout(5)
                    with tls.makefile("rb") as reader:
                        exchange(tls, reader)
                assert process.wait(timeout=5) == 0
            finally:
                if process.poll() is None:
                    process.kill()


def exercise(directory):
    cert, key = directory / "test.pem", directory / "test.key"
    subprocess.run(
        [
            "openssl", "req", "-newkey", "ec", "-pkeyopt", "ec_paramgen_curve:prime256v1",
            "-nodes", "-x509", "-days", "1", "-subj", "/CN=localhost",
            "-addext", "subjectAltName=IP:127.0.0.1", "-keyout", key, "-out", cert,
        ],
        check=True,
        capture_output=True,
    )
    context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    context.load_cert_chain(cert, key)
    http1(cert, context, None)
    context.set_alpn_protocols(["http/1.1"])
    http1(cert, context, "http/1.1")
    context.set_alpn_protocols(["h2", "http/1.1"])
    http2(cert, context)


if __name__ == "__main__":
    with TemporaryDirectory() as root:
        exercise(Path(root))
