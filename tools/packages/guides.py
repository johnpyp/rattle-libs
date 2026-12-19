"""Choose a downstream program from each exported library's guide."""

from dataclasses import dataclass
import re
import textwrap

from catalog import closure, libraries, public_libraries

FENCE = re.compile(r"^( {0,3})(?P<marker>`{3,}|~{3,})(?P<info>.*)")
ENTRY_POINT = re.compile(r"^[ \t]*(?:pub\s+)?fn\s+main\s*\(", re.M)


def code_blocks(text):
    """Read top-level Rust and Rattle fences, skipping fenced examples of Markdown."""
    lines = iter(text.splitlines(keepends=True))
    for line in lines:
        start = FENCE.match(line)
        if not start:
            continue
        indent, marker, info = start.groups()
        if marker.startswith("`") and "`" in info:
            continue
        language = info.split(maxsplit=1)
        keep = bool(language) and language[0] in ("rattle", "rust")
        body = []
        for line in lines:
            # A closing line may use more of the same marker. Embedded
            # Markdown in a string or a shorter fence stays in the program.
            end = FENCE.match(line)
            if end and end["marker"].startswith(marker) and not end["info"].strip():
                break
            if keep:
                leading = len(line) - len(line.lstrip(" "))
                body.append(line[min(leading, len(indent)):])
        if keep:
            yield "".join(body)


@dataclass
class Program:
    source: str
    imports: set[str]
    complete: bool


def programs(blocks, names):
    """Prefer a complete program over a helper or a few statements."""
    for source in sorted(blocks, key=lambda code: ENTRY_POINT.search(code) is None):
        used = set(re.findall(r"\b(\w+)::", source))
        used.update(re.findall(r"\buse\s+(\w+)\s+as\b", source))
        imports = {names[name] for name in used & names.keys()}
        if not imports:
            continue
        if ENTRY_POINT.search(source):
            # Compile exactly what a reader would copy into main.rt. Changing
            # the dialect can silently change comparison and ownership rules.
            yield Program(source, imports, True)
            continue
        body = source.strip()
        dialect = "#![dialect(Rust)]"
        if body.startswith("#![dialect("):
            dialect, _, body = body.partition("\n")
            body = body.lstrip()
        if re.search(r"^(?:pub )?fn ", body, re.M):
            body += "\n\nfn main() {}"
        else:
            body = "fn main() {\n" + textwrap.indent(body, "    ") + "\n}"
        yield Program(f"{dialect}\n\n{body}\n", imports, False)


def examples(module, targets):
    """Public crates need their own examples. Private packages may use a parent API."""
    public = public_libraries(targets)
    selected = closure(public, targets)
    public_packages = {label.split(":")[0] for label in public}
    names = {label.split(":")[1]: label for label, _ in libraries(selected)}
    direct, additional, issues = {}, {}, []
    for label in sorted(names.values()):
        package = label.split(":")[0]
        if package in public_packages and label not in public:
            continue
        readme = module / package[2:] / "README.md"
        if not readme.is_file():
            issues.append(f"{label} has no README.md")
            continue
        text = readme.read_text()
        if not re.search(r"^## Caveats / Unsupported[ \t]*$", text, re.M):
            issues.append(f"{label} lacks a Caveats / Unsupported section")
        options = list(programs(code_blocks(text), names))
        if label in public:
            options = [
                p for p in options if p.complete and label in p.imports and p.imports <= public
            ]
            if not options:
                issues.append(f"{label} needs a complete fn main() example importing the library")
                continue
            available = public_libraries(closure({label}, targets))
            program = next((p for p in options if p.imports <= available), None)
            if program:
                direct[label] = program
                continue
        elif not options:
            issues.append(f"{label} has no example importing the library")
            continue
        additional[label] = options[0]

    # Keep every complete program under test. A supplemental guide without
    # one can still demonstrate its API with a standalone helper or statements.
    checked = {p.source for p in (*direct.values(), *additional.values())}
    for path in sorted(module.rglob("*.md")):
        blocks = list(code_blocks(path.read_text()))
        if not blocks:
            continue
        name = path.relative_to(module).as_posix()
        options = [p for p in programs(blocks, names) if p.imports <= public]
        primary = path.name == "README.md" and (path.parent / "BUILD.bazel").exists()
        if not options and not primary:
            issues.append(f"{name} has no example using a public library")
        for i, program in enumerate(options, 1):
            if not program.complete and (primary or i > 1):
                continue
            if program.source not in checked:
                additional[f"{name}:{i}"] = program
                checked.add(program.source)
    return direct, additional, issues
