# rattle_datetime_serde

Use a named adapter for the ordinary text representation. Choose an epoch unit on an individual field when the consumer expects an integer.

```rattle
#![dialect(Rust)]

use rattle_datetime::Timestamp;
use rattle_datetime_serde::{AsTimestamp, timestamp};
use rattle_serde::{Describe, Result, Serde, Value, from_value, to_value};

#[derive(Debug, PartialEq, Serde, Describe)]
struct Reminder {
    starts: Timestamp,
    #[serde(with = timestamp::millisecond::optional)]
    notify_at: Option<Timestamp>,
}

fn main() -> Result<()> {
    let start = Timestamp::UNIX_EPOCH;
    let reminder = Reminder { starts: start, notify_at: Some(start) };
    let wire = to_value(&reminder)?;
    assert_eq!(from_value::<Reminder>(&wire)?, reminder);
    let Value::Object(fields) = wire else { unreachable!() };
    assert_eq!(fields["starts"], Value::String("1970-01-01T00:00:00Z".into()));
    assert_eq!(fields["notify_at"], Value::Number("0".into()));
    Ok(())
}
```

Add `//lib/datetime/serde:rattle_datetime_serde`, `//lib/datetime:rattle_datetime`, `//lib/serde:rattle_serde` and `@rattle//library/std` to `deps`. The [calendar library](../README.md) works independently. The adapter imports select `Serialize`, `Deserialize` and `Describe` together.

## Choose the text defaults

Import each named implementation beside the record or direct call that uses it. Include the named implementation even on an adapted field. Serde uses it to decide what to do with a missing member or whether to omit a value.

| Calendar type | Import from `rattle_datetime_serde` | Ordinary representation |
| --- | --- | --- |
| `Timestamp` | `AsTimestamp` | UTC instant |
| `ZonedDateTime` | `AsZonedDateTime` | Local time, offset and zone annotation |
| `civil::Date`, `civil::Time`, `civil::DateTime` | `AsDate`, `AsTime`, `AsDateTime` | Civil date, clock or both |
| `civil::ISOWeekDate` | `AsISOWeekDate` | ISO week date |
| `Span`, `SignedDuration` | `AsSpan`, `AsSignedDuration` | ISO duration |
| `tz::Offset`, `tz::TimeZone` | `AsOffset`, `AsTimeZone` | Offset or portable zone identifier |

## Keep the local clock and zone distinct

A schedule can recur at the same local time across daylight-saving changes. Keep a named zone alongside the local clock. A TOML writer emits the clock without quotes. JSON and YAML writers use the same spelling in a string.

```rattle
#![dialect(Rust)]

use rattle_datetime::{civil::Time, tz::TimeZone};
use rattle_datetime_serde::{AsTime, AsTimeZone, native};
use rattle_serde::{Result, Serde, Temporal, Value, from_value, to_value};

#[derive(Debug, PartialEq, Serde)]
struct Opening {
    #[serde(with = native::required)]
    at: Time,
    zone: TimeZone,
}

fn main() -> Result<()> {
    let wire = Value::Object([
        ("at".into(), Value::Datetime(Temporal::Time("09:30:00".into()))),
        ("zone".into(), Value::String("America/New_York".into())),
    ].into_iter().collect());
    let opening = from_value::<Opening>(&wire)?;
    assert_eq!(opening.at.hour(), 9);
    assert_eq!(opening.zone.iana_name(), Some("America/New_York"));
    assert_eq!(to_value(&opening)?, wire);
    Ok(())
}
```

## Choose field formats

Use `#[serde(with = path::required)]` for a value and `path::optional` for `Option<T>`. Each module supplies its wire type for schema generation.

| Path | Meaning |
| --- | --- |
| `native` | Exact calendar literal for a civil date, time, local date-time, timestamp or fixed-offset date-time. Use `native::list` for a vector. |
| `timestamp::second`, `timestamp::millisecond`, `timestamp::microsecond`, `timestamp::nanosecond` | Signed Unix units. Nanoseconds use `i128`. |
| `offset` | RFC 3339 offset in whole minutes, or `Z` for UTC |
| `tz` | Portable IANA name, fixed offset or POSIX rule |
| `unsigned_duration`, `unsigned_duration::friendly::compact` | ISO or compact text for `std::time::Duration`. Both read either spelling. |

For compact spans and signed durations use `#[serde(serialize_with = span::friendly::compact::required)]` or `duration::friendly::compact::required`. Both support `optional` too. The named readers already accept either spelling. See [duration examples](../examples/src/serde.rt) and the [TOML, JSON and YAML reminder](../examples/src/main.rt).

## Caveats / Unsupported

- A wildcard import does not select a named implementation. Use the explicit names above.
- Native literals require the matching calendar kind. Native dates need four-digit years. Instants need a known offset, at most nine fractional digits and no leap second. Keep `rattle_serde::Temporal` to preserve other spellings.
- `native` writes a `ZonedDateTime` with its offset only. Use `AsZonedDateTime` without a field override to retain its named zone. An anonymous zone with no portable identifier cannot be serialized on its own.
- Coarser epoch units truncate finer precision. A format may impose a narrower integer range.
- A missing or null optional member decodes to `None`. Writers omit `None` in records by default. Calling an optional adapter directly writes null.
