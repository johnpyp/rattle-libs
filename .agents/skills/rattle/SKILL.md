---
name: rattle
description: Rattle language reference for .rt code. Examples of named impls, multi-trait dyn, path-sensitive borrowing, linear values, async cancellation, contracts and the two dialects.
license: Apache-2.0
---

# Rattle library development

Adapted from Anthropic’s Rattle skill. These are options to reach for when a Rust idiom feels awkward. The short excerpts use the types and helpers from their linked sources.

## One type, several representations

A named impl lets another crate define how to serialize a UUID without wrapping it. In this module the ordinary Serde call produces compact text.

```rattle
#![dialect(Rust)]

use rattle_serde::{Value, to_value};
use rattle_uuid::Uuid;
use rattle_uuid_serde::AsCompact;

fn main() -> rattle_serde::Result<()> {
    let id = Uuid::MAX;
    assert_eq!(to_value(&id)?, Value::String(id.compact()));
    Ok(())
}
```

[The adapter](../../../lib/uuid/serde/src/lib.rt) defines named impls even though the Serde traits and `Uuid` both come from other crates. [The tests](../../../lib/uuid/serde/src/tests.rt) select `AsUuid`, `AsCompact` or `AsBytes` in different modules. A private, explicit `use` selects the impl locally. A glob or re-export leaves the default in place. An ordinary unnamed impl still has to satisfy the orphan rule. The upstream examples in `.rattle/rattle/tests/programs/orders/README.md` also show explicit selection such as `max::<ByX>(a, b)`.

## A few ways to simplify Rust-shaped code

### Combine traits on a stream

```rattle
use std::io::{self, Read, Write};

fn echo_nonce(stream: &mut (dyn Read + Write)) -> io::Result<()> {
    let mut nonce = [0; 16];
    stream.read_exact(&mut nonce)?;
    stream.write_all(&nonce)
}
```

[The gRPC driver](../../../lib/grpc/src/driver.rt) uses the same signature. A single trait object exposes both operations without a helper trait.

### Borrow the prefix or grow the buffer

```rattle
fn scratch(buf: &mut Vec<u8>, len: usize) -> &mut [u8] {
    if let Some(prefix) = buf.get_mut(..len) {
        return prefix;
    }
    buf.resize(len, 0);
    buf
}
```

The loan escapes only on a hit. On a miss the vector is free to reallocate. The pinned compiler describes this in `.rattle/rattle/compiler/borrowck/README.md`.

### Consume a permission exactly once

```rattle
fn resolve(permit: Launch, cancelled: bool) {
    if cancelled {
        permit.cancel();
    } else {
        permit.dispatch();
    }
}
```

Suppose `Launch` is a plain Rattle type that does not implement `Drop`.
Both methods consume `self`. The compiler rejects dropping the permit
silently or using it twice.

### Commit only after both awaits finish

```rattle
async fn take_two(next: &mut u8) -> u8
    requires { next.old < 100 }
    ensures { (result ≡ 2 * next.old + 1) × (next.new ≡ next.old + 2) }
    canceled { next.new ≡ next.old }
{
    let mut copy = *next;
    let first = take_ticket(&mut copy).await;
    let second = take_ticket(&mut copy).await;

    *next = copy;
    first + second
}
```

In `.rattle/rattle/tests/programs/cancel/src/main.rt`, each ticket advances a local counter. Dropping the future during either await leaves the caller’s counter unchanged. The `canceled` clause states the guarantee. The local copy makes it true.

### Prove a round trip inside a test helper

```rattle
#[total]
fn day_first(epoch: i32)
    requires { specs.Supported epoch }
{
    let (y, m, d) = from_epoch_day(epoch).unwrap();
    prove! { specs.Decodes epoch y m d };
    let inverse = epoch_day(y, m, d);
    prove! { inverse ≡ Some epoch };
    assert!(inverse.unwrap() == epoch);
}
```

[The calendar tests](../../../lib/datetime/calendar/src/tests.rt) exercise chosen dates at runtime. The two `prove!` statements cover every supported input to the helper.

## Which rules apply here?

The module dialect and the Bazel proof setting are separate choices.

- **Rust dialect.** [The datetime crate](../../../lib/datetime/src/lib.rt) uses `#![dialect(Rust)]`. Its .rt children inherit that choice unless overridden. Types have ordinary drop behavior, invalid indexing and integer overflow panic, and integer casts truncate. Named impls and multi-trait objects are available here too.
- **Plain Rattle.** The [calendar routines](../../../lib/datetime/calendar/src/lib.rt) use linear ownership by default. `Drop` allows a value to go out of scope. A proof-enabled target can also generate obligations for arithmetic, casts and indexing.
- **Proof coverage.** [The datetime BUILD file](../../../lib/datetime/BUILD.bazel) sets `proved = False` on the time-zone and formatting library. Its [calendar dependency](../../../lib/datetime/calendar/BUILD.bazel) has proofs enabled. A passing test and a checked contract answer different questions.

## Where to look

| Question | Reference |
|---|---|
| How do targets build and run? | [Build](../../../README.md#build) and [incremental development](../../../tools/dev/README.md). For example, `bazelisk test //lib/datetime:rattle_datetime_test` runs datetime tests. |
| Where do contracts and proofs live? | [AnTT](../antt/SKILL.md) and [a worked Rattle crate](references/contracts.md) |
| What does this goal mean? | [Diagnostics](references/errors.md) and [lemma index](references/lemmas.md) |
| How might a fast implementation share a simple spec? | [Design examples](references/large.md) |

When the pinned checkout is available, `.rattle/rattle/docs/GUIDE.md`, `.rattle/rattle/docs/REFERENCE.md` and `.rattle/rattle/tests/dialect/README.md` cover the language in more depth. Paths beginning with `.rattle/` are relative to the repository root.
