# rattle_yaml

Read a configuration, change a typed field, then write a YAML document. The [Serde](../serde/README.md) declaration can also drive other formats.

```rattle
#![dialect(Rust)]

use rattle_serde::Serde;
use rattle_yaml::{from_str, to_string};

#[derive(Serde, Debug, PartialEq)]
struct Project {
    #[serde(rename = "name", alias = "title")]
    name: String,
    tags: Vec<String>,
    owner: Option<String>,
}

fn main() -> rattle_yaml::Result<()> {
    let input = "title: Observatory\ntags: [sky, stars]\n";
    let mut project: Project = from_str(input)?;
    project.owner = Some("Mira".into());
    let yaml = to_string(&project)?;
    assert_eq!(from_str::<Project>(&yaml)?, project);
    print!("{yaml}");
    Ok(())
}
```

```yaml
name: Observatory
tags:
  - sky
  - stars
owner: Mira
```

Add `//lib/yaml:rattle_yaml`, `//lib/serde:rattle_serde` and `@rattle//library/std` to the executable's Bazel `deps`. Choose `proved = False`. The parser and writer use Rattle, with [Base64](../encoding/README.md) support for `!!binary`.

| Task | Entry point |
| --- | --- |
| Decode one typed record | `from_str`, `from_slice`, `from_reader` |
| Exchange multiple documents | `from_documents`, `to_documents` |
| Write one record | `to_string`, `to_writer` |
| Inspect dynamic values | `parse`, `parse_all` |
| Keep tags, aliases, complex keys and source marks | `documents` |
| Configure limits or compatibility | `Loader`, `Emitter` |

The [guide](guide.md) covers quoted strings, YAML Core typing, anchor expansion, optional merge keys, tagged enums and diagnostics. Run `bazelisk test //lib/yaml/...` to check the public API.

## Share defaults between jobs

Two workers need the same queue settings but different concurrency. Enable merge keys on this loader and use an explicit field to override the inherited value. A quoted numeric label stays a string.

```rattle
#![dialect(Rust)]

use rattle_serde::Deserialize;
use rattle_yaml::{Loader, Result};

#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct Worker {
    queue: String,
    parallel: u8,
}

#[derive(Deserialize)]
struct Config {
    preview: Worker,
    production: Worker,
}

fn main() -> Result<()> {
    let input = r#"
defaults: &base
  queue: "007"
  parallel: 2
preview: *base
production:
  <<: *base
  parallel: 8
"#;
    let config: Config = Loader::new().merge_keys(true).from_str(input)?;
    assert_eq!(config.preview.parallel, 2);
    assert_eq!(config.production.queue, "007");
    assert_eq!(config.production.parallel, 8);
    Ok(())
}
```

The top-level record intentionally ignores `defaults` once the anchor is resolved. The worker record rejects typos in the settings it consumes. If you need the original aliases or source locations for an editor, use `documents` before decoding.

## Caveats / Unsupported

- YAML 1.2 Core treats `yes` and dates as strings, even with a `%YAML 1.1` directive. Enable `Loader::new().merge_keys(true)` for `<<` defaults.
- `parse` and typed decoding require unique scalar keys and reject cyclic aliases. Use `documents` to inspect complex keys or custom tags.
- Rewriting values expands aliases and discards comments and original formatting.
- `from_reader` and `to_writer` buffer the entire input or output. The default [limits](guide.md#limits-and-errors) allow 8 MiB per stream and 64 nesting levels. Nesting cannot exceed 128 levels.
