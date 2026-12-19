"""Run both TLS guides with the HTTP/2 fixture's disposable server identity."""

from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

from loopback import identity


if __name__ == "__main__":
    with TemporaryDirectory() as directory:
        cert, key = identity(Path(directory), "server.test")
        for program in sys.argv[1:]:
            subprocess.run([program, cert, key], check=True, timeout=15)
