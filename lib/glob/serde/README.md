# rattle_glob_serde

Use an ordered array of pattern strings to construct a matcher. The named
implementation `AsGlobSet` preserves the original patterns and their order.
This example uses Serde's in-memory model.

```rattle
#![dialect(Rust)]

use rattle_glob::GlobSet;
use rattle_glob_serde::AsGlobSet;
use rattle_serde::{Result, from_value, to_value};

fn main() -> Result<()> {
    let patterns = to_value(&vec!["src/**", "*.rt", "docs/**"])?;
    let rules: GlobSet = from_value(&patterns)?;
    assert_eq!(rules.matches("src/main.rt"), vec![0, 1]);
    assert_eq!(to_value(&rules)?, patterns);
    Ok(())
}
```

Add `//lib/glob/serde:rattle_glob_serde`, `//lib/glob:rattle_glob`,
`//lib/serde:rattle_serde` and `@rattle//library/std` to `deps`.

## Load a JSON configuration

Add `//lib/json:rattle_json` for the remaining examples. Read a glob from a
pattern string and a glob set from an array of strings. Import the named
implementations alongside the record using them.

```rattle
#![dialect(Rust)]

use rattle_glob::{Glob, GlobSet};
use rattle_glob_serde::{AsGlob, AsGlobSet};
use rattle_serde::Serde;

#[derive(Serde)]
struct Search {
    include: GlobSet,
    exclude: Option<Glob>,
}

fn main() {
    let doc = r#"{"include":["src/**","*.rt"],"exclude":"vendor/**"}"#;
    let rules: Search = rattle_json::from_str(doc).unwrap();
    assert_eq!(rules.include.matches("src/lib.rt"), vec![0, 1]);
    assert_eq!(rattle_json::to_string(&rules).unwrap(), doc);
}
```

## Reject a bad edit without losing the active rules

Decode into a fresh value before swapping out a running configuration.
A malformed range in the second pattern yields a JSON Pointer you can
use to highlight that input in an editor.

```rattle
#![dialect(Rust)]
use rattle_glob::GlobSet;
use rattle_glob_serde::AsGlobSet;
use rattle_serde::Deserialize;

#[derive(Deserialize)]
struct Rules {
    include: GlobSet,
}

fn main() {
    let mut active: Rules = rattle_json::from_str(r#"{"include":["src/**"]}"#).unwrap();
    let edit = r#"{"include":["docs/**","[z-a]"]}"#;
    match rattle_json::from_str::<Rules>(edit) {
        Ok(next) => active = next,
        Err(error) => assert_eq!(error.pointer(), "/include/1"),
    }
    assert!(active.include.is_match("src/main.rt"));
    assert!(!active.include.is_match("docs/start.md"));
}
```

## Store custom matching options

The named implementations store only pattern strings. If a path component
boundary matters, put that choice in the document and compile the pattern
with [`GlobBuilder`](../README.md) after decoding.

```rattle
#![dialect(Rust)]
use rattle_glob::GlobBuilder;
use rattle_serde::Serde;

#[derive(Serde)]
struct Rule {
    pattern: String,
    literal_separator: bool,
}

fn main() {
    let doc = r#"{"pattern":"src/*.rt","literal_separator":true}"#;
    let rule: Rule = rattle_json::from_str(doc).unwrap();
    let matcher = GlobBuilder::new(&rule.pattern)
        .literal_separator(rule.literal_separator)
        .build().unwrap();
    assert!(matcher.is_match("src/main.rt"));
    assert!(!matcher.is_match("src/nested/main.rt"));
    assert_eq!(rattle_json::to_string(&rule).unwrap(), doc);
}
```

## Caveats / Unsupported

- The wire format preserves pattern text and array order. Decoding uses
  `Glob::new` defaults. Custom builder flags can change the result or make
  a previously valid pattern fail. Store the flags alongside the raw strings
  and rebuild explicitly when they matter.
- A set must be an array of strings. One invalid pattern fails the whole
  decode, with the failing index in the error path.
