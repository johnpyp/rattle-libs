"""Exercise the Rattle service library over loopback against independent grpcio peers."""

import argparse
from concurrent import futures
import importlib
from pathlib import Path
import queue
import subprocess
import sys
import tempfile

from google.protobuf import descriptor_pb2, descriptor_pool, message_factory
import grpc
from grpc_health.v1 import health, health_pb2, health_pb2_grpc
from grpc_reflection.v1alpha import reflection, reflection_pb2, reflection_pb2_grpc

HERE = Path(__file__).resolve().parent
TIMEOUT = 8
SERVICE = "example.v1.Meter"


def bindings(directory):
    subprocess.run(
        [
            sys.executable,
            "-m",
            "grpc_tools.protoc",
            f"-I{HERE}",
            f"--grpc_python_out={directory}",
            f"--python_out={directory}",
            f"--descriptor_set_out={directory}/exchange.pb",
            str(HERE / "exchange.proto"),
        ],
        check=True,
    )
    expected = descriptor_pb2.FileDescriptorSet.FromString((HERE / "exchange.pb").read_bytes())
    actual = descriptor_pb2.FileDescriptorSet.FromString((Path(directory) / "exchange.pb").read_bytes())
    assert expected == actual, "Regenerate exchange.pb after editing exchange.proto"
    sys.path.insert(0, directory)
    return importlib.import_module("exchange_pb2"), importlib.import_module("exchange_pb2_grpc")


def check_reflection(channel):
    req = reflection_pb2.ServerReflectionRequest
    listing = req(list_services="")
    alpha = reflection_pb2_grpc.ServerReflectionStub(channel)
    first, = list(alpha.ServerReflectionInfo(iter([listing]), timeout=TIMEOUT))
    names = {item.name for item in first.list_services_response.service}
    assert names == {
        SERVICE,
        "grpc.health.v1.Health",
        "grpc.reflection.v1.ServerReflection",
        "grpc.reflection.v1alpha.ServerReflection",
    }
    # grpcio-reflection publishes v1alpha bindings. The pinned v1 fields have
    # the same tags, so invoke the stable method path with those codecs too.
    v1 = channel.stream_stream(
        "/grpc.reflection.v1.ServerReflection/ServerReflectionInfo",
        request_serializer=req.SerializeToString,
        response_deserializer=reflection_pb2.ServerReflectionResponse.FromString,
    )
    requests = [
        req(file_by_filename="not-found.proto"),
        req(host="localhost", file_containing_symbol=SERVICE + ".Count"),
        req(file_by_filename="grpc/health/v1/health.proto"),
        req(all_extension_numbers_of_type="example.v1.Sample"),
        listing,
    ]
    replies = list(v1(iter(requests), timeout=TIMEOUT))
    assert [r.original_request for r in replies] == requests
    assert replies[0].error_response.error_code == 5
    assert replies[1].valid_host == "localhost"
    raw, = replies[1].file_descriptor_response.file_descriptor_proto
    descriptor = descriptor_pb2.FileDescriptorProto.FromString(raw)
    assert descriptor.name == "exchange.proto"
    assert [m.name for m in descriptor.service[0].method] == ["Echo", "Count", "Sum", "Chat"]
    raw, = replies[2].file_descriptor_response.file_descriptor_proto
    assert descriptor_pb2.FileDescriptorProto.FromString(raw).package == "grpc.health.v1"
    assert replies[3].all_extension_numbers_response.base_type_name == "example.v1.Sample"
    assert replies[4].list_services_response == first.list_services_response

    # Construct an actual RPC from the returned descriptor alone.
    pool = descriptor_pool.DescriptorPool()
    pool.Add(descriptor)
    method = pool.FindMethodByName(SERVICE + ".Echo")
    sample = message_factory.GetMessageClass(method.input_type)
    report = message_factory.GetMessageClass(method.output_type)
    echo = channel.unary_unary(
        f"/{method.containing_service.full_name}/{method.name}",
        request_serializer=sample.SerializeToString,
        response_deserializer=report.FromString,
    )
    assert echo(sample(value=74), timeout=TIMEOUT) == report(total=74)


def check_server(peer, pb, api):
    process = subprocess.Popen([peer, "serve"], stdout=subprocess.PIPE, text=True)
    try:
        port = int(process.stdout.readline())
        with grpc.insecure_channel(f"127.0.0.1:{port}") as channel:
            stub = api.MeterStub(channel)
            channel_ready = grpc.channel_ready_future(channel)
            channel_ready.result(timeout=TIMEOUT)
            data = bytes(range(256)) * 1024
            response, call = stub.Echo.with_call(
                pb.Sample(value=6, payload=data, label=""),
                metadata=(("test-bin", b"\x00\xff"),),
                timeout=TIMEOUT,
                compression=grpc.Compression.Gzip,
            )
            assert response == pb.Report(total=6, payload=data, label="")
            assert dict(call.initial_metadata())["peer"] == "rattle"
            assert dict(call.trailing_metadata())["receipt-bin"] == b"\xff\x00"
            try:
                stub.Echo(pb.Sample(value=13), timeout=TIMEOUT)
            except grpc.RpcError as error:
                assert error.code() == grpc.StatusCode.INVALID_ARGUMENT
                assert error.details() == "unlucky 🌧"
            else:
                raise AssertionError("missing remote failure")
            assert stub.Sum(iter([]), timeout=TIMEOUT).total == 0
            assert stub.Sum((pb.Sample(value=i) for i in range(300)), timeout=TIMEOUT).total == sum(range(300))
            results = list(stub.Count(pb.Sample(value=12, payload=data), timeout=TIMEOUT))
            assert [r.total for r in results] == list(range(12))
            assert all(r.payload == data and not r.HasField("label") for r in results)
            pending = queue.Queue()
            chat = stub.Chat(iter(pending.get, None), timeout=TIMEOUT)
            try:
                for i in range(20):
                    pending.put(pb.Sample(value=i))
                    assert next(chat) == pb.Report(total=i)
            finally:
                pending.put(None)
            assert list(chat) == []

            health = health_pb2_grpc.HealthStub(channel)
            expected = health_pb2.HealthCheckResponse
            assert health.Check(health_pb2.HealthCheckRequest(), timeout=TIMEOUT).status == expected.SERVING
            listing = health.List(health_pb2.HealthListRequest(), timeout=TIMEOUT)
            assert listing.statuses[SERVICE].status == expected.SERVING
            watch = health.Watch(health_pb2.HealthCheckRequest(service=SERVICE), timeout=TIMEOUT)
            assert next(watch).status == expected.SERVING
            stub.Echo(pb.Sample(value=42), timeout=TIMEOUT)
            assert next(watch).status == expected.NOT_SERVING
            watch.cancel()
            check_reflection(channel)
        assert process.wait(timeout=TIMEOUT) == 0
    finally:
        if process.poll() is None:
            process.kill()
            process.wait()


def check_client(peer, pb, api):
    def report(sample):
        reply = pb.Report(total=sample.value, payload=sample.payload)
        if sample.HasField("label"):
            reply.label = sample.label
        return reply

    class Meter(api.MeterServicer):
        def Echo(self, request, context):
            if request.value == 13:
                context.abort(grpc.StatusCode.INVALID_ARGUMENT, "unlucky 🌧")
            assert dict(context.invocation_metadata())["test-bin"] == b"\x00\xff"
            assert 0 < context.time_remaining() < 10
            context.set_compression(grpc.Compression.Gzip)
            context.send_initial_metadata((("peer", "python"),))
            context.set_trailing_metadata((("receipt-bin", b"\xff\x00"),))
            return report(request)

        def Count(self, request, context):
            for value in range(request.value):
                yield pb.Report(total=value)

        def Sum(self, requests, context):
            return pb.Report(total=sum(sample.value for sample in requests))

        def Chat(self, requests, context):
            for sample in requests:
                yield report(sample)

    with futures.ThreadPoolExecutor(max_workers=4) as pool:
        server = grpc.server(pool)
        api.add_MeterServicer_to_server(Meter(), server)
        checks = health.HealthServicer()
        checks.set(SERVICE, health_pb2.HealthCheckResponse.SERVING)
        health_pb2_grpc.add_HealthServicer_to_server(checks, server)
        reflection.enable_server_reflection(
            (SERVICE, "grpc.health.v1.Health", reflection.SERVICE_NAME), server
        )
        port = server.add_insecure_port("127.0.0.1:0")
        server.start()
        try:
            subprocess.run([peer, "call", str(port)], check=True, timeout=TIMEOUT * 2)
        finally:
            server.stop(0).wait()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("peer", type=Path)
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as directory:
        pb, api = bindings(directory)
        check_server(args.peer.resolve(), pb, api)
        print("Rattle server passed grpcio streaming, health, reflection and metadata checks")
        check_client(args.peer.resolve(), pb, api)
        print("Rattle client passed grpcio streaming, health, reflection and metadata checks")


if __name__ == "__main__":
    main()
