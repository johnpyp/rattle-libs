# rattle_datetime

Use a calendar day to keep tomorrow's appointment at noon. Use 24 hours to set a timer.

```rattle
#![dialect(Rust)]

use rattle_datetime::{Error, SignedDuration, ToSpan, ZonedDateTime};

fn main() -> Result<(), Error> {
    let start: ZonedDateTime =
        "2026-03-07T12:00-05:00[America/New_York]".parse()?;
    let tomorrow = start.checked_add(1.day())?;
    let timer = start.checked_add(24.hours())?;

    assert_eq!(tomorrow.hour(), 12);
    assert_eq!(timer.hour(), 13);
    assert_eq!(start.duration_until(&tomorrow), SignedDuration::from_hours(23));
    Ok(())
}
```

Add `//lib/datetime:rattle_datetime` and `@rattle//library/std` to your Bazel dependencies. The library runs in native Rattle. Its [Rust Jiff 1.1.1](https://github.com/BurntSushi/jiff/tree/1.1.1) reference is only needed for [parity checks](parity/README.md).

| Work with | Reach for |
| --- | --- |
| An instant on the Unix timeline | `Timestamp::now()`, `Timestamp::from_millisecond(ms)?` |
| A wall clock or calendar | `civil::date(2026, 3, 8).at(12, 0, 0, 0)` |
| A daylight-saving gap or fold | `zone.to_ambiguous_timestamp(local).unambiguous()?` |
| Calendar arithmetic and rounding | `1.month().days(2)`, `span.total((Unit::Hour, &start))?` |
| Elapsed time | `"1h 30m".parse::<SignedDuration>()?` or `fmt::parse_unsigned_duration("90m")?` for `std::time::Duration` |
| Strict Internet timestamps | `fmt::rfc3339::parse_timestamp(text)?` for an instant or `parse_zoned(text)?` to retain its offset |
| ISO 8601, RFC 9557 and RFC 2822 | `fmt::temporal::Pieces`, `fmt::rfc2822` |
| Custom text and locale rules | `start.strftime("%F %T %Z")`, `fmt::strtime::Config` |

The [time-zone guide](src/tz/README.md) covers system detection, the bundled IANA database, TZif files, POSIX rules and static zones.

## Sort events during a clock change

Two readings from New York both say 01:30 on 3 November 2024. The first arrived before the clocks went back. Keep the timestamp for sorting and use the zone for display.

```rattle
#![dialect(Rust)]

use rattle_datetime::{Error, fmt::rfc3339, tz::TimeZoneDatabase};

fn main() -> Result<(), Error> {
    let first = rfc3339::parse_timestamp("2024-11-03T01:30:00-04:00")?;
    let second = rfc3339::parse_timestamp("2024-11-03T01:30:00-05:00")?;
    assert!(first < second);
    assert_eq!(second.as_second() - first.as_second(), 3600);

    let ny = TimeZoneDatabase::bundled().get("America/New_York")?;
    assert_eq!(ny.to_datetime(first), ny.to_datetime(second));
    assert_eq!(ny.to_offset(first).seconds(), -14_400);
    assert_eq!(ny.to_offset(second).seconds(), -18_000);
    Ok(())
}
```

If an input contains only the local date and time, ask the zone for [both possible instants](src/tz/README.md). Decide explicitly which one to accept, or reject the input and request an offset.

## One record across formats

The [optional Serde package](serde/README.md) provides a named text implementation for each calendar type and duration. To write a native TOML literal and still exchange strings with JSON and YAML, choose a field adapter. This [tested record](examples/src/serde.rt) retains the visit’s local offset and stores the notification as an instant.

```rattle
#![dialect(Rust)]

use rattle_datetime::{Timestamp, ZonedDateTime, civil::Time};
use rattle_datetime_serde::{AsTime, AsTimestamp, AsZonedDateTime, native};
use rattle_serde::{Describe, Serde};

#[derive(Serde, Describe, Debug, PartialEq)]
struct Visit {
    #[serde(with = native::required)]
    start: ZonedDateTime,
    #[serde(with = native::list)]
    alarms: Vec<Time>,
    #[serde(with = native::optional)]
    sent: Option<Timestamp>,
}

fn main() {
    let text = "start = 2028-02-29 09:00+05:45\nalarms = [08:00]";
    let visit: Visit = rattle_toml::from_str(text).unwrap();
    let json = rattle_json::to_string(&visit).unwrap();
    let copy: Visit = rattle_json::from_str(&json).unwrap();
    let saved = rattle_toml::to_string(&copy).unwrap();
    assert!(saved.contains("start = 2028-02-29T09:00:00+05:45"));
    assert_eq!(copy, visit);
}
```

Add `//lib/datetime/serde:rattle_datetime_serde`, `//lib/serde:rattle_serde` and the relevant formats to your dependencies. The example uses `//lib/toml:rattle_toml` and `//lib/json:rattle_json`.

| Field type | Native representation |
| --- | --- |
| `civil::Date`, `civil::Time`, `civil::DateTime` | Date, clock time or local date and time, with no assumed zone |
| `Timestamp` | An instant, written in UTC with `Z` |
| `ZonedDateTime` | Date and time with its fixed offset. Use default text for a named time zone. |

Native literals must match the field’s kind. The `native` adapters also apply strict checks to strings. Keep [`rattle_serde::Temporal`](../serde/guide.md#choose-a-representation) for TOML literals with leap seconds, unknown offsets or fractions beyond nanoseconds. Native dates require four-digit years.

Use `rattle_datetime_serde::offset::required` for a standalone RFC 3339 offset string and `rattle_datetime_serde::timestamp::millisecond::required` for Unix milliseconds.

Run `bazelisk run //lib/datetime/examples:reminders` to read a [TOML schedule](examples/src/main.rt) and emit JSON and YAML. The [adapter tests](examples/src/serde.rt) cover native literals, custom printers, compact durations, optional times, unknown zones and exact 128-bit nanosecond values.

## Caveats / Unsupported

- **Platform.** This port targets hosted Rattle on Linux and requires `std`. Automatic zone discovery uses `TZ` and `/etc/localtime`. Windows registry, Android property and browser detection are unavailable. Use `TimeZoneDatabase::bundled()` for reproducible IANA 2026f rules.
- **Static zones.** `tz::get!` and `tz::include!` resolve on first use. A missing zone or invalid file triggers a panic at that point. The path form of `include!` reads a file at runtime. See [static zones](src/tz/README.md#static-zones) for embedding data.
- **Calendar and clock.** The range is Gregorian years −9999 through 9999. Unix timestamps omit leap seconds. When resolving a local time without an explicit offset, a repeated time selects the earlier instant and a missing time shifts forward. Call `zone.to_ambiguous_timestamp(local).unambiguous()?` to reject both.
- **Serde.** Native adapters take unquoted paths. Derived records omit `None` fields. Direct optional adapters emit null for `None`. Use `Presence<T>` when missing and null have different meanings.
- **Formatting.** Borrowed formats and `Pieces::parse` use `fmt::FormatBytes`. A custom `strtime` locale takes `&Config<Self>`. Rust's coercion to `&Config<dyn Custom>` is unavailable. `DefmtWrite` sends text fragments to a callback. Rust's binary `defmt` logger and `arbitrary` traits are unsupported.
- **Errors and interchange.** Exact diagnostics, debug output, hashes and private layouts can differ from Rust Jiff. Branch on `is_range()`, `is_invalid_parameter()` or `io_error()` and persist public text or epoch values.

Rattle proves [calendar conversion](calendar/README.md) in both directions over every supported day. It also checks the [clock and offset rules](disambiguation/README.md) used for gaps, folds and strict resolution. The [parity checks](parity/README.md) compare the hosted library with Jiff 1.1.1. Parsing, time-zone lookup and full API equivalence remain outside the proofs.

Adapted under the [MIT license](LICENSE-MIT).
