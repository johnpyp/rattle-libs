# Resolving local time

This is the proved code behind Jiff’s `AmbiguousTimestamp::disambiguate`, `Offset::to_timestamp` and `Offset::to_datetime`. It also supplies the start key and classifies the candidate transition selected from a TZif table.

```rattle
#![dialect(Rust)]

use rattle_datetime_disambiguation::{Disambiguation::*, resolve};

fn main() {
    // A clock jumps from UTC−10 to UTC+14, skipping an entire date.
    // Ask for 17 ns past local midnight on epoch day zero.
    let west = -36_000;
    let east = 50_400;
    assert!(resolve(0, 17, west, east, Reject).is_none());
    assert_eq!(resolve(0, 17, west, east, Earlier), Some((east, -50_399_999_999_983)));
    assert_eq!(resolve(0, 17, west, east, Compatible), Some((west, 36_000_000_000_017)));
}
```

Each result carries the selected offset in seconds and the UTC instant in nanoseconds. Equal offsets denote an ordinary time. A forward jump creates a gap and a backward jump creates a fold. The [executable functions](src/lib.rt) have total contracts over the entire integer input domains. They widen values before arithmetic.

## Pick an occurrence of a repeated hour

Use `//lib/datetime/disambiguation:rattle_datetime_disambiguation` when you already have the two applicable offsets in seconds. If you have a city and a date instead, start with [the zone database](../src/tz/README.md).

In this example a clock moves from UTC−04 to UTC−05. A local 01:30 occurs twice. The civil day is zero to keep the resulting Unix seconds easy to inspect.

```rattle
#![dialect(Rust)]

use rattle_datetime_disambiguation::{Disambiguation::*, resolve};

fn main() {
    let clock = 5_400_000_000_000i64;
    let before = -14_400;
    let after = -18_000;
    let first = resolve(0, clock, before, after, Earlier).unwrap();
    let second = resolve(0, clock, before, after, Later).unwrap();
    assert_eq!(first, (before, 19_800_000_000_000));
    assert_eq!(second.1 - first.1, 3_600_000_000_000);
    assert_eq!(resolve(0, clock, before, after, Compatible), Some(first));
    assert_eq!(resolve(0, clock, before, after, Reject), None);
}
```

Only supply unequal offsets for a clock time inside the affected interval. A transition elsewhere on that date does not make every appointment ambiguous. Use equal offsets elsewhere.

## What Rattle checks

| Claim | Proof |
| --- | --- |
| Strict resolution rejects exactly unequal offsets. Earlier and later are ordered, with the precise jump in nanoseconds between them. Compatible agrees with Later in a gap and Earlier in a fold. | [Resolution](proofs/Resolution.antt) |
| Projecting and displaying with the same offset recovers the original wall time, including negative fractional seconds. | [Round trip](proofs/Resolution.antt) |
| Reserving the largest allowed offset at both ends of a civil range keeps every permitted timestamp displayable with every permitted offset. | [Protected range](proofs/Resolution.antt) |
| Across one UTC transition, the gap has no matching instant. Earlier and Later move the clock by exactly one jump in opposite directions. A fold has exactly two matching instants, one on each side of the transition. | [Transition](proofs/Transition.antt) |
| For any finite sequence of strict calls, the successful projections are exactly the unambiguous calls in their original order, with no added, dropped or substituted instant. | [History](proofs/History.antt) |

The [contracts](specs/Lib.antt) specify the offset choice and exact arithmetic. The transition window includes its lower endpoint and excludes its upper endpoint.

## Caveats / Unsupported

- The transition proof models one offset change. It does not cover overlapping discontinuities from several changes. The history proof covers any number of separate calls.
- The caller supplies the local day, nanosecond clock and candidate offsets. The proofs leave TZif parsing, transition lookup, recurring POSIX rules and calendar field validation to the hosted adapter.
- `resolve` returns `None` only for policy rejection. A projected instant can still exceed Jiff’s public timestamp range. The adapter checks that range separately and returns an error.
- Calculations use Unix time, whole-second UTC offsets and 86,400-second civil days. Leap seconds are unsupported.

## Reproduce

```sh
bazelisk test //lib/datetime/disambiguation:all //lib/datetime:rattle_datetime_test
```

The [mutation test](mutations.sh) checks the original first, then changes private copies. It verifies the expected checker diagnostic for each broken decision. Six variants also weaken their local contracts, so an independent theorem must catch the error. One of them preserves strict rejection while silently replacing every accepted offset with UTC.
