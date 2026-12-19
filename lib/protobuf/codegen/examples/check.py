#!/usr/bin/env python3
"""Check the native plugin and generated record codecs against protoc and Python."""

from pathlib import Path
import random
import subprocess
import sys
import tempfile

from google.protobuf import descriptor_pb2, descriptor_pool, message_factory, text_format


HERE = Path(__file__).resolve().parent


def run(*args, data=b""):
    return subprocess.run(
        args, cwd=HERE, input=data, stdout=subprocess.PIPE, check=True
    ).stdout


def check_generation(protoc, plugin, driver, directory):
    output = directory / "current.pb"
    run(
        protoc,
        f"--plugin=protoc-gen-rattle={plugin}",
        f"--rattle_out=grpc,descriptor_set,file=weather.rt:{directory}",
        f"--descriptor_set_out={output}",
        "--include_imports",
        "weather.proto",
    )
    raw = output.read_bytes()
    assert raw == (HERE / "weather.pb").read_bytes(), "Refresh weather.pb"
    assert raw == run(driver, "descriptor"), "Embedded descriptor differs"
    source = run(plugin, "--descriptor-set", "--grpc", "--embed", data=raw)
    assert source == (directory / "weather.rt").read_bytes()
    assert b"WeatherMethods" not in run(plugin, "--descriptor-set", data=raw)
    return descriptor_pb2.FileDescriptorSet.FromString(raw)


def future_schema(descriptors):
    # Only the Python peer knows these two fields. The generated Rattle relay
    # must preserve them at their original nesting levels.
    pool = descriptor_pool.DescriptorPool()
    for file in descriptors.file:
        for record in file.message_type:
            if record.name in {"Station", "Reading"}:
                record.field.add(name="future", number=200, type=12, label=1)
        pool.Add(file)
    return message_factory.GetMessageClass(pool.FindMessageTypeByName("weather.v1.Reading"))


def sample(Reading, rng, depth=0):
    def signed(bits):
        return rng.getrandbits(bits) - (1 << (bits - 1))

    def text():
        return rng.choice(["", "🌁", "雪", "9", "Å", "north\0east", "a" * 130])

    def station(s):
        s.name = text()
        s.serial = rng.getrandbits(64)
        s.future = rng.randbytes(9)
        if rng.randrange(2):
            s.region = text()
        for _ in range(rng.randrange(4)):
            s.probes.add(type=text(), corrections=[0, signed(32)])

    def quality():
        return rng.choice([0, 1, -1, signed(32)])

    reading = Reading(
        pressure=rng.uniform(-10.0, 10.0),
        wind=rng.getrandbits(32),
        altitude=signed(64),
        time=signed(64),
        samples=[signed(64) for _ in range(rng.randrange(6))],
        quality=quality(),
        history=[quality() for _ in range(6)],
        averages=[rng.random(), -0.0, float("inf")],
        traces=[b"", rng.randbytes(rng.randrange(250))],
        counts={signed(64): rng.getrandbits(32), 0: 0},
        notes={True: text(), False: text()},
        future=rng.randbytes(12),
    )
    if rng.randrange(2):
        station(reading.station)
    for _ in range(rng.randrange(3)):
        station(reading.neighbors[text()])
    if rng.randrange(2):
        reading.estimated = bool(rng.randrange(2))
    if rng.randrange(2):
        reading.timezone = signed(32)
    if rng.randrange(2):
        reading.previous = quality()
    tag = rng.randrange(5)
    if tag == 1:
        reading.temperature = signed(32)
    elif tag == 2:
        reading.raw = rng.randbytes(rng.randrange(18))
    elif tag == 3:
        reading.failed.type = text()
    elif tag == 4 and depth < 4:
        reading.corrected.CopyFrom(sample(Reading, rng, depth + 1))
    return reading


def frame(data):
    size = len(data)
    prefix = bytearray()
    while size > 127:
        prefix.append(128 | (size & 127))
        size >>= 7
    prefix.append(size)
    return prefix + data


def frames(data):
    start = 0
    while start < len(data):
        size = 0
        for shift in range(0, 64, 7):
            byte = data[start]
            start += 1
            size |= (byte & 127) << shift
            if byte < 128:
                break
        assert size <= len(data) - start
        yield data[start : start + size]
        start += size


def check_wire(protoc, driver, Reading):
    schema = (protoc, "weather.proto")
    text = b"station {} estimated: false samples: -1 samples: 0 samples: 1 raw: \"\""
    raw = run(*schema, "--encode=weather.v1.Reading", data=text)
    assert run(driver, "relay", data=frame(raw)) == frame(raw)
    back = run(*schema, "--decode=weather.v1.Reading", data=raw)
    assert text_format.Parse(back.decode(), Reading()) == Reading.FromString(raw)
    rng = random.Random(62944)
    records = [Reading(), Reading.FromString(raw)] + [sample(Reading, rng) for _ in range(1024)]
    incoming = b"".join(frame(r.SerializeToString()) for r in records)
    outgoing = run(driver, "relay", data=incoming)
    for index, (record, payload) in enumerate(zip(records, frames(outgoing), strict=True)):
        actual = Reading.FromString(payload)
        assert actual.SerializeToString(deterministic=True) == record.SerializeToString(
            deterministic=True
        ), f"Round trip changed message {index}"
    print(f"Verified descriptor, plugin output and {len(records)} messages.")


if __name__ == "__main__":
    plugin, driver, protoc = (Path(arg).resolve() for arg in sys.argv[1:])
    with tempfile.TemporaryDirectory() as tmp:
        descriptor = check_generation(protoc, plugin, driver, Path(tmp))
        check_wire(protoc, driver, future_schema(descriptor))
