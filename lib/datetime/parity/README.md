# Checking Jiff compatibility

The runtime is native Rattle. The differential suite uses [Rust Jiff 1.1.1](https://github.com/BurntSushi/jiff/tree/eaac039b8afb99d2a774661e63bc4ffac53f27a4) as its reference and pins `jiff-tzdb` 1.0.0 for the bundled 2026f data.

```sh
bazelisk test //lib/datetime/...
bazelisk build //lib/datetime/parity:probe
python3 lib/datetime/parity/compare.py
python3 lib/datetime/parity/compare.py --offline --all-dates
```

The ordinary tests include a separate consumer which round-trips records through JSON, TOML and YAML. The [probe](src/main.rt) compiles the same program in both languages. [compare.py](compare.py) removes only the dialect marker before Rust compilation and compares program output one row at a time. Rebuild the probe after editing its sources. Use `--offline` once Cargo has cached the reference dependencies.

- Ordinary cases exercise all rounding modes, overflow boundaries, civil and zoned arithmetic, daylight-saving policies, text formats, epoch conversions and all 598 bundled zone names. For most rejected inputs the probe compares error categories. Error text is checked where examples assert it directly.
- `--all-dates` also checks all 7,304,484 supported dates from year −9999 through 9999. Each output row groups a month of Gregorian, ordinal, ISO week and weekday results. Both implementations independently assert the ISO week date round-trip.

## Diagnose a difference

If only dates around a month boundary disagree, rebuild `//lib/datetime/parity:probe` and run `compare.py --offline --all-dates` with the cached reference. It checks for all 239,988 monthly rows and displays the first 15 differing rows. An absent calendar section usually points to an older probe. For a mismatched day, reduce the case to [calendar conversion](../calendar/README.md) before adding times or offsets.

If a time-zone result differs, first reproduce it with [the bundled database](../src/tz/README.md) to rule out host data. Check which occurrence of a repeated hour the caller selected. The [offset tests](../disambiguation/README.md) isolate that choice from zone discovery and TZif parsing.

## Run upstream documentation examples

Supply a trusted checkout of the pinned release. [examples.py](examples.py) extracts the examples into isolated Rust and Rattle executables, runs their assertions and compares deterministic output. The source tree is read-only. Each run reports excluded examples with a reason.

```sh
python3 lib/datetime/parity/examples.py --upstream /path/to/jiff
python3 lib/datetime/parity/examples.py --upstream /path/to/jiff --offline civil fmt/temporal
python3 lib/datetime/parity/examples.py --upstream /path/to/jiff --list span
```

The pinned release has 1,193 runnable examples in this harness. Exclusions include non-code fences, `ignore` and `no_run` examples, external Rust dependencies, and a dynamically sized custom formatter. Equivalent [native Serde examples](../examples/src/serde.rt) and [static zone tests](src/tz.rt) exercise the port's own interfaces. These checks provide differential evidence. The hosted probe uses `proved = False`. Its calendar and offset dependencies use proved targets. Run `bazelisk test //lib/datetime/calendar/... //lib/datetime/disambiguation/...` to check the contracts and their mutation tests. The [calendar proof](../calendar/README.md) covers the entire civil range. The [offset proof](../disambiguation/README.md) treats candidate offsets as inputs, so the comparison against upstream still exercises transition lookup and parsing.

## Compile the public API

Build a rustdoc JSON inventory from the same trusted release with all Cargo features enabled. Use an installed Rust toolchain supporting the unstable JSON output option.

```sh
cd /path/to/jiff
RUSTC_BOOTSTRAP=1 cargo rustdoc -p jiff --all-features -- \
    -Z unstable-options --output-format json --cap-lints allow
cd /path/to/rattle-libs
python3 -B lib/datetime/parity/api.py /path/to/jiff/target/doc/jiff.json --negative-controls
```

[api.py](api.py) compiles both sides of every public function call with its expected result. It uses one concrete input per generic bound and static borrows, so broader lifetime and inference equivalence still depends on consumer tests.

| Generated check | Count |
| --- | ---: |
| Functions and methods | 730 |
| Trait methods | 27 |
| Structs, enums and traits | 95 |
| Enum variants, associated constants and public tuple fields | 90 |
| Explicit trait obligations, including 16 native Serde equivalents | 721 |
| Associated types checked in those obligations | 102 |
| `Send`, `Sync` and `Unpin` obligations | 276 |

The two negative controls deliberately reference a missing timestamp constructor and assign `bool` to the output of negating a signed duration. Both must fail for the expected reason. The checker excludes Rust's compiler-only `StructuralPartialEq`, external `arbitrary::Arbitrary` and `defmt::Format` implementations, blanket impls and compiler-specific auto traits.

## Caveats / Unsupported

- `FormatBytes<'a>` carries a borrowed Rust-dialect string or byte slice through `strftime` and `Pieces::parse`. Use a string literal, `&String`, `&[u8]`, byte literal or `&Vec<u8>`. Ordinary calls retain the same syntax.
- For localized `strtime::Custom` implementations, methods receive `&Config<Self>`. Configure a concrete locale with `Config::new().custom(locale)`. Rattle lacks Rust's coercion to `&Config<dyn Custom>`.
- The [optional Serde adapters](../serde/README.md) live in `rattle_datetime_serde`. The probe maps Jiff’s `fmt::serde` paths to this package and imports each named implementation explicitly. Field attributes use module paths without quotes. Empty optional fields in a record are omitted. An adapter called directly on `None` emits null. `TimeZone` also has a direct text adapter.
- `DefmtWrite(&mut emit)` streams UTF-8 fragments to a Rattle `FnMut(&str) + Send + Sync` callback. The receiver handles framing. There is no Rust `defmt` binary logger or `arbitrary` trait dependency.
- [Time-zone portability](../src/tz/README.md) covers Linux system discovery, bundled data, first-use static initialization and file-size limits. POSIX abbreviations containing digits keep their angle brackets so the resulting string remains parseable. This corrects a Jiff 1.1.1 round-trip edge case.
- Private layouts, informal diagnostic wording and hashing details may differ. Use the public conversions and serialized formats for interchange.
