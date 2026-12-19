"""Cross-check real flatc output and two independent runtimes in a temporary directory."""

import argparse
import json
from pathlib import Path
import random
import shutil
import subprocess
import sys
import tempfile

import flatbuffers


def run(*args, data=b"", cwd=None):
    return subprocess.run(args, input=data, cwd=cwd, check=True, stdout=subprocess.PIPE).stdout


def generate(work, binary, flatc):
    schema = run(binary, "schema")
    assert b"event:Event (id: 14)" in schema
    assert b"origin:Point (id: 15, required)" in schema
    assert b"visible:bool = null (id: 6)" in schema
    (work / "report.fbs").write_bytes(schema)
    run(flatc, "--rust", "--python", "--gen-object-api", "report.fbs", cwd=work)
    shutil.copyfile(Path(__file__).with_name("roundtrip.rs"), work / "main.rs")
    (work / "Cargo.toml").write_text(
        '[package]\nname="report"\nversion="0.0.0"\nedition="2021"\n'
        '[[bin]]\nname="report"\npath="main.rs"\n[dependencies]\n'
        'flatbuffers="=26.12.11"\n'
    )
    run("cargo", "build", "--quiet", "--target-dir", "target", cwd=work)
    sys.path.insert(0, str(work))
    return work / "target" / "debug" / "report"


def unpack(buf, prefixed):
    from telemetry.Report import Report, ReportT

    assert Report.ReportBufferHasIdentifier(buf, 0, size_prefixed=prefixed)
    if prefixed:
        assert int.from_bytes(buf[:4], "little") == len(buf) - 4
    return ReportT.InitFromPackedBuf(buf, 4 if prefixed else 0)


def pack(obj, prefixed):
    builder = flatbuffers.Builder(0)
    finish = builder.FinishSizePrefixed if prefixed else builder.Finish
    finish(obj.Pack(builder), file_identifier=b"RPT1")
    return bytes(builder.Output())


def examples(work, binary, rust, flatc):
    for prefixed in (False, True):
        args = ["--prefixed"] if prefixed else []
        flags = ["--size-prefixed"] if prefixed else []
        data = run(binary, "sample", *args)
        py = unpack(data, prefixed)
        assert py.serial == 2**64 - 1 and py.delta == -(2**63)
        assert py.sensors[2].name == "山".encode()
        assert py.labels[1] == "München 🛰".encode()
        assert py.eventType == 4 and py.event.title == "☀".encode()
        assert py.visible is False and py.limit == 0 and py.threshold is None
        assert py.state == 1 and py.status[2] == 7 and py.baseline == -30
        assert py.origin.x == 1.5 and py.path[1].y == -10.0
        assert [(entry.key, entry.value) for entry in py.weights] == [(b"north", 0), (b"south", -3)]
        run(binary, "verify", *args, data=pack(py, prefixed))
        result = run(rust, "verify", *args, data=data)
        run(binary, "verify", *args, data=result)
        (work / "sample.bin").write_bytes(data)
        run(flatc, "-t", "--strict-json", "--defaults-json", *flags, "report.fbs", "--", "sample.bin", cwd=work)
        doc = json.loads((work / "sample.json").read_text())
        assert doc["event_type"] == "Message" and doc["event"] == {"title": "☀"}
        assert doc["labels"] == ["", "München 🛰", "old"]
        assert doc["flags"] == [True, False, True] and doc["status"] == ["Active", "Idle", "Paused"]
        (work / "sample.bin").unlink()
        run(flatc, "-b", *flags, "report.fbs", "sample.json", cwd=work)
        run(binary, "verify", *args, data=(work / "sample.bin").read_bytes())


def random_report(rng):
    from telemetry.Point import PointT
    from telemetry.Note import NoteT
    from telemetry.Report import ReportT
    from telemetry.ReportWeightsEntry import ReportWeightsEntryT
    from telemetry.Sensor import SensorT

    def integer(bits):
        return rng.getrandbits(bits) - 2 ** (bits - 1)

    def text():
        return rng.choice(["", "a\0b", "Σ", "山", "☀", "a" * 512, "w/o~", "São Paulo"])

    def point():
        return PointT(x=integer(20) / 8, y=integer(22) / 16)

    def sensor():
        return SensorT(name=text(), readings=[integer(16) for _ in range(rng.randrange(16))],
                       calibrated=bool(rng.getrandbits(1)))

    def state():
        return rng.choice([0, 1, 7])

    tag = rng.choice([0, 1, 4])
    return ReportT(
        serial=rng.getrandbits(64), delta=integer(64), data=list(rng.randbytes(rng.randrange(320))),
        labels=[text() for _ in range(rng.randrange(7))],
        primary=rng.choice([None, sensor()]), sensors=[sensor() for _ in range(rng.randrange(6))],
        visible=rng.choice([None, False, True]), limit=rng.choice([None, 0, rng.getrandbits(32)]),
        state=state(), status=[state() for _ in range(rng.randrange(8))],
        path=[point() for _ in range(rng.randrange(10))],
        temperatures=[rng.choice([-0.0, float("inf"), rng.random()]) for _ in range(rng.randrange(14))],
        baseline=rng.choice([-30, integer(16)]), eventType=tag,
        event={0: None, 1: sensor(), 4: NoteT(title=text())}[tag],
        origin=point(), threshold=rng.choice([None, 0, integer(32)]),
        flags=[bool(rng.getrandbits(1)) for _ in range(rng.randrange(9))],
        weights=[ReportWeightsEntryT(key=k, value=integer(64))
                 for k in sorted({text() for _ in range(rng.randrange(8))})],
    )


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--binary", default="bazel-bin/lib/flatbuffers/interop/exchange")
    parser.add_argument("--flatc", default=shutil.which("flatc"))
    parser.add_argument("--cases", type=int, default=128)
    args = parser.parse_args()
    if not args.flatc:
        parser.error("Supply --flatc or put flatc on PATH.")
    binary = Path(args.binary).resolve()
    flatc = Path(args.flatc).resolve()
    rng = random.Random(0xF1A7)
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        rust = generate(work, binary, flatc)
        examples(work, binary, rust, flatc)
        for case in range(args.cases):
            prefixed = bool(case % 2)
            flags = ["--prefixed"] if prefixed else []
            initial = pack(random_report(rng), prefixed)
            emitted = run(binary, "echo", *flags, data=initial)
            result = run(rust, *flags, data=emitted)
            echoed = run(binary, "echo", *flags, data=result)
            # Compare using a single runtime's representation. Different
            # implementations may choose entirely different physical layouts.
            normal = pack(unpack(initial, prefixed), prefixed)
            for buf in (emitted, result, echoed):
                assert pack(unpack(buf, prefixed), prefixed) == normal, case
    print(f"flatc, generated Python and Rust passed both framing modes and {args.cases} random records")


if __name__ == "__main__":
    main()
