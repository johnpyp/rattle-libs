"""Build the private native Rattle crate from the pinned lexer module."""

from pathlib import Path
import re
import sys

from lower import Function, instructions, result
from module import DIGEST, DISABLED, Module, Signature


def initialize(module):
    # Patch only the six known fence aliases in the compiled initial image.
    disabled = module.disabled_aliases()
    if sorted(module.table) != list(range(191)):
        raise ValueError("Expected the 191-slot language table")
    ids = sorted({index for index, _ in DISABLED})
    yield f"pub const DISABLED_LANG_IDS:[u8;{len(ids)}]={ids};"
    yield f"pub const LANGUAGE_COUNT:usize={len(module.table)};"
    yield f'pub const DIGEST:&str="{DIGEST}";'
    yield f'const INPUT:usize={module.globals[module.exports["inputPtr"][1]][2]};'
    yield "pub struct Engine{mem:Vec<u8>,fuel:u64,"
    for i, (ty, _, _) in enumerate(module.globals):
        yield f"g{i}:{ty},"
    yield "}"
    yield "impl Engine{pub fn new()->Self{"
    yield f"let mut mem=vec![0u8;{module.pages}*PAGE];"
    for start, data in module.segments:
        encoded = "".join(f"\\x{b:02x}" for b in data)
        yield f'mem[{start}..{start + len(data)}].copy_from_slice(b"{encoded}");'
    for at in disabled:
        yield f"mem[{at}]=0;"
    yield "Self{mem,fuel:0,"
    for i, (ty, _, value) in enumerate(module.globals):
        yield f"g{i}:{value}{ty},"
    yield "}}}"


def queries(module):
    """Recognize the fixed, acyclic accessor graph for shared session reads.

    Only these getters can omit the mutable work counter. Their full call
    graph must have no loops, writes, host calls, or indirect dispatch.
    """
    readonly = set()
    active = set()

    def visit(index):
        if index in readonly:
            return
        if index in active or index < len(module.imports):
            raise ValueError("Recursive or imported query")
        active.add(index)
        body = module.bodies[index - len(module.imports)]
        fn = Function(module, index, body)
        for op, arg in instructions(module, fn.reader):
            if op == 0x10:
                visit(arg)
            if op in (3, 0x11, 0x24, 0x40, 0xFC0A, 0xFC0B, 0xFD0B) or 0x36 <= op <= 0x3E:
                raise ValueError("Unbounded or mutating query")
        active.remove(index)
        readonly.add(index)

    for name, (kind, index) in module.exports.items():
        if kind == 0 and name.startswith(("liveLine", "liveChanges", "liveStats")):
            visit(index)
    return readonly


def exports(module, readonly):
    yield "impl Engine{"
    for name, (kind, index) in module.exports.items():
        if kind != 0 or not name.startswith("live") and name != "highlight":
            continue
        method = re.sub("[A-Z]", lambda m: "_" + m.group().lower(), name)
        sig = module.signature(index)
        params = "".join(f",a{i}:{t}" for i, t in enumerate(sig.params))
        args = "".join(f",a{i}" for i in range(len(sig.params)))
        visibility = "pub " if name.startswith("live") else ""
        receiver = "&self" if index in readonly else "&mut self"
        yield f"{visibility}fn {method}({receiver}{params})->Result<{result(sig)}>{{"
        if index not in readonly:
            yield "self.refuel();"
        yield f"f{index}(self,0{args})}}"
    yield "}"


def functions(module, readonly):
    yield "fn indirect(m:&mut Engine,depth:u32,slot:i32)->Result<()>{match slot{"
    for slot, index in sorted(module.table.items()):
        if module.signature(index) == Signature((), ()):
            yield f"{slot}=>f{index}(m,depth),"
    yield "_=>Err(Trap::Invalid)}}"
    for index, body in enumerate(module.bodies, len(module.imports)):
        yield from Function(module, index, body).render(index in readonly)


def main(source, runtime, output):
    module = Module(source.read_bytes())
    with output.open("w", encoding="utf-8", newline="\n") as out:
        out.write(runtime.read_text(encoding="utf-8"))
        readonly = queries(module)
        for section in (initialize(module), exports(module, readonly), functions(module, readonly)):
            for line in section:
                out.write(line + "\n")


if __name__ == "__main__":
    main(*map(Path, sys.argv[1:]))
