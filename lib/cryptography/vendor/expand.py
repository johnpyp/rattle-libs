"""Let assemblers without LLVM 22's .base64 accept the release's instruction bytes."""

import base64
import sys


def expand(source, output):
    for line in source:
        if line.startswith(".base64 "):
            data = base64.b64decode(line.split('"')[1], validate=True)
            for start in range(0, len(data), 32):
                print(".byte " + ",".join(map(str, data[start : start + 32])), file=output)
        else:
            output.write(line)


if __name__ == "__main__":
    with open(sys.argv[1]) as source, open(sys.argv[2], "w") as output:
        expand(source, output)
