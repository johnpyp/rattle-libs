"""Cross-check the byte transport over loopback against the grpcio C core."""

import concurrent.futures
import subprocess
import sys
import threading

import grpc
from google.protobuf.wrappers_pb2 import BytesValue
from google.rpc.status_pb2 import Status

FAILURE = " bad % value\n🌍 "
BINARY = bytes([0, 255, 10, 127, 64])
SERVICE = "interop.Bytes"
CODES = {
    "identity": grpc.Compression.NoCompression,
    "gzip": grpc.Compression.Gzip,
    "deflate": grpc.Compression.Deflate,
}


def against_rattle(binary):
    peer = subprocess.Popen([binary, "server"], stdout=subprocess.PIPE, text=True)
    try:
        address = peer.stdout.readline().strip()
        assert address.startswith("127.0.0.1:")
        with grpc.insecure_channel(address) as channel:
            def stub(style, method):
                return getattr(channel, style)(
                    f"/{SERVICE}/{method}",
                    request_serializer=BytesValue.SerializeToString,
                    response_deserializer=BytesValue.FromString,
                )

            def options(reply="identity"):
                return {
                    "timeout": 5,
                    "metadata": (("echo", "client"), ("echo-bin", BINARY), ("reply", reply)),
                    "compression": CODES[reply],
                }

            def check(call):
                assert dict(call.initial_metadata())["echo"] == "client"
                assert dict(call.trailing_metadata())["echo-bin"] == BINARY

            echo = stub("unary_unary", "Echo")
            for codec, size in [("identity", 0), ("identity", 314159), ("gzip", 271828), ("deflate", 65536)]:
                request = BytesValue(value=b"*" * size)
                reply, call = echo.with_call(request, **options(codec))
                assert reply == request
                check(call)

            calls = [
                echo.future(BytesValue(value=bytes([i]) * 65536), **options())
                for i in range(8)
            ]
            for index, call in enumerate(calls):
                assert call.result().value == bytes([index]) * 65536
                check(call)

            requests = [BytesValue(value=x) for x in (b"", b"abc", BINARY)]
            result, call = stub("stream_unary", "Collect").with_call(iter(requests), **options())
            assert result.value == b"abc" + BINARY
            check(call)
            stream = stub("unary_stream", "Expand")(requests[-1], **options("gzip"))
            assert list(stream) == [requests[-1]] * 3
            check(stream)
            stream = stub("stream_stream", "Chat")(iter(requests), **options("deflate"))
            assert list(stream) == requests
            check(stream)
            large = [BytesValue(value=bytes([i]) * 400000) for i in range(3)]
            assert list(stub("stream_stream", "Chat")(iter(large), **options())) == large
            try:
                stub("unary_unary", "Reject")(BytesValue(), **options())
                raise AssertionError("expected RPC failure")
            except grpc.RpcError as error:
                assert error.code() == grpc.StatusCode.INVALID_ARGUMENT
                assert error.details() == FAILURE
                details = dict(error.trailing_metadata())["grpc-status-details-bin"]
                assert Status.FromString(details).code == 3

            wait = stub("unary_stream", "Wait")(BytesValue(), **options())
            assert next(wait) == BytesValue()
            assert dict(wait.initial_metadata())["echo"] == "client"
            assert wait.cancel()
            # A new request must still succeed after cancellation.
            assert echo(requests[-1], **options()) == requests[-1]
        assert peer.wait(timeout=5) == 0
    finally:
        if peer.poll() is None:
            peer.kill()
            peer.wait()


def against_grpcio(binary):
    def prepare(ctx):
        fields = dict(ctx.invocation_metadata())
        assert fields["echo-bin"] == BINARY
        assert 0 < ctx.time_remaining() <= 6
        ctx.set_compression(CODES[fields["reply"]])
        ctx.send_initial_metadata((("echo", fields["echo"]),))
        ctx.set_trailing_metadata((("echo-bin", BINARY),))

    def echo(request, ctx):
        prepare(ctx)
        return request

    def collect(requests, ctx):
        prepare(ctx)
        return BytesValue(value=b"".join(item.value for item in requests))

    def expand(request, ctx):
        prepare(ctx)
        yield from [request] * 3

    def chat(requests, ctx):
        prepare(ctx)
        yield from requests

    def wait(request, ctx):
        stopped = threading.Event()
        ctx.add_callback(stopped.set)
        yield request
        stopped.wait(4)

    def reject(request, ctx):
        details = Status(code=3).SerializeToString()
        ctx.set_trailing_metadata((("grpc-status-details-bin", details),))
        # grpcio leaves edge spaces unescaped. RFC 9113 forbids raw edge whitespace.
        ctx.abort(grpc.StatusCode.INVALID_ARGUMENT, FAILURE.strip())

    def method(style, handler):
        return getattr(grpc, f"{style}_rpc_method_handler")(
            handler,
            request_deserializer=BytesValue.FromString,
            response_serializer=BytesValue.SerializeToString,
        )

    handlers = {
        "Echo": method("unary_unary", echo),
        "Collect": method("stream_unary", collect),
        "Expand": method("unary_stream", expand),
        "Chat": method("stream_stream", chat),
        "Reject": method("unary_unary", reject),
        "Wait": method("unary_stream", wait),
    }
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as executor:
        server = grpc.server(executor)
        server.add_generic_rpc_handlers([grpc.method_handlers_generic_handler(SERVICE, handlers)])
        port = server.add_insecure_port("127.0.0.1:0")
        server.start()
        try:
            subprocess.run([binary, "client", f"127.0.0.1:{port}"], check=True, timeout=35)
        finally:
            server.stop(0).wait()


if __name__ == "__main__":
    against_rattle(sys.argv[1])
    print("grpcio client to Rattle server passed")
    against_grpcio(sys.argv[1])
    print("Rattle client to grpcio server passed")
