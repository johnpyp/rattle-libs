"""Exercise Rattle and hyper-h2 through two ordered, independently fragmented pipes."""

import os
import random
import select
import subprocess
import sys
import time

from h2.config import H2Configuration
from h2.connection import H2Connection
from h2.errors import ErrorCodes
from h2.events import (
    ConnectionTerminated,
    DataReceived,
    PingAckReceived,
    RequestReceived,
    ResponseReceived,
    StreamReset,
    TrailersReceived,
)
from h2.settings import SettingCodes


def exercise(proc, client, seed):
    h2 = H2Connection(config=H2Configuration(client_side=client))
    h2.initiate_connection()
    h2.update_settings({
        SettingCodes.HEADER_TABLE_SIZE: 256,
        SettingCodes.INITIAL_WINDOW_SIZE: 18_919,
        SettingCodes.MAX_FRAME_SIZE: 32_768,
    })
    rng = random.Random(seed)
    bodies = {
        i: bytes((n & 255) ^ i for n in range(count))
        for i, count in [(1, 321_001), (3, 193_700)]
    }
    sent = {}
    received = {1: bytearray(), 3: bytearray()}
    finished = set()
    cancelled = client
    pong = False
    closing = False

    def send_headers(i):
        fields = [
            (b":method", b"POST"),
            (b":scheme", b"https"),
            (b":authority", b"example.test"),
            (b":path", b"/exchange"),
        ] if client else [(b":status", b"200")]
        fields += [(b"x-large", b"z" * 27000), (b"content-length", str(len(bodies[i])).encode())]
        h2.send_headers(i, fields)
        sent[i] = 0

    if client:
        for i in bodies:
            send_headers(i)
        h2.send_headers(5, [
            (b":method", b"GET"), (b":scheme", b"https"),
            (b":authority", b"example.test"), (b":path", b"/cancel"),
        ])
        h2.reset_stream(5, ErrorCodes.CANCEL)
    h2.ping(b"pythonh2")
    wire = bytearray()
    os.set_blocking(proc.stdin.fileno(), False)
    deadline = time.monotonic() + 15
    while True:
        if not closing:
            for i, offset in sent.items():
                if offset == len(bodies[i]):
                    continue
                padding = rng.randrange(8)
                n = min(h2.local_flow_control_window(i), h2.max_outbound_frame_size, 8192) - padding - 1
                if n <= 0:
                    continue
                block = bodies[i][offset:offset + n]
                h2.send_data(i, block, pad_length=padding)
                sent[i] += len(block)
                if sent[i] == len(bodies[i]):
                    h2.send_headers(i, [(b"x-check", b"complete")], end_stream=True)
            if finished == set(bodies) and cancelled and pong and all(
                sent[i] == len(bodies[i]) for i in bodies
            ):
                h2.close_connection()
                closing = True
        wire.extend(h2.data_to_send())
        assert time.monotonic() < deadline, "Timed out transferring interleaved bodies"
        read, write, _ = select.select([proc.stdout], [proc.stdin] if wire else [], [], 2)
        assert read or write, "Deadlock"
        if write:
            n = os.write(proc.stdin.fileno(), wire[:rng.randint(1, 6500)])
            del wire[:n]
        if read:
            packet = os.read(proc.stdout.fileno(), rng.randint(1, 8192))
            if not packet:
                assert proc.wait(timeout=1) == 0
                assert closing and not wire
                return
            if closing:
                # Rattle may be flushing connection credit when GOAWAY crosses.
                continue
            for event in h2.receive_data(packet):
                if isinstance(event, (RequestReceived, ResponseReceived)):
                    i = event.stream_id
                    fields = dict(event.headers)
                    if i == 5:
                        assert fields[b":path"] == b"/cancel"
                        continue
                    assert fields[b"x-large"] == b"z" * 27000
                    if client:
                        assert fields[b":status"] == b"200"
                    else:
                        assert fields[b":path"] == b"/exchange"
                        send_headers(i)
                elif isinstance(event, DataReceived):
                    received[event.stream_id].extend(event.data)
                    h2.acknowledge_received_data(event.flow_controlled_length, event.stream_id)
                elif isinstance(event, TrailersReceived):
                    assert event.headers == [(b"x-check", b"complete")]
                    assert received[event.stream_id] == bodies[event.stream_id]
                    finished.add(event.stream_id)
                elif isinstance(event, StreamReset):
                    assert event.stream_id == 5 and event.error_code == ErrorCodes.CANCEL
                    cancelled = True
                elif isinstance(event, PingAckReceived):
                    assert event.ping_data == b"pythonh2"
                    pong = True
                elif isinstance(event, ConnectionTerminated):
                    raise AssertionError(event)


def main(binary):
    for role in ("client", "server"):
        for seed in range(3):
            with subprocess.Popen([binary, role], stdin=subprocess.PIPE, stdout=subprocess.PIPE) as peer:
                try:
                    exercise(peer, role == "server", seed)
                finally:
                    if peer.poll() is None:
                        peer.kill()
        print(f"Rattle {role} passed three duplex exchanges with hyper-h2.")


if __name__ == "__main__":
    main(sys.argv[1])
