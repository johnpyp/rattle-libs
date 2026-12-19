"""Lower the reviewed Highlights instructions to typed Rattle slots and labels.

The stack is virtual. Each (depth, type) pair becomes one reusable local. A
branch moves only the block results (loop parameters for a back edge), then
jumps to the structural label. No bytecode dispatcher survives the build.
"""

from dataclasses import dataclass

from module import Reader, Signature, TYPES


ZERO = {"i32": "0", "i64": "0", "Lanes": "[0;16]"}
SUFFIX = {"i32": "i", "i64": "l", "Lanes": "v"}

# Memory instructions carry an alignment hint and an unsigned byte offset.
LOAD = {
    0x28: ("i32", "i32::from_le_bytes(m.read({a},{offset})?)"),
    0x29: ("i64", "i64::from_le_bytes(m.read({a},{offset})?)"),
    0x2D: ("i32", "m.ld8({a},{offset})?"),
    0x2E: ("i32", "i16::from_le_bytes(m.read({a},{offset})?) as i32"),
    0x2F: ("i32", "u16::from_le_bytes(m.read({a},{offset})?) as i32"),
    0xFD00: ("Lanes", "m.read({a},{offset})?"),
}
STORE = {
    0x36: "{v}.to_le_bytes()",
    0x37: "{v}.to_le_bytes()",
    0x3A: "[{v} as u8]",
    0x3B: "({v} as u16).to_le_bytes()",
    0xFD0B: "{v}",
}
UNARY = {
    0x40: ("i32", "m.grow({a})?"),
    0x45: ("i32", "({a} == 0) as i32"),
    0x50: ("i32", "({a} == 0) as i32"),
    0x67: ("i32", "{a}.leading_zeros() as i32"),
    0x68: ("i32", "{a}.trailing_zeros() as i32"),
    0x69: ("i32", "{a}.count_ones() as i32"),
    0xA7: ("i32", "{a} as i32"),
    0xAD: ("i64", "{a} as u32 as i64"),
    0xFD0F: ("Lanes", "[{a} as u8;16]"),
    0xFD53: ("i32", "({a} != [0u8;16]) as i32"),
    0xFD64: ("i32", "bitmask({a})"),
}
VECTOR = {
    0xFD23: "lanes({a},{b},|x,y| x == y)",
    0xFD24: "lanes({a},{b},|x,y| x != y)",
    0xFD27: "lanes({a},{b},|x,y| x as i8 > y as i8)",
    0xFD2A: "lanes({a},{b},|x,y| x <= y)",
    0xFD2C: "lanes({a},{b},|x,y| x >= y)",
    0xFD4E: "map2({a},{b},|x,y| x & y)",
    0xFD50: "map2({a},{b},|x,y| x | y)",
    0xFD51: "map2({a},{b},|x,y| x ^ y)",
    0xFD71: "map2({a},{b},u8::wrapping_sub)",
}
ARITHMETIC = {
    0x6A: "{a}.wrapping_add({b})",
    0x6B: "{a}.wrapping_sub({b})",
    0x6C: "{a}.wrapping_mul({b})",
    0x6E: "({a} as u32).checked_div({b} as u32).ok_or(Trap::Invalid)? as i32",
    0x70: "({a} as u32).checked_rem({b} as u32).ok_or(Trap::Invalid)? as i32",
    0x71: "{a} & {b}",
    0x72: "{a} | {b}",
    0x73: "{a} ^ {b}",
    0x74: "{a}.wrapping_shl({b} as u32)",
    0x75: "{a}.wrapping_shr({b} as u32)",
    0x76: "({a} as {u}).wrapping_shr({b} as u32) as {t}",
    0x77: "{a}.rotate_left({b} as u32)",
}
COMPARISON = ("==", "!=", "<", "<", ">", ">", "<=", "<=", ">=", ">=")


def instructions(module, reader):
    while not reader.done():
        op = reader.byte()
        arg = None
        if op in (0xFC, 0xFD):
            op = (op << 8) | reader.leb()
        if op in (2, 3, 4):
            arg = module.block(reader)
        elif op in (0x0C, 0x0D, 0x10, 0x20, 0x21, 0x22, 0x23, 0x24):
            arg = reader.leb()
        elif op == 0x0E:
            arg = [reader.leb() for _ in range(reader.leb() + 1)]
        elif op == 0x11:
            arg = reader.leb()
            reader.expect(0)
        elif op == 0x1C:
            reader.vector()
        elif op in LOAD or op in STORE:
            reader.leb()
            arg = reader.leb()
        elif op in (0x3F, 0x40, 0xFC0A, 0xFC0B):
            reader.expect(0)
            if op == 0xFC0A:
                reader.expect(0)
        elif op in (0x41, 0x42):
            arg = reader.leb(signed=True)
        elif op == 0xFD0C:
            arg = list(reader.take(16))
        yield op, arg


def result(sig):
    return sig.results[0] if sig.results else "()"


@dataclass
class Label:
    kind: int
    index: int
    height: int
    sig: Signature


class Function:
    def __init__(self, module, index, body):
        self.module = module
        self.index = index
        self.reader = Reader(body)
        self.sig = module.signature(index)
        self.locals = list(self.sig.params)
        for _ in range(self.reader.leb()):
            count = self.reader.leb()
            self.locals.extend([TYPES[self.reader.byte()]] * count)
        self.stack = []
        self.slots = set()
        self.labels = [Label(0, 0, 0, Signature((), self.sig.results))]
        self.counter = 0
        self.lines = ["'b0:{"]

    def slot(self, depth, ty):
        self.slots.add((depth, ty))
        return f"s{depth}{SUFFIX[ty]}"

    def assign(self, ty, expr):
        target = self.slot(len(self.stack), ty)
        self.stack.append(ty)
        self.lines.append(f"{target}={expr};")

    def pop(self):
        ty = self.stack.pop()
        return self.slot(len(self.stack), ty)

    def branch(self, depth):
        label = self.labels[-1 - depth]
        repeat = label.kind == 3
        kept = label.sig.params if repeat else label.sig.results
        source = len(self.stack) - len(kept)
        if source < label.height:
            raise ValueError("Branch has too few operands")
        moves = ""
        if source != label.height:
            for i, ty in enumerate(kept):
                moves += f"{self.slot(label.height + i, ty)}={self.slot(source + i, ty)};"
        jump = "continue" if repeat else "break"
        return f"{moves}{jump} 'b{label.index};"

    def call(self, direct, index):
        if direct:
            sig = self.module.signature(index)
            callee = f"f{index}(m,depth+1"
        else:
            sig = self.module.types[index]
            if sig != Signature((), ()):
                raise ValueError("Unexpected indirect signature")
            callee = f"indirect(m,depth+1,{self.pop()}"
        args = [self.pop() for _ in sig.params][::-1]
        if direct and index < len(self.module.imports):
            name = self.module.imports[index]
            # No external JS lexers are registered.
            expr = f"m.{name}({','.join(args)})" if name.startswith("is_id_") else "0"
        else:
            expr = callee + "".join("," + a for a in args) + ")?"
        if sig.results:
            self.assign(result(sig), expr)
        else:
            self.lines.append(expr + ";")

    def control(self, op, arg):
        emit = self.lines.append
        if op == 0:
            emit("return Err(Trap::Invalid);")
        elif op == 1:
            pass
        elif op in (2, 3, 4):
            cond = self.pop() if op == 4 else None
            self.counter += 1
            label = Label(op, self.counter, len(self.stack) - len(arg.params), arg)
            self.labels.append(label)
            start = {2: "{", 3: "loop {m.tick()?;", 4: f"{{if {cond}!=0{{"}[op]
            emit(f"'b{label.index}:{start}")
        elif op == 5:
            label = self.labels[-1]
            self.stack[label.height:] = label.sig.params
            emit("}else{")
        elif op == 0x0B:
            label = self.labels.pop()
            self.stack[label.height:] = label.sig.results
            if label.kind == 3:
                emit(f"break 'b{label.index};")
            emit("}}" if label.kind == 4 else "}")
        elif op == 0x0C:
            emit(self.branch(arg))
        elif op == 0x0D:
            emit(f"if {self.pop()}!=0{{{self.branch(arg)}}}")
        elif op == 0x0E:
            emit(f"match {self.pop()} as u32{{")
            for i, depth in enumerate(arg):
                arm = "_" if i == len(arg) - 1 else i
                emit(f"{arm}=>{{{self.branch(depth)}}}")
            emit("}")
        elif op == 0x0F:
            emit(self.branch(len(self.labels) - 1))
        else:
            raise ValueError(f"Unsupported branch {op:#x}")

    def lower(self, op, arg):
        emit = self.lines.append
        if op < 0x10:
            self.control(op, arg)
        elif op in (0x10, 0x11):
            self.call(op == 0x10, arg)
        elif op == 0x1A:
            self.pop()
        elif op in (0x1B, 0x1C):
            cond = self.pop()
            ty = self.stack[-1]
            b, a = self.pop(), self.pop()
            self.assign(ty, f"if {cond}!=0{{{a}}}else{{{b}}}")
        elif op == 0x20:
            self.assign(self.locals[arg], f"l{arg}")
        elif op == 0x21:
            emit(f"l{arg}={self.pop()};")
        elif op == 0x22:
            emit(f"l{arg}={self.slot(len(self.stack) - 1, self.stack[-1])};")
        elif op == 0x23:
            self.assign(self.module.globals[arg][0], f"m.g{arg}")
        elif op == 0x24:
            emit(f"m.g{arg}={self.pop()};")
        elif op in LOAD:
            ty, expr = LOAD[op]
            self.assign(ty, expr.format(a=self.pop(), offset=arg))
        elif op in STORE:
            value = STORE[op].format(v=self.pop())
            emit(f"m.write({self.pop()},{arg},{value})?;")
        elif op in (0xFC0A, 0xFC0B):
            size, src, dest = self.pop(), self.pop(), self.pop()
            method = "copy" if op == 0xFC0A else "fill"
            emit(f"m.{method}({dest},{src},{size})?;")
        elif op == 0x3F:
            self.assign("i32", "(m.mem.len()/PAGE) as i32")
        elif op in (0x41, 0x42):
            ty = "i32" if op == 0x41 else "i64"
            self.assign(ty, f"{arg}{ty}")
        elif op == 0xFD0C:
            self.assign("Lanes", str(arg))
        elif op in UNARY:
            ty, expr = UNARY[op]
            self.assign(ty, expr.format(a=self.pop()))
        elif op in VECTOR:
            b, a = self.pop(), self.pop()
            self.assign("Lanes", VECTOR[op].format(a=a, b=b))
        elif 0x46 <= op <= 0x5A:
            i = op - (0x46 if op < 0x50 else 0x51)
            cast = "" if i == 1 or i % 2 == 0 else " as u" + self.stack[-1][1:]
            b, a = self.pop(), self.pop()
            self.assign("i32", f"(({a}{cast}){COMPARISON[i]}({b}{cast})) as i32")
        elif 0x6A <= op <= 0x89:
            ty = self.stack[-1]
            expr = ARITHMETIC[op if op < 0x7C else op - 0x12]
            b, a = self.pop(), self.pop()
            self.assign(ty, expr.format(a=a, b=b, t=ty, u="u" + ty[1:]))
        else:
            raise ValueError(f"Unsupported opcode {op:#x} in function {self.index}")

    def render(self, readonly=False):
        # Skip instructions with no fallthrough predecessor, still decoding the
        # block nesting so the next reachable else/end restores the stack.
        dead = None
        for op, arg in instructions(self.module, self.reader):
            if dead is not None:
                if op in (2, 3, 4):
                    dead += 1
                elif op in (5, 0x0B) and not dead:
                    dead = None
                elif op == 0x0B:
                    dead -= 1
                if dead is not None:
                    continue
            self.lower(op, arg)
            if op in (0, 0x0C, 0x0E, 0x0F):
                dead = 0
        if self.labels or tuple(self.stack) != self.sig.results:
            raise ValueError("Unbalanced control stack")
        value = self.pop() if self.sig.results else "()"
        params = "".join(f",mut l{i}:{t}" for i, t in enumerate(self.sig.params))
        receiver = "&Engine" if readonly else "&mut Engine"
        yield f"fn f{self.index}(m:{receiver},depth:u32{params})->Result<{result(self.sig)}>{{"
        yield "if depth>=MAX_DEPTH{return Err(Trap::Depth);}"
        if not readonly:
            yield "m.tick()?;"
        for i, ty in enumerate(self.locals):
            if i >= len(self.sig.params):
                yield f"let mut l{i}:{ty}={ZERO[ty]};"
        for depth, ty in sorted(self.slots):
            yield f"let mut {self.slot(depth, ty)}:{ty}={ZERO[ty]};"
        yield from self.lines
        yield f"Ok({value})}}"
