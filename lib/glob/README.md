# rattle_glob

Compile a path pattern once and reuse it across a tree. `**/` matches
zero or more directories. `literal_separator(true)` keeps a single `*`
or `?` inside one path component.

```rattle
#![dialect(Rust)]
use rattle_glob::GlobBuilder;

fn main() {
    let source = GlobBuilder::new("src/**/*.{rt,rs}")
        .literal_separator(true)
        .build().unwrap();
    assert!(source.is_match("src/main.rt"));
    assert!(source.is_match("src/parser/tests.rs"));
    assert!(!source.is_match("src/image.png"));
}
```

Add `//lib/glob:rattle_glob` and `@rattle//library/std` to your target.
A match covers the entire path. By default `*` can cross `/` and a
leading dot is an ordinary character. Matching performs no file I/O.

## Assign a label with ordered rules

A file can belong to several categories. Use all matching indices for
a filter panel, or the last one to choose a single label. A prepared
`Candidate` lets these queries share path analysis.

```rattle
#![dialect(Rust)]
use rattle_glob::{Candidate, Glob, GlobSet};

fn main() {
    let labels = ["source", "test", "fixture"];
    let mut patterns = GlobSet::builder();
    for pattern in ["*.rt", "tests/**", "tests/fixtures/**"] {
        patterns.add(Glob::new(pattern).unwrap());
    }
    let rules = patterns.build().unwrap();
    let file = Candidate::new("tests/fixtures/sample.rt");
    assert_eq!(rules.matches_candidate(&file), [0, 1, 2]);
    let winner = rules.last_match_candidate(&file).unwrap();
    assert_eq!(labels[winner], "fixture");

    let enabled = [true, true, false];
    assert_eq!(rules.last_match_where(&file, |i| enabled[i]), Some(1));
}
```

The predicate can run in any order. Keep it free of side effects.

## Match raw filenames in a loop

Use `Candidate::from_bytes` for names that may contain invalid UTF-8.
Keep one `Scratch` and result vector per worker. `matches_with` clears
the previous hits before each call.

```rattle
#![dialect(Rust)]
use rattle_glob::{Candidate, Glob, GlobSet, Scratch};

fn main() {
    let patterns = GlobSet::new([
        Glob::new("**/report-*.txt").unwrap(),
        Glob::new("archive/**").unwrap(),
    ]).unwrap();
    let mut scratch = Scratch::new();
    let mut ids = Vec::new();
    for name in [b"archive/report-\xff.txt".as_slice(), b"README"] {
        patterns.matches_with(&Candidate::from_bytes(name), &mut ids, &mut scratch);
        println!("{ids:?}");
    }
}
```

This prints `[0, 1]` and then `[]`. See [the guide](guide.md) for escaping,
performance and compatibility. Load patterns from a configuration file
with [Serde](serde/README.md), or use [ignore](../ignore/README.md) to
traverse a directory.

## Caveats / Unsupported

- Paths use Unix `/` separators. Windows backslashes are never normalized.
- `?` and character classes each consume one byte, so `??` matches the two
  UTF-8 bytes of `é`. Case folding is ASCII-only.
- Brace nesting is limited to 100 levels. Deeper patterns return
  `ErrorKind::TooManyNestedAlternates`.

Adapted from [globset 0.4.22](https://github.com/BurntSushi/ripgrep/tree/16.0.0/crates/globset)
under the [MIT license](LICENSE-MIT).
