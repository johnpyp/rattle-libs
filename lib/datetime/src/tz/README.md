# Time zones

Add `//lib/datetime:rattle_datetime` and `@rattle//library/std` to `deps`. The same API resolves local appointments and displays instants in a named zone.

Use `TimeZone::get` for local zoneinfo or `TimeZoneDatabase::bundled` for reproducible calculations. The bundled [Jiff 1.1.1](https://github.com/BurntSushi/jiff/tree/1.1.1/crates/jiff-tzdb) snapshot contains all 598 names from IANA 2026f. Aliases keep their own names.

```rattle
#![dialect(Rust)]

use rattle_datetime::{Error, civil::date, tz::TimeZoneDatabase};

fn main() -> Result<(), Error> {
    let ny = TimeZoneDatabase::bundled().get("US/Eastern")?;
    assert_eq!(ny.primary_iana_name(), Some("America/New_York"));

    let local = date(2024, 11, 3).at(1, 30, 0, 0);
    let fold = ny.to_ambiguous_timestamp(local);
    assert!(fold.unambiguous().is_err());
    assert_eq!(fold.later()?.as_second() - fold.earlier()?.as_second(), 3600);

    let change = ny.following(fold.earlier()?).next().unwrap();
    assert_eq!(change.abbreviation(), "EST");
    Ok(())
}
```

`compatible()` chooses the earlier instant in a fold and shifts forward over a gap. `TimeZone::to_timestamp` and `to_zoned_datetime` use this policy. The transition iterators exclude their initial instant.

## Flag missing appointments

When daylight saving begins in New York, 02:30 on 10 March 2024 never occurs. An appointment editor can ask for a new time. A scheduler that accepts an automatic adjustment can show the revised local time before saving.

```rattle
#![dialect(Rust)]

use rattle_datetime::{Error, civil::date, tz::TimeZoneDatabase};

fn main() -> Result<(), Error> {
    let ny = TimeZoneDatabase::bundled().get("America/New_York")?;
    let requested = date(2024, 3, 10).at(2, 30, 0, 0);
    let choice = ny.to_ambiguous_timestamp(requested);
    assert!(choice.unambiguous().is_err());
    let adjusted = ny.to_datetime(choice.compatible()?);
    assert_eq!(adjusted, date(2024, 3, 10).at(3, 30, 0, 0));
    Ok(())
}
```

## Sources and lifetime

- `from_env()` tries `TZDIR`, Unix zoneinfo directories, Android concatenated tzdata files, then the bundle. `from_dir` and `from_concatenated_path` select an explicit source.
- A cloned database shares cached entries. `reset()` refreshes the catalog. Previously returned zones remain unchanged. File-backed catalogs refresh after five minutes.

## Caveats / Unsupported

- **System discovery.** Linux uses `TZ` and Unix `/etc/localtime`. `TimeZone::system()` falls back to `Etc/Unknown` with zero offset if detection fails. Use `try_system()?` to surface failures or `try_system_with_tz_env` to supply a value. Windows registry, Android system properties and browser detection are unavailable. Android concatenated tzdata files can still be loaded explicitly.
- **Rule changes.** Host zoneinfo and the bundled snapshot can disagree. Pin a database when replaying dates. `reset()` does not rewrite previously resolved zones or instants.
- **File limits.** `TimeZone::tzif("Private", bytes)` accepts raw [TZif v1–v4](https://www.rfc-editor.org/rfc/rfc9636). File-backed zone reads and Android index reads are bounded to 10 MiB each. Unix timestamps ignore leap-second corrections.
- **POSIX printing.** `TimeZone::posix("EST5EDT,M3.2.0,M11.1.0")` handles recurring rules. This port preserves angle brackets around abbreviations containing digits, such as `<A1B>0`. Rust Jiff 1.1.1 can drop those brackets and emit a rule it cannot parse.

## Static zones

Pin a named zone for repeated use without relying on system files.

```rattle
#![dialect(Rust)]

use rattle_datetime::{Timestamp, tz::{self, TimeZone}};

static ZURICH: TimeZone = tz::get!("Europe/Zurich");

fn main() {
    assert_eq!(ZURICH.iana_name(), Some("Europe/Zurich"));
    assert_eq!(ZURICH.to_offset(Timestamp::UNIX_EPOCH).seconds(), 3600);
}
```

For custom rules, `tz::include!("/path/to/place.tzif", "Private")` reads a raw file at runtime. To bundle the rules with the program, pass Base64-encoded TZif data instead. This small synthetic TZif v1 file specifies UTC with no transitions.

```rattle
#![dialect(Rust)]

use rattle_datetime::{Timestamp, tz::{self, TimeZone}};

const DATA: &str = "VFppZgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAAAAQAAAAAAABVVEMA";
static LOCAL: TimeZone = tz::include!(data = DATA, "Private");

fn main() {
    assert_eq!(LOCAL.iana_name(), Some("Private"));
    assert_eq!(LOCAL.to_offset(Timestamp::UNIX_EPOCH).seconds(), 0);
}
```

Both macros initialize once on first use. An invalid static initializer panics on first access. Use the fallible constructors for dynamic inputs.

To embed a real private zone, encode its file before building.

```sh
python3 lib/datetime/src/tz/generate.py encode /path/to/place.tzif my_app/src/local.b64
```

Add the generated file to the Bazel target's `srcs`. Replace the inline `DATA` declaration with `const DATA: &str = include_str!("local.b64");` at the source site.

## Refreshing the bundle

Run `python3 lib/datetime/src/tz/generate.py bundle /path/to/jiff` against a pinned source checkout. This regenerates the index and deduplicated payloads from Jiff's TZDB and metadata under its [MIT license](../../LICENSE-MIT). Verify the new release and adjust the expected name count in `tests.rt`. The [parity probe](../../parity/src/tz.rt) compares names, coordinates, offsets and transitions against the same Rust release.
