"""Refresh the embedded Jiff TZDB, or encode a private TZif for tz::include!."""

import argparse
import base64
from pathlib import Path
import re


def bundle(checkout: Path, output: Path) -> None:
    """Keep one copy of each distinct TZif payload shared by aliases."""
    crates = checkout / "crates"
    db = crates / "jiff-tzdb"
    index = (db / "tzname.rs").read_text()
    data = (db / "concatenated-zoneinfo.dat").read_bytes()
    version = re.search(r'VERSION: &str = "([^"]+)"', index)[1]
    names = re.findall(r'\(r"([^"]+)", (\d+)\.\.(\d+)\)', index)

    metadata = (crates / "jiff/src/tz/db/metadata.rs").read_text()
    primary = dict(re.findall(r'\("([^"]+)", "([^"]+)"\)', metadata))
    location = {
        name: (country, lat, lon)
        for name, country, lat, lon in re.findall(
            r'"([^"]+)",\s+TimeZoneLocation\s*\{\s+'
            r'country: country\("([A-Z]{2})"\),\s+'
            r'latitude: ([-.\d]+),\s+longitude: ([-.\d]+),',
            metadata,
        )
    }
    if set(primary) != {name for name, _, _ in names} or len(location) < 300:
        raise ValueError("unexpected Jiff TZDB metadata format")

    offsets = {}
    encoded = bytearray()
    rows = []
    for name, start, end in names:
        raw = data[int(start) : int(end)]
        if not raw.startswith(b"TZif"):
            raise ValueError(f"invalid range for {name}")
        if raw not in offsets:
            start = len(encoded)
            encoded.extend(base64.b64encode(raw))
            offsets[raw] = start, len(encoded)
            encoded.append(10)
        start, end = offsets[raw]
        alias = primary[name]
        info = location.get(alias, ("-", "-", "-"))
        rows.append(" ".join((name, alias, *info, str(start), str(end))))

    output.mkdir(parents=True, exist_ok=True)
    (output / "index.txt").write_text("\n".join(rows) + "\n")
    (output / "zones.b64").write_bytes(encoded)
    print(f"TZDB {version}, {len(rows)} names, {len(offsets)} distinct files")


def main() -> None:
    cli = argparse.ArgumentParser(description=__doc__)
    actions = cli.add_subparsers(dest="action", required=True)
    refresh = actions.add_parser("bundle", help="read a local Jiff source checkout")
    refresh.add_argument("checkout", type=Path)
    encode = actions.add_parser("encode", help="embed a private TZif file")
    encode.add_argument("file", type=Path)
    encode.add_argument("output", type=Path)
    args = cli.parse_args()
    if args.action == "bundle":
        bundle(args.checkout, Path(__file__).resolve().parent / "data")
    else:
        raw = args.file.read_bytes()
        if not raw.startswith(b"TZif"):
            cli.error("expected TZif input")
        args.output.write_bytes(base64.b64encode(raw) + b"\n")


if __name__ == "__main__":
    main()
