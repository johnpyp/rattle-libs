"""Independent HTTP, WebSocket and zlib peers on private loopback TLS streams."""

import base64
import hashlib
import os
import socket
import ssl
import struct
import subprocess
import sys
import zlib
from pathlib import Path
from tempfile import TemporaryDirectory

GUID = b"258EAFA5-E914-47DA-95CA-C5AB0DC85B11"
TAIL = b"\0\0\xff\xff"


def certificate(root):
    cert, key = root / "local.pem", root / "local.key"
    subprocess.run(
        [
            "openssl", "req", "-newkey", "ec", "-pkeyopt", "ec_paramgen_curve:prime256v1",
            "-nodes", "-x509", "-days", "1", "-subj", "/CN=localhost",
            "-addext", "subjectAltName=DNS:localhost", "-keyout", key, "-out", cert,
        ], check=True, capture_output=True, timeout=5,
    )
    return cert, key


def challenge(nonce):
    return base64.b64encode(hashlib.sha1(nonce + GUID).digest())


def fields(reader):
    headers = {}
    while (line := reader.readline()) != b"\r\n":
        name, value = line.split(b":", 1)
        headers[name.lower()] = value.strip()
    assert headers[b"upgrade"].lower() == b"websocket"
    assert headers[b"connection"].lower() == b"upgrade"
    assert headers[b"sec-websocket-protocol"] == b"demo"
    assert b"permessage-deflate" in headers[b"sec-websocket-extensions"]
    return headers


def mask(data, key):
    return bytes(b ^ key[i % 4] for i, b in enumerate(data))


def frame(opcode, data, masked=False):
    length = len(data)
    if length < 126:
        size = bytes([length])
    elif length < 65536:
        size = struct.pack(">BH", 126, length)
    else:
        size = struct.pack(">BQ", 127, length)
    if masked:
        key = os.urandom(4)
        size = bytes([size[0] | 128]) + size[1:] + key
        data = mask(data, key)
    return bytes([opcode]) + size + data


def read(reader, masked):
    first, second = reader.read(2)
    assert bool(second & 128) == masked
    length = second & 127
    if length == 126:
        length = int.from_bytes(reader.read(2), "big")
        assert length >= 126
    elif length == 127:
        length = int.from_bytes(reader.read(8), "big")
        assert 65536 <= length < 2**63
    key = reader.read(4) if masked else None
    data = reader.read(length)
    assert len(data) == length
    return first, mask(data, key) if masked else data


def compress(codec, data):
    result = codec.compress(data) + codec.flush(zlib.Z_SYNC_FLUSH)
    assert result.endswith(TAIL)
    return result[:-4]


def as_server(tls):
    with tls.makefile("rb") as reader:
        assert reader.readline() == b"GET /chat?q=%2F HTTP/1.1\r\n"
        headers = fields(reader)
        nonce = headers[b"sec-websocket-key"]
        assert len(base64.b64decode(nonce, validate=True)) == 16
        assert headers[b"origin"] == b"https://example.test"
        assert headers[b"sec-websocket-version"] == b"13"
        tls.sendall(
            b"HTTP/1.1 101 Switching Protocols\r\n"
            b"Connection: Upgrade\r\nUpgrade: websocket\r\n"
            b"Sec-WebSocket-Accept: " + challenge(nonce) + b"\r\n"
            b"Sec-WebSocket-Protocol: demo\r\n"
            b"Sec-WebSocket-Extensions: permessage-deflate\r\n\r\n"
        )
        decoder = zlib.decompressobj(-15)
        encoder = zlib.compressobj(wbits=-15)
        for _ in range(2):
            op, compressed = read(reader, True)
            text = decoder.decompress(compressed + TAIL)
            assert op == 0xC1 and text == "Hello, 世界!".encode() * 500
            tls.sendall(frame(0xC1, compress(encoder, text)))
        assert read(reader, True) == (0x02, b"part")
        assert read(reader, True) == (0x89, b"near")
        assert read(reader, True) == (0x80, b"two")
        tls.sendall(frame(0x8A, b"near") + frame(0x82, b"parttwo"))
        op, compressed = read(reader, True)
        data = decoder.decompress(compressed + TAIL)
        assert op == 0xC2 and data == bytes([250]) * 65536
        tls.sendall(frame(0x82, data))
        assert read(reader, True) == (0x88, b"\x03\xe8done")
        tls.sendall(frame(0x88, b"\x03\xe8"))


def as_client(tls):
    nonce = base64.b64encode(os.urandom(16))
    tls.sendall(
        b"GET /chat HTTP/1.1\r\nHost: localhost\r\nConnection: Upgrade\r\n"
        b"Upgrade: websocket\r\nOrigin: https://example.test\r\n"
        b"Sec-WebSocket-Version: 13\r\nSec-WebSocket-Key: " + nonce + b"\r\n"
        b"Sec-WebSocket-Protocol: demo\r\n"
        b"Sec-WebSocket-Extensions: permessage-deflate\r\n\r\n"
    )
    with tls.makefile("rb") as reader:
        assert reader.readline().startswith(b"HTTP/1.1 101 ")
        assert fields(reader)[b"sec-websocket-accept"] == challenge(nonce)
        encoder = zlib.compressobj(wbits=-15)
        decoder = zlib.decompressobj(-15)
        for _ in range(2):
            text = "€ fragmented".encode() * 250
            data = compress(encoder, text)
            tls.sendall(
                frame(0x41, data[:1], True) + frame(0x89, b"now", True)
                + frame(0x80, data[1:], True)
            )
            assert read(reader, False) == (0x8A, b"now")
            opcode, reply = read(reader, False)
            assert opcode == 0xC1 and decoder.decompress(reply + TAIL) == text
        tls.sendall(frame(0x88, b"", True))
        assert read(reader, False) == (0x88, b"")


def client_probe(binary, cert, key, *, trust=True, host="localhost"):
    context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    context.load_cert_chain(cert, key)
    context.set_alpn_protocols(["h2", "http/1.1"])
    with socket.create_server(("127.0.0.1", 0)) as listener:
        listener.settimeout(4)
        url = f"wss://{host}:{listener.getsockname()[1]}/chat?q=%2F"
        accept = trust and host == "localhost"
        command = [binary, "client" if accept else "reject", url]
        if trust:
            command.append(cert)
        with subprocess.Popen(command, env={}) as peer:
            with listener.accept()[0] as tcp:
                tcp.settimeout(4)
                try:
                    with context.wrap_socket(tcp, server_side=True) as tls:
                        assert accept
                        assert tls.selected_alpn_protocol() == "http/1.1"
                        as_server(tls)
                except ssl.SSLError:
                    assert not accept
            assert peer.wait(timeout=5) == 0


def server_probe(binary, cert, key):
    context = ssl.create_default_context(cafile=cert)
    context.set_alpn_protocols(["http/1.1"])
    with subprocess.Popen([binary, "server", cert, key], stdout=subprocess.PIPE, env={}) as peer:
        host, port = peer.stdout.readline().decode().strip().split(":")
        with socket.create_connection((host, int(port)), timeout=4) as tcp:
            with context.wrap_socket(tcp, server_hostname="localhost") as tls:
                assert tls.selected_alpn_protocol() == "http/1.1"
                as_client(tls)
        assert peer.wait(timeout=5) == 0


if __name__ == "__main__":
    with TemporaryDirectory() as root:
        cert, key = certificate(Path(root))
        client_probe(sys.argv[1], cert, key)
        client_probe(sys.argv[1], cert, key, trust=False)
        client_probe(sys.argv[1], cert, key, host="127.0.0.1")
        server_probe(sys.argv[1], cert, key)
