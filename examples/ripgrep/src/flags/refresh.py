"""Refresh checked-in flag data from a local ripgrep 16.0.0 source tree.

Run python3 refresh.py /path/to/ripgrep. No Rust build, reference binary
or network is needed. The Rattle parser and formatters share this table.
Adapted under the MIT license in ../../LICENSE-MIT.
"""

import argparse
import ast
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parent
VERSION = "16.0.0"


def quote(value):
    return json.dumps(value, ensure_ascii=False)


def constant(body):
    if body.startswith("r#"):
        return body[3:-2]
    if body.startswith('r"'):
        return body[2:-1]
    return ast.literal_eval(body)


def quoted(body):
    return re.findall(r'"([^"]*)"', body)


# Keep the CLI, completion tables and manual in sync with the native engines.
ENGINE = r"""Select one engine for every pattern in this search. The last of
\flag{engine}, \flag{bounded} and \flag{auto-hybrid-regex} takes precedence.
.sp
\fBdefault\fP uses the linear-time engine. It handles most searches.
.sp
\fBbounded\fP enables lookaround and backreferences with limits on work,
nesting and memory. This is the same as \flag{bounded}.
.sp
\fBauto\fP tries the default engine first and retries unsupported syntax
with the bounded engine. Runtime errors and compiled-size limits do not
trigger a retry."""

BOUNDED = r"""Use the native bounded regex engine for lookaround and backreferences.
For example, \fBrg \-P '(?<=id=)[0-9]+'\fP matches digits after an id prefix.
.sp
Use \fB\-\-engine=auto\fP to try the default engine first. Unsupported
constructs such as recursion produce an error. See \flag{regex-work-limit}
for the work budget and \flag{no-unicode} for byte-oriented matching."""

WORK = r"""Set the maximum work for one bounded search for the next match. The
default is 100,000,000 steps. The engine charges steps for candidate starts,
instructions, byte comparisons and capture or backtracking bookkeeping.
.sp
This count starts over for each search, including subsequent matches on
the same line. Independent candidate, depth and memory limits still apply.
Exhaustion reports an error. This flag does not select an engine."""

MAN_INTRO = r"""The default Rattle regex engine uses finite automata. Use
\fB\-P/\-\-bounded\fP for lookaround and backreferences, or
\fB\-\-engine=auto\fP to try the default engine first."""

MAN_SYNTAX = r"""Both native Rattle engines support Unicode classes, captures and inline
flags. Matches are reported at byte offsets. Use \fB\-\-no\-unicode\fP
for byte-oriented matching.
.sp
The default engine provides linear-time search. With \fB\-P\fP you can
also use assertions such as \fB(?<=id=)[0-9]+\fP and references such as
\fB(\\w+) \\1\fP. This engine limits search work, depth and memory.
Unsupported syntax and exhausted budgets are errors. See
\fB\-\-engine\fP and \fB\-\-regex\-work\-limit\fP."""


def native_template(name, source, upstream_engine):
    if name.endswith(".help"):
        return (source.replace("Project home page:", "Upstream ripgrep:")
                .replace("Andrew Gallant <", "Based on ripgrep by Andrew Gallant <"))
    if name == "template.rg.1":
        start = source.index("ripgrep's default regex engine")
        end = source.index("\n.sp\nripgrep supports configuration", start)
        source = source[:start] + MAN_INTRO + source[end:]
        start = source.index("\n", source.index(".SH REGEX SYNTAX")) + 1
        end = source.index("\n.\n.\n.SH POSITIONAL ARGUMENTS", start)
        source = source[:start] + MAN_SYNTAX + source[end:]
        start = source.index(".SH HOMEPAGE")
        end = source.index(".SH AUTHORS", start)
        return (source[:start] + ".SH UPSTREAM\nhttps://github.com/BurntSushi/ripgrep\n.\n"
                + source[end:].replace("Andrew Gallant <", "Based on ripgrep by Andrew Gallant <"))
    if name != "rg.zsh":
        return source
    start = source.index(f"    + '({upstream_engine})'")
    end = source.index("    + '(pre)'", start)
    source = source[:start] + """    + '(bounded)'
    {-P,--bounded}'[use bounded lookaround and backreferences]'
    $no'--no-bounded[restore the default regex engine]'

""" + source[end:]
    source = re.sub(rf"^.*--{upstream_engine}-version.*\n", "", source, flags=re.M)
    source = source.replace(f" --{upstream_engine}-unicode,", "").replace("[imnpru]", "[imnru]")
    source = source.replace(f"dynamically use {upstream_engine.upper()}", "use the bounded engine")
    source = source.replace(upstream_engine, "bounded")
    start = source.index("    '--regex-size-limit=")
    return (source[:start]
            + """    '--regex-work-limit=[limit steps per bounded search]: :_numbers -l0 "max steps"'
"""
            + source[start:])


def extract(source):
    manifest = (source / "Cargo.toml").read_text()
    if not re.search(rf'^version = "{re.escape(VERSION)}"', manifest, re.M):
        raise ValueError(f"Expected ripgrep {VERSION} in {source}")
    flags = source / "crates/core/flags"
    definitions = (flags / "defs.rs").read_text()
    order = re.findall(r"^    &(\w+),", definitions, re.M)
    impls = dict(re.findall(r"^impl Flag for (\w+) \{(.*?)^\}$", definitions, re.M | re.S))
    assert len(impls) == len(order) == 108 and set(order) == set(impls)
    aliases = (source / "crates/printer/src/hyperlink/aliases.rs").read_text()
    links = re.findall(r'alias\(\s*(?:(\d+),\s*)?"([^"]+)",\s*"([^"]+)"', aliases)
    assert len(links) == 12
    link_names = [name for _, name, _ in sorted(links, key=lambda x: int(x[0] or 32767))]
    yield "assets/hyperlinks.zsh", "".join(f'    {name}:"{doc}"\n' for _, name, doc in links)

    # The upstream -P flag selects an external engine. Replace the entire
    # family, including its version and Unicode aliases, at import time.
    declarations = {}
    for key in order:
        fields = re.findall(r"^    fn (\w+)\(.*?\{\n(.*?)\n    \}", impls[key], re.S | re.M)
        declarations[key] = {field: value.strip() for field, value in fields}
    engine_key, = (k for k, f in declarations.items() if f.get("name_short") == "Some(b'P')")
    upstream_engine = constant(declarations[engine_key]["name_long"])
    # Place the replacement next to the other B flags in generated help.
    order.remove(engine_key)
    order.insert(order.index("ByteOffset"), engine_key)
    records, docs, ids = [], [], []
    for key in order:
        fields = declarations[key]
        name = constant(fields["name_long"])
        if name in {f"{upstream_engine}-version", f"no-{upstream_engine}-unicode"}:
            continue
        short = fields.get("name_short", "None").replace("Some(b'", "Some('")
        negate = fields.get("name_negated", "None")
        variable = fields.get("doc_variable", "None")
        assert (fields["is_switch"] == "true") == (variable == "None"), name
        category = fields["doc_category"].split("::")[1]
        category = re.sub(r"([a-z])([A-Z])", r"\1-\2", category).lower()
        kind = fields.get("completion_type", "CompletionType::Other").split("::")[1]
        choices = quoted(fields.get("doc_choices", ""))
        aliases = quoted(fields.get("aliases", ""))
        alias = f"Some({quote(aliases[0])})" if aliases else "None"
        assert len(aliases) <= 1
        about = constant(fields["doc_short"])
        if key == "HyperlinkFormat":
            choices = link_names
            before, after = re.findall(r'r#"(.*?)"#', fields["doc_long"], re.S)
            doc = before + ", ".join(r"\fB" + name + r"\fP" for name in link_names) + "." + after
        else:
            doc = constant(fields["doc_long"])
        if name == upstream_engine:
            key, name, negate = "Bounded", "bounded", 'Some("no-bounded")'
            about, doc = "Enable bounded lookaround and backreferences.", BOUNDED
        elif key == "Engine":
            choices = ["default", "bounded", "auto"]
            about, doc = "Choose default, bounded or auto.", ENGINE
        elif key == "AutoHybridRegex":
            about = "(DEPRECATED) Enable automatic engine selection."
            doc = r"Deprecated. Use \fB\-\-engine=auto\fP instead."
        elif key == "NoUnicode":
            doc = re.sub(r" \(Although the\nspecific set of classes.*?to it\.\)", "", doc, flags=re.S)
        assert "\n\n" not in doc.strip(), key
        ids.append(key)
        docs.append(doc.strip())
        records.append(
            f'    Flag {{ id: Id::{key}, long: {quote(name)}, short: {short},\n'
            f'        alias: {alias}, negated: {negate}, variable: {variable},\n'
            f'        category: {quote(category)}, hint: Hint::{kind}, choices: {quote(" ".join(choices))},\n'
            f'        help: {quote(about)} }},\n'
        )

        if key == "RegexSizeLimit":
            ids.append("RegexWorkLimit")
            docs.append(WORK)
            records.append(
                '    Flag { id: Id::RegexWorkLimit, long: "regex-work-limit", short: None,\n'
                '        alias: None, negated: None, variable: Some("NUM"),\n'
                '        category: "search", hint: Hint::Other, choices: "",\n'
                '        help: "Limit steps per bounded regex search." },\n'
            )

    yield "definitions.rt", (
        '#![dialect(Rust)]\n\n'
        f'//! Generated by refresh.py from ripgrep {VERSION}, crates/core/flags/defs.rs.\n'
        '//! Copyright (c) 2015 Andrew Gallant. See ../../LICENSE-MIT.\n\n'
        'use super::{Flag, Hint};\n\n'
        '#[derive(Debug, Clone, Copy, PartialEq, Eq)]\npub(super) enum Id {\n'
        + "".join(f"    {key},\n" for key in ids)
        + '}\n\npub(super) const FLAGS: &[Flag] = &[\n'
        + "".join(records) + '];\n'
    )
    yield "assets/descriptions.roff", "\n\n".join(docs) + "\n"
    for directory, names in [
        ("doc", ["template.short.help", "template.long.help", "template.rg.1"]),
        ("complete", ["rg.zsh", "encodings.sh", "prelude.fish"]),
    ]:
        for name in names:
            yield f"assets/{name}", native_template(name, (flags / directory / name).read_text(), upstream_engine)
    for language, key, name in [
        ("bash", "TEMPLATE_FULL", "template.bash"),
        ("bash", "TEMPLATE_CASE", "case.bash"),
        ("bash", "TEMPLATE_CASE_CHOICES", "choice.bash"),
        ("powershell", "TEMPLATE", "template.ps1"),
        ("nushell", "PRELUDE", "prelude.nu"),
    ]:
        src = (flags / "complete" / (language + ".rs")).read_text()
        parts = src.split(f"const {key}: &'static str = \"", 1)
        template = parts[1].split('";\n', 1)[0]
        yield f"assets/{name}", ast.literal_eval('"""' + template + '"""')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help=f"Path to ripgrep {VERSION}")
    parser.add_argument("--check", action="store_true", help="Report stale definitions without rewriting them")
    args = parser.parse_args()
    outputs = dict(extract(args.source))
    for name, contents in outputs.items():
        destination = ROOT / name
        data = contents.encode("utf-8")
        if destination.exists() and destination.read_bytes() == data:
            continue
        if args.check:
            raise SystemExit(f"Generated file {name} is stale. Run refresh.py again.")
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.write_bytes(data)


if __name__ == "__main__":
    main()
