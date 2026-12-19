"""Read the one reviewed Pierre Highlights module for the Rattle backend."""

from dataclasses import dataclass
from hashlib import sha256
from struct import unpack_from


DIGEST = "522209e3b15305ec34483a671a7b6771f3597460aff473048b64dd7377f0c4d4"
TYPES = {0x7F: "i32", 0x7E: "i64", 0x7B: "Lanes"}
HOST = {
    "is_id_start",
    "is_id_continue",
    "fence_language",
    "fence_lex",
    "lex_line",
}
DISABLED = {(9, b"adoc"), (9, b"asciidoc"), (80, b"imba"), (105, b"marko"),
            (143, b"rst"), (143, b"restructuredtext")}


class Reader:
    def __init__(self, data):
        self.data = data
        self.pos = 0

    def done(self):
        return self.pos == len(self.data)

    def byte(self):
        n = self.data[self.pos]
        self.pos += 1
        return n

    def expect(self, byte):
        if self.byte() != byte:
            raise ValueError(f"Expected byte {byte:02x} at {self.pos - 1}")

    def take(self, count):
        end = self.pos + count
        if end > len(self.data):
            raise ValueError("Truncated module")
        data = self.data[self.pos:end]
        self.pos = end
        return data

    def vector(self):
        return self.take(self.leb())

    def leb(self, signed=False):
        value = 0
        for shift in range(0, 70, 7):
            byte = self.byte()
            value |= (byte & 127) << shift
            if byte < 128:
                return value - (1 << (shift + 7)) if signed and byte & 64 else value
        raise ValueError("Invalid LEB128 integer")

    def constant(self, ty="i32"):
        self.expect({"i32": 0x41, "i64": 0x42}[ty])
        number = self.leb(signed=True)
        self.expect(0x0B)
        return number


@dataclass(frozen=True)
class Signature:
    params: tuple
    results: tuple


class Module:
    """Only the sections and signatures of the pinned input are supported."""

    def __init__(self, data):
        if sha256(data).hexdigest() != DIGEST:
            raise ValueError("Expected unchanged @pierre/highlights 0.7.0 highlights.wasm")
        reader = Reader(data)
        if reader.take(8) != b"\0asm\x01\0\0\0":
            raise ValueError("Invalid module header")
        self.types = []
        self.imports = []
        self.types_by_func = []
        self.globals = []
        self.exports = {}
        self.table = {}
        self.bodies = []
        self.segments = []
        while not reader.done():
            tag = reader.byte()
            block = Reader(reader.vector())
            if tag == 0:
                continue
            for _ in range(block.leb()):
                self.entry(tag, block)
            if not block.done():
                raise ValueError(f"Unconsumed section {tag}")
        if set(self.imports) != HOST or len(self.bodies) + len(self.imports) != len(self.types_by_func):
            raise ValueError("Incorrect host ABI or function count")

    def entry(self, tag, reader):
        if tag == 1:
            reader.expect(0x60)
            params = tuple(TYPES[t] for t in reader.vector())
            results = tuple(TYPES[t] for t in reader.vector())
            if len(results) > 1:
                raise ValueError("Multiple results")
            self.types.append(Signature(params, results))
        elif tag == 2:
            if reader.vector() != b"env":
                raise ValueError("Unknown import module")
            self.imports.append(reader.vector().decode("ascii"))
            reader.expect(0)
            self.types_by_func.append(reader.leb())
        elif tag == 3:
            self.types_by_func.append(reader.leb())
        elif tag in (4, 5):
            if tag == 4:
                reader.expect(0x70)
            flags = reader.byte()
            initial = reader.leb()
            if flags & 1:
                reader.leb()
            if tag == 5:
                self.pages = initial
        elif tag == 6:
            ty = TYPES[reader.byte()]
            mutable = reader.byte()
            self.globals.append((ty, mutable, reader.constant(ty)))
        elif tag == 7:
            name = reader.vector().decode("ascii")
            self.exports[name] = (reader.byte(), reader.leb())
        elif tag == 8:
            raise ValueError("Start function")
        elif tag == 9:
            reader.expect(0)
            offset = reader.constant()
            for i in range(reader.leb()):
                self.table[offset + i] = reader.leb()
        elif tag == 10:
            self.bodies.append(reader.vector())
        elif tag == 11:
            reader.expect(0)
            self.segments.append((reader.constant(), reader.vector()))
        else:
            raise ValueError(f"Unexpected section {tag}")

    def signature(self, index):
        return self.types[self.types_by_func[index]]

    def block(self, reader):
        tag = reader.byte()
        if tag == 0x40:
            return Signature((), ())
        if tag in TYPES:
            return Signature((), (TYPES[tag],))
        reader.pos -= 1
        return self.types[reader.leb(signed=True)]

    def disabled_aliases(self):
        """Locate the six embedded-fence IDs Rune maps to plain text."""
        memory = bytearray(self.pages * 65536)
        for start, data in self.segments:
            if start < 0 or start + len(data) > len(memory):
                raise ValueError("Data segment outside memory")
            memory[start:start + len(data)] = data
        base = 6976
        buckets = unpack_from("<20H", memory, base)
        if buckets[0] != 40 or buckets[-1] != 2698:
            raise ValueError("Unexpected alias table")
        positions = {}
        disabled_ids = {i for i, _ in DISABLED}
        for length, (start, end) in enumerate(zip(buckets, buckets[1:])):
            stride = length + 1
            if end < start or (end - start) % stride:
                raise ValueError("Invalid alias stride")
            for at in range(base + start, base + end, stride):
                if memory[at] in disabled_ids:
                    key = (memory[at], bytes(memory[at + 1:at + stride]))
                    if key in positions:
                        raise ValueError("Duplicate disabled alias")
                    positions[key] = at
        if positions.keys() != DISABLED:
            raise ValueError("Unexpected disabled aliases")
        return sorted(positions.values())
