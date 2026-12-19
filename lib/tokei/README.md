# rattle_tokei

Count production and test lines separately, starting with an in-memory
Rattle source file.

```rattle
#![dialect(Rust)]
use rattle_tokei::{Config, LanguageType};

fn main() {
    let source = "fn main() {}\n#[test]\nfn check() {}\n";
    let stats = LanguageType::Rattle.parse_from_str(source, &Config::default());
    assert_eq!((stats.production(), stats.tests, stats.code), (1, 2, 3));
}
```

The catalog includes Rattle, AnTT and the 333 languages in
[Tokei 15](https://github.com/XAMPPRocky/tokei/tree/c14f744716272fadeb27a74443cdffa0af35f82f).
Add `//lib/tokei:rattle_tokei` and `@rattle//library/std` to `deps` and
set `cc_deps = []` on the executable. Try a full JSON report with
`bazelisk run //lib/tokei/examples:count -- "$PWD/lib"`.

## Count a project and check for read failures

Scan the current directory, skip generated trees and restrict the report
to Rattle. Treat read failures as a reason to reject incomplete totals
in a build check. For an interactive report, you can show the totals and
mark affected languages with `language.inaccurate`.

```rattle
#![dialect(Rust)]
use rattle_tokei::{Config, Diagnostic, LanguageType, Languages};

fn main() -> Result<(), String> {
    let config = Config {
        types: Some(vec![LanguageType::Rattle]),
        ..Config::default()
    };
    let mut report = Languages::new();
    let mut failures = Vec::new();
    report.get_statistics_with(&["."], &["**/generated/**"], &config, |event| {
        if let Diagnostic::ReadError(message) = event {
            failures.push(message);
        }
    })?;
    if !failures.is_empty() {
        return Err(failures.join("\n"))
    }
    let totals = report.summary_counts();
    println!("{} production, {} test", totals.production(), totals.tests);
    Ok(())
}
```

`Config::default()` uses built-in settings. `Config::from_config_files()`
overlays `tokei.toml` or `.tokeirc` from the configuration, home and working
directories. Repeated scans append to the same `Languages` collection.
For an independent count, start a new one. To process one owned file
report at a time, use `Config::for_each` and return `false` to stop early.

## Include code embedded in documentation

A Markdown report stores fenced code under `blobs`. Inspect the host and
embedded language separately, or call `summarise()` for a combined count.
This example saves the breakdown as JSON and reads it back.

```rattle
#![dialect(Rust)]
use rattle_tokei::{Config, Format, LanguageType, Languages, Report};

fn main() -> Result<(), String> {
    let fence = "\x60\x60\x60";
    let doc = format!("# Demo\n{fence}python\nprint(42)\n{fence}\n");
    let kind = LanguageType::Markdown;
    let stats = kind.parse_from_str(&doc, &Config::default());
    assert_eq!(stats.code, 0);
    assert_eq!(stats.blobs[&LanguageType::Python].code, 1);
    assert_eq!(stats.summarise().code, 1);

    let mut report = Languages::new();
    report.add_report(kind, Report { name: "guide.md".into(), stats });
    let saved = report.export(Format::Json)?;
    let restored = Languages::import(&saved)?;
    assert_eq!(restored, report);
    Ok(())
}
```

`Language::summary_counts` and `Languages::summary_counts` include nested
regions without cloning file reports. Export also supports YAML and
hexadecimal CBOR. Use `export_classic` for the original Tokei field set.

## Production and test code

`code` remains the total. `tests` counts its test subset, so
`production() + tests == code`. Comments and blanks remain separate.
Older reports have no split and import with `tests = 0`.

The walker recognizes test directories and file conventions such as
`tests/main.rt`, `store_test.go`, `test_api.py` and `app.spec.ts`. In mixed files
it tracks Rust and Rattle test attributes, JS and TS suite calls, Python test
definitions and several common test annotations. A string or byte slice has
no path, so only inline detection applies.

## Caveats / Unsupported

- Counting uses lexical rules. Unusual delimiters, conditional compilation and
  macro-generated code can differ from compiler results. Aliased helpers,
  custom test runners and mixed-purpose test directories can skew the split.
- Nested languages stop at depth 32. Tokei includes notebook cells in both the
  notebook counts and the language breakdown. Unsupported notebooks, including
  those with raw cells or string-valued cell sources, yield empty counts.
- Filename detection follows Tokei 15. Use `LanguageType::Smalltalk` for
  `.cs.st` and `.pck.st`, and `LanguageType::SpecmanE` for `.e` files that
  would otherwise match Phix.
- The walker reads one file at a time, skips hidden paths and directory
  symlinks by default, and honors `.gitignore` outside Git checkouts.
  Explicit paths can bypass ignores.

## Provenance

The language catalog and counting rules follow [Tokei 15.0.0](https://github.com/XAMPPRocky/tokei/releases/tag/v15.0.0)
under the [MIT license](LICENSE-MIT). The catalog generator adds Rattle
(`.rt`, including both dialects) and AnTT (`.antt`). Tokei and Python are
only used for maintainer checks.

```sh
bazelisk test //lib/tokei/...
python3 lib/tokei/tests/catalog.py --check "$UPSTREAM/languages.json"
bazelisk build //lib/tokei/examples:count
python3 lib/tokei/tests/compare.py bazel-bin/lib/tokei/examples/count "$TOKEI" "$UPSTREAM"
```

Set `UPSTREAM` to a checkout of the linked release and `TOKEI` to its executable
with JSON serialization. The checks compare the full report tree on upstream
fixtures and generated catalog cases with both doc-string policies.
