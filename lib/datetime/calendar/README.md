# Gregorian days

Use `//lib/datetime/calendar:rattle_datetime_calendar` for a checked conversion between a date and a signed count of days since 1970-01-01. The library uses Rattle core alone. It handles years −9999 through 9999, including year zero (1 BCE).

```rattle
#![dialect(Rust)]

use rattle_datetime_calendar::{days_in_month, epoch_day, from_epoch_day};

fn main() {
    assert_eq!(epoch_day(1970, 1, 1), Some(0));
    assert_eq!(from_epoch_day(-1), Some((1969, 12, 31)));
    assert!(epoch_day(1900, 2, 29).is_none());
    assert_eq!(days_in_month(0, 2), 29);

    let n = epoch_day(2000, 2, 29).unwrap();
    assert_eq!(from_epoch_day(n + 1), Some((2000, 3, 1)));
}
```

Every public function is a total `const fn`. Enable `const_eval = True` on consumers that use these calls in constants. Invalid dates and out-of-range day numbers return `None`.

## Add a return period to a date

For a deadline measured in calendar days, convert the start to a day number, add the interval, then convert back. Month ends and leap days take no special cases.

```rattle
#![dialect(Rust)]

use rattle_datetime_calendar::{epoch_day, from_epoch_day};

fn deadline(year: i16, month: i8, day: i8, days: i32) -> Option<(i16, i8, i8)> {
    let start = epoch_day(year, month, day)?;
    from_epoch_day(start.checked_add(days)?)
}

fn main() {
    assert_eq!(deadline(2024, 2, 15, 14), Some((2024, 2, 29)));
    assert_eq!(deadline(2023, 2, 15, 14), Some((2023, 3, 1)));
    assert_eq!(deadline(2023, 2, 29, 1), None);
    assert_eq!(deadline(9999, 12, 31, 1), None);
    assert_eq!(deadline(2024, 1, 1, i32::MAX), None);
}
```

This function rejects three failure cases with `None`. The start date can be invalid, the result can fall outside the supported calendar, or the integer addition can overflow. For a due time in a specific city, resolve the resulting date and clock time with the [zone database](../src/tz/README.md).

## What Rattle checks

[Date](../src/civil/calendar.rt) delegates validation, leap-year decisions, month lengths and both day conversions to [this implementation](src/lib.rt). Its return contracts use the same [predicates](specs/Lib.antt) as the [AnTT proofs](proofs/RoundTrip.antt).

| Claim | Proof |
| --- | --- |
| Every valid Gregorian date converts to a day and back to its original fields. | `valid_dates`, `civil_roundtrip` |
| Every integer from −4,371,587 through 2,932,896 converts to a valid date and back. | `epoch_bounds`, `epoch_roundtrip` |
| Distinct dates have distinct day numbers. Comparing day numbers gives calendar order. | `unique`, `chronological` |
| Advancing 400 years adds exactly 146,097 days whenever both dates fit. | `four_centuries` |
| The first day, last day and Unix epoch have their prescribed numbers. | `first_day`, `final_day`, `unix_epoch` |

The arithmetic starts years in March, placing February 29 at the end. Shifting by 25 complete Gregorian cycles makes divisions nonnegative even for BCE dates. The [interval proofs](proofs/Calendar.antt) locate each day in a unique year and month. The [checked example functions](src/tests.rt) compose the executable calls in both directions. [Their proofs](proofs/ForTests.antt) show that unwrapping succeeds and the assertions hold for arbitrary supported inputs.

## Caveats / Unsupported

- The proleptic Gregorian rules apply even before 1582. Historical calendar changes and Julian dates are unsupported.
- Only years −9999 through 9999 convert to day numbers. `is_leap_year` and `days_in_month` accept any `i16` year, and an invalid month gives zero days. Use `is_valid_date` to check the full date.
- A day number identifies a calendar date. To measure elapsed time between local day boundaries, resolve both dates in the intended time zone.
- Rattle proves the functions in [this crate](src/lib.rt) and their composition on supported inputs. The proof excludes Jiff’s hosted `Date` wrapper, date arithmetic, parsing, ISO weeks and time-zone resolution. Use `Date::new` for fallible construction in Jiff. `Date::constant` panics on invalid input.

## Run the checks

```sh
bazelisk test //lib/datetime/calendar:all
bazelisk build //lib/datetime/parity:probe
python3 lib/datetime/parity/compare.py --all-dates
```

The [mutation tests](mutations.sh) change seven implementation guards or expressions, then change the implementation and its specification together in three more trials. The month interval, leap-year length and Unix epoch proofs must reject those paired changes. The separate [differential suite](../parity/README.md) compares all 7,304,484 supported dates against Rust Jiff.
