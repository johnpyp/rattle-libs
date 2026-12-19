"""Render the parser's entire named-symbol catalog and check font identities."""

from base64 import b64decode
from hashlib import sha256
from pathlib import Path
from struct import unpack_from
import subprocess
import sys
from tempfile import TemporaryDirectory


FONTS = {
    "DejaVuMathTeXGyre": "402d84765572444ae638e367a1853b28e10bb418a7a840b02ab11993ed1423c5",
    "KaTeX_AMS-Regular": "68534840bcfdd2bffb6f0e8deb48684dd01e7f04ea2813267577afb906de1d13",
    "KaTeX_Main-Regular": "d0332f52868370fd83ae7fa46470f90c8f2eab2fcf12bc4f88080b340c95a830",
}


def escape(symbol):
    if symbol == "~":
        return r"\textasciitilde{}"
    if symbol in "{}\\":
        return "\\" + symbol
    return symbol


def raster(executable, source, destination):
    result = subprocess.run(
        [executable, destination, source, "24"], capture_output=True, text=True
    )
    assert result.returncode == 0, (source, result.stderr)
    encoded = destination.read_bytes()
    assert encoded.startswith(b"\x89PNG\r\n\x1a\n")
    width, height = unpack_from(">II", encoded, 16)
    assert 12 < width <= 4096 and 12 < height <= 2048
    destination.unlink()


def check(executable, catalog, *fonts):
    for font in map(Path, fonts):
        data = b64decode(font.read_bytes(), validate=True)
        assert sha256(data).hexdigest() == FONTS[font.stem]
    rows = [line.split("\t") for line in Path(catalog).read_text().splitlines()]
    assert len(rows) >= 452
    with TemporaryDirectory() as directory:
        destination = Path(directory) / "sheet.png"
        for offset in range(0, len(rows), 24):
            run = rows[offset : offset + 24]
            # Exercise both math-class selection and switches within one text run.
            commands = " ".join("\\" + name for name, _, _ in run)
            text = "".join(escape(ch) for _, ch, _ in run)
            raster(executable, commands, destination)
            raster(executable, r"\text{" + text + "}", destination)


if __name__ == "__main__":
    check(*sys.argv[1:])
