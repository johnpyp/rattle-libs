"""Cross-check the development exchange binary with protoc and generated Python messages."""

import argparse
import importlib
import math
from pathlib import Path
import random
import struct
import subprocess
import sys
import tempfile


def run(*args, data=b""):
    return subprocess.run(args, input=data, stdout=subprocess.PIPE, check=True).stdout


def example(pb):
    station = pb.Station(id=12345, readings=[-1, 2, -(2**31), 0], site="山")
    return pb.Packet(
        count=-7,
        elapsed=-(2**63),
        channel=2**32 - 1,
        serial=2**64 - 1,
        delta=-(2**31),
        drift=2**63 - 1,
        color=0x01020304,
        flags=2**64 - 1,
        lower=-(2**31),
        upper=-555,
        gain=-0.0,
        rate=1.5,
        live=True,
        name="🌎",
        data=bytes([0, 1, 254, 255]),
        quality=pb.GOOD,
        enabled=False,
        threshold=0,
        primary=station,
        stations=[station],
        history=[-0.0, 1.125, math.inf],
        parts=[0, 3, 2**32 - 1],
        grades=[88, pb.BAD],
        switches=[False, True],
        sites={"north": station},
        offsets={-5: -6},
        labels={False: "off"},
        samples=[b"", b"\1\2"],
        units=["Hz", ""],
        adjustment=0,
    )


def generate(pb, rng):
    def signed(bits):
        return rng.getrandbits(bits) - 2 ** (bits - 1)

    def floating(width):
        value = struct.unpack("<f" if width == 4 else "<d", rng.randbytes(width))[0]
        return -0.0 if math.isnan(value) else value

    def text():
        return rng.choice(["", "a/b~", "山", "🌎", "café", "λ", "a\0b", "वायु", "x" * 175])

    def station():
        return pb.Station(
            id=rng.getrandbits(64),
            readings=[signed(32) for _ in range(rng.randrange(15))],
            site=text(),
        )

    packet = pb.Packet(
        count=signed(32),
        elapsed=signed(64),
        channel=rng.getrandbits(32),
        serial=rng.getrandbits(64),
        delta=signed(32),
        drift=signed(64),
        color=rng.getrandbits(32),
        flags=rng.getrandbits(64),
        lower=signed(32),
        upper=signed(64),
        gain=floating(4),
        rate=floating(8),
        live=bool(rng.getrandbits(1)),
        name=text(),
        data=rng.randbytes(rng.randrange(350)),
        quality=rng.choice([0, 1, 2, signed(32)]),
        stations=[station() for _ in range(rng.randrange(4))],
        history=[floating(8) for _ in range(rng.randrange(25))],
        parts=[rng.getrandbits(32) for _ in range(rng.randrange(8))],
        grades=[rng.choice([0, 1, 2, signed(32)]) for _ in range(rng.randrange(8))],
        switches=[bool(rng.getrandbits(1)) for _ in range(rng.randrange(15))],
        sites={text(): station() for _ in range(rng.randrange(5))},
        offsets={signed(32): signed(64) for _ in range(rng.randrange(5))},
        labels={False: text(), True: text()},
        samples=[rng.randbytes(rng.randrange(65)) for _ in range(rng.randrange(4))],
        units=[text() for _ in range(rng.randrange(4))],
    )
    if rng.getrandbits(1):
        packet.enabled = bool(rng.getrandbits(1))
    if rng.getrandbits(1):
        packet.threshold = rng.choice([0, rng.getrandbits(64)])
    if rng.getrandbits(1):
        packet.primary.CopyFrom(station())
    if rng.getrandbits(1):
        packet.future = text()
    selection = rng.randrange(4)
    if selection == 1:
        packet.reason = text()
    if selection == 2:
        packet.alert.CopyFrom(station())
    if selection == 3:
        packet.adjustment = signed(32)
    return packet


def varint(n):
    result = bytearray()
    while n >= 128:
        result.append((n & 127) | 128)
        n >>= 7
    result.append(n)
    return result


def frames(raw):
    start = 0
    while start < len(raw):
        size = 0
        for shift in range(0, 64, 7):
            byte = raw[start]
            start += 1
            size |= (byte & 127) << shift
            if byte < 128:
                break
        if size > len(raw) - start:
            raise ValueError("Truncated response frame.")
        yield raw[start : start + size]
        start += size


def check(pb, driver, schema):
    from google.protobuf import text_format

    reference = example(pb)
    expected = reference.SerializeToString(deterministic=True)
    sample = run(driver, "sample")
    assert sample == expected, "Reference sample differs at wire level."
    run(driver, "verify", data=expected)
    decoded = run(*schema, "--decode=interop.Packet", data=sample)
    assert text_format.Parse(decoded.decode(), pb.Packet()) == reference
    encoded = run(*schema, "--encode=interop.Packet", data=text_format.MessageToString(reference).encode())
    run(driver, "verify", data=encoded)

    rng = random.Random(0x40BC8D)
    packets = [pb.Packet(), reference] + [generate(pb, rng) for _ in range(1024)]
    wire = bytearray()
    for record in packets:
        payload = record.SerializeToString()
        wire += varint(len(payload)) + payload
    output = run(driver, data=wire)
    for index, (raw, packet) in enumerate(zip(frames(output), packets, strict=True)):
        result = pb.Packet.FromString(raw)
        # Re-serialize both in a single implementation to normalize map order
        # while checking presence, negative zero, unknown fields and all bits.
        assert result.SerializeToString(deterministic=True) == packet.SerializeToString(
            deterministic=True
        ), f"Packet {index} failed the generated cross-check."
    print(f"Verified protoc encode/decode, one exact wire sample and {len(packets)} framed packets.")


def field_signature(field):
    info = field.message_type
    if info and info.GetOptions().map_entry:
        nested = [field_signature(item) for item in info.fields]
    elif info:
        nested = info.name
    elif field.enum_type:
        nested = sorted(field.enum_type.values_by_number)
    else:
        nested = None
    arm = field.containing_oneof
    return (
        field.type,
        field.is_repeated,
        field.is_packed,
        field.has_presence,
        arm.name if arm else None,
        nested,
    )


def exported_schema(pb, driver, directory, protoc):
    for mode in ("schema", "names"):
        path = Path(directory, f"{mode}.proto")
        path.write_bytes(run(driver, mode))
        run(protoc, f"--proto_path={directory}", f"--python_out={directory}", str(path))
    names = importlib.import_module("names_pb2").Keywords.DESCRIPTOR
    assert [f.json_name for f in names.fields] == ["message", "order-id", "oneof", "123"]
    generated = importlib.import_module("schema_pb2")
    for message in ("Packet", "Station"):
        expected = getattr(pb, message).DESCRIPTOR.fields_by_number
        actual = getattr(generated, message).DESCRIPTOR.fields_by_number
        assert set(actual) == (set(expected) - {500})
        for tag, field in actual.items():
            assert field_signature(field) == field_signature(expected[tag]), (message, tag)
    reference = example(pb).SerializeToString(deterministic=True)
    record = generated.Packet.FromString(reference)
    assert record.SerializeToString(deterministic=True) == reference
    print("Verified exported schemas, reserved names, map types, presence and oneof descriptors.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("driver", type=Path, help="Built exchange executable")
    parser.add_argument("--protoc", type=Path, help="Use a specific protoc executable")
    args = parser.parse_args()
    protoc = args.protoc.resolve() if args.protoc else "protoc"
    root = Path(__file__).resolve().parent
    schema = [protoc, f"--proto_path={root}", str(root / "telemetry.proto")]
    with tempfile.TemporaryDirectory() as directory:
        run(*schema, f"--python_out={directory}")
        sys.path.insert(0, directory)
        pb = importlib.import_module("telemetry_pb2")
        check(pb, args.driver.resolve(), schema)
        exported_schema(pb, args.driver.resolve(), directory, protoc)


if __name__ == "__main__":
    main()
