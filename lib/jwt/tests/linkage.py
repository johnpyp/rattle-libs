"""Check the native dependencies of the JWT-only executable, apart from its test oracle."""

import re
import subprocess
import sys


def output(*args):
    return subprocess.check_output(args, text=True, timeout=15)


def check(executable):
    dynamic = output("readelf", "-dW", executable)
    dependencies = set(re.findall(r"\(NEEDED\).*?\[([^]]+)\]", dynamic))
    if dependencies:
        # The dynamic loader also resolves libraries pulled in by other libraries.
        loaded = output("ldd", executable)
        if "not found" in loaded:
            raise AssertionError(loaded)
        dependencies.update(re.findall(r"^\s*(\S+)\s+=>", loaded, re.MULTILINE))
    forbidden = ("libcrypto.", "libssl.", "libgcrypt.")
    blocked = sorted(name for name in dependencies if name.rsplit("/", 1)[-1].startswith(forbidden))
    if blocked:
        raise AssertionError(f"Unexpected system cryptography dependency: {blocked}")
    symbols = output("readelf", "-Ws", executable)
    if re.search(r"\b(?:EVP|OPENSSL|OSSL|CRYPTO|PEM|gcry)_[A-Za-z0-9_]+", symbols):
        raise AssertionError("Unexpected OpenSSL or Libgcrypt symbol in JWT executable")
    print("JWT executable dependencies", sorted(dependencies))


if __name__ == "__main__":
    check(sys.argv[1])
