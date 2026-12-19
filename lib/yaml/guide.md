# Working with YAML streams

[Quick start](README.md)

## Read documents and inspect syntax

```rattle
#![dialect(Rust)]
use rattle_yaml::{documents, from_documents, to_documents};

fn main() -> rattle_yaml::Result<()> {
    let input = "---\n- &origin Oslo\n- *origin\n--- [Paris]\n";
    let trips: Vec<Vec<String>> = from_documents(input)?;
    assert_eq!(trips[0], ["Oslo", "Oslo"]);

    let docs = documents(input)?;
    let first = &docs[0].root.sequence().unwrap()[0];
    assert_eq!(first.anchor.as_deref(), Some("origin"));
    assert_eq!(first.mark.line, 2);
    print!("{}", to_documents(&trips)?);
    Ok(())
}
```

`documents` returns a serialization tree for each document, retaining mapping order, scalar style, alias names and expanded tag URIs. A document marker alone denotes a null scalar. An empty stream contains zero documents. APIs for a single document require exactly one.

For dynamic inspection, `parse` returns an owned `rattle_serde::Value`. The loader treats scalar keys as their textual spellings and rejects duplicate spellings. Use the serialization tree for complex keys, custom tags and cyclic graphs. The tree does not retain comments or exact whitespace. Writing a typed value reconstructs its data and expands aliases.

## Scalar rules

The reader uses the [YAML 1.2 Core schema](https://yaml.org/spec/1.2.2/#103-core-schema). Quoted `"true"` stays text. Unquoted `true` is a boolean, `null` is null, `0o17` is fifteen and `10E2` is a float. Spellings such as `yes`, `on` and `2025-09-01` are strings. Keep dates and words that have a different meaning in legacy YAML readers quoted for interoperability. The emitter automatically quotes those strings.

Decimal values use exact text with normalized signs and leading zeros. Hexadecimal and octal integers must fit in `u128`. Explicit `!!str` and `!!int` override inference. The loader checks the scalar against its tag. `rattle_serde::Bytes` writes `!!binary` with Base64. `Temporal` writes a string. The Core schema has no distinct date or time type.

A `%YAML 1.x` directive never switches scalar typing to the 1.1 resolver. Unicode NEL, line separator and paragraph separator are content under [the 1.2 line-break rules](https://yaml.org/spec/1.2.2/#54-line-break-characters). Use double-quoted escapes to exchange these characters with older libraries. The writer emits those escapes for you.

## Defaults and merge keys

An alias uses the most recent earlier anchor in its own document. By default `<<` is a normal key. To opt into [merge semantics](https://yaml.org/type/merge.html), enable them explicitly.

```rattle
#![dialect(Rust)]
use rattle_yaml::{Emitter, Loader};
use std::collections::BTreeMap;

fn main() -> rattle_yaml::Result<()> {
    let input = "base: &base {a: 1, b: 2}\ncustom: {<<: *base, b: 9}\n";
    let rows: BTreeMap<String, BTreeMap<String, u32>> =
        Loader::new().merge_keys(true).from_str(input)?;
    assert_eq!(rows["custom"]["a"], 1);
    assert_eq!(rows["custom"]["b"], 9);
    print!("{}", Emitter::new().flow(true).to_string(&rows)?);
    Ok(())
}
```

Explicit fields always take precedence. When merging a sequence of maps, earlier maps win ties. Quote `"<<"` for a literal key in this mode.

## Payload enums

The default format uses strings for unit variants and a one-entry mapping for a payload variant. Select local tags to exchange payloads with [serde_yaml](https://docs.rs/serde_yaml/latest/serde_yaml/) and libraries that use that convention.

```rattle
#![dialect(Rust)]
use rattle_serde::Serde;
use rattle_yaml::{Emitter, Loader};

#[derive(Serde, Debug, PartialEq)]
enum Channel {
    Local,
    Topic(String),
}

fn main() -> rattle_yaml::Result<()> {
    let read = Loader::new().tagged_enums(true);
    let write = Emitter::new().tagged_enums(true);
    let item: Channel = read.from_str("!Topic weather")?;
    assert_eq!(write.to_string(&item)?, "!Topic weather\n");
    Ok(())
}
```

A scalar can carry one tag. Use the default mapping representation for a payload that is itself another tagged variant. Interpreting a local tag creates a mapping and never invokes arbitrary application code.

## Limits and errors

```rattle
#![dialect(Rust)]
use rattle_yaml::{Limits, Loader};
use std::collections::BTreeMap;

fn main() {
    let limits = Limits { max_bytes: 1024, max_aliases: 0, ..Limits::default() };
    let read = Loader::new().limits(limits);
    let error = read.from_str::<BTreeMap<String, Vec<u8>>>("ports: [80, 300]").unwrap_err();
    assert_eq!(error.pointer().as_deref(), Some("/ports/1"));
    assert_eq!(error.location.unwrap().column, 13);
}
```

`Error::location` is a source mark when available. Lines and UTF-8 byte columns start at one. Absolute UTF-8 byte offsets start at zero. For missing fields or errors inside expansions the mark points to the nearest existing node. Typed errors also provide a JSON Pointer path. Field names can appear in diagnostic paths.

By default a stream accepts 8 MiB of input or output, 524,288 lines, 256 documents, 131,072 nodes, 1,024 aliases and 16 MiB of expanded scalar and tag data. Nesting defaults to 64 and has a hard ceiling of 128. Configure `Limits` on either the loader or emitter. Expansion checks apply to each copy, including indirect aliases. Cyclic aliases are rejected during composition.

`from_reader` buffers at most the input limit plus one byte. Byte readers handle UTF-8, UTF-16 and UTF-32 using a byte order mark or the encoding pattern of an ASCII first character. Limits apply to both the source and decoded UTF-8. `to_writer` prepares the complete document in a bounded buffer before writing. A failed conversion leaves the sink untouched. An I/O failure can leave a partial write.

## Check the YAML Test Suite

The [corpus runner](corpus/src/main.rt) compares each valid stream with the official event tree. It checks syntax errors against the invalid input set. These fixtures cover parsing independently of Core resolution and typed application behavior.

```sh
checkout=$(mktemp -d)
git clone --branch data https://github.com/yaml/yaml-test-suite.git "$checkout/suite"
git -C "$checkout/suite" checkout --detach 6ad3d2c62885d82fc349026c136ef560838fdf3d
bazelisk run //lib/yaml/corpus:check -- "$checkout/suite"
```

At this revision the suite contains 308 valid and 94 invalid streams.
