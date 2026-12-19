# rattle_serde_selection

Select one spelling of a field before decoding it. The scan borrows names and values, keeps one candidate and stops at the second hit. An explicit null counts as a hit.

```rattle
#![dialect(Rust)]

use rattle_serde_selection::select;

fn main() {
    let names = ["title", "name", "label"];
    let one = |key: &str| if key == "name" { Some("Atlas") } else { None };
    assert!(select(&names, &one) == Ok(Some(("name", "Atlas"))));

    let two = |key: &str| if key == "title" { None } else { Some("Atlas") };
    assert!(select(&names, &two) == Err(())); // Even equal values conflict.
}
```

[Serde's ordinary and custom field readers](../src/derive.rt) both use [`read`](src/read.rt). Pass it a canonical name followed by aliases, a lookup function, a missing-field hook and a value decoder. Missing and duplicate errors carry the canonical name. A decoder error carries the spelling supplied by the input.

## Report a bad value under its original name

Suppose two import sources use `capacity` and `seats`. Apply a default only if neither is present. A negative count under `seats` should direct the user to that spelling. A row supplying both fields should report a conflict under `capacity`.

```rattle
#![dialect(Rust)]

use rattle_serde_selection::{FieldError, read};

fn main() {
    let names = ["capacity", "seats"];
    let missing = || Ok(20u16);
    let convert = |count: i32| u16::try_from(count).map_err(|_| "out of range");

    let absent = |_: &str| None::<i32>;
    assert!(matches!(read(&names, &absent, missing, convert), Ok(20)));

    let imported = |key: &str| if key == "seats" { Some(-1) } else { None };
    assert!(matches!(read(&names, &imported, missing, convert),
        Err(FieldError::Invalid("seats", "out of range"))));

    let duplicate = |_: &str| Some(10);
    assert!(matches!(read(&names, &duplicate, missing, convert),
        Err(FieldError::Duplicate("capacity"))));
}
```

Add `//lib/serde/selection:rattle_serde_selection` and `@rattle//library/std` to a consumer. For ordinary record decoding, [Serde’s `alias` attribute](../README.md#move-a-project-between-formats) already handles this lookup.

## What Rattle proves

The `#[total]` contracts on [`select`](src/lib.rt), [`read`](src/read.rt) and [`Presence`](src/presence.rt) use [these relations](specs/Lib.antt). The [loop invariant](proofs/Invariants.antt) and [implementation proofs](proofs/Lib.antt) connect those relations to the actual loop and callback results.

- [`exact` and `complete`](proofs/Unique.antt) cover arbitrary finite name lists and fixed lookups. The early exit agrees with collecting all hits. Zero hits yield absence, one yields its exact key and payload, and two or more yield a conflict.
- [`no_overwrite` and `permutation`](proofs/Unique.antt) show that appending aliases can only preserve an existing hit or turn it into a conflict. A conflict stays a conflict. Any permutation gives the same selection.
- [`order_independent`](proofs/Dispatch.antt) preserves the decoded result or error, including its key, when aliases move and the canonical name stays first. Callbacks must give the same results on the same inputs.
- [`record_roundtrip`](proofs/Fields.antt) recovers `Missing`, `Null` or the exact `Value(t)` at the record layer. This requires a writer that emits only the canonical spelling, a format that distinguishes all three states and a payload decoder that preserves `t`.

```sh
bazelisk test //lib/serde/selection:all //lib/serde:rattle_serde_test
```

[Mutation tests](mutations.sh) change the checked source in isolated copies. They also change code and contracts together to make the first spelling win, attach an error to the wrong key, or silently omit a null. The independent theorems reject all three changes.

## Caveats / Unsupported

- Keys and lookup results must be `Copy`. Borrow owned data as `&str` and `&Node`. Pass each spelling once. A repeated name that resolves twice counts as a conflict.
- With no names, `select` returns `Ok(None)` and `read` fails with `FieldError::Unnamed`. Keep the canonical name first when reordering aliases so missing and duplicate errors retain their key.
- The proof starts at lookup. Parsing, map construction, generated names and formatting error paths are outside its scope. Check repeated wire keys before a parser discards one.
- Order independence requires a stable input and deterministic callbacks. The proof covers their returned values. It makes no guarantees about callback side effects or format-specific codecs. A payload that encodes as null, such as `Presence::Value(None)`, can read back as `Presence::Null`.
