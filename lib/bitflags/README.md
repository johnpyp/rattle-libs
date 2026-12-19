# rattle_bitflags

Use a named set of flags where an API accepts an integer mask. Add `//lib/bitflags:rattle_bitflags` and `@rattle//library/std` to `deps`.

```rattle
#![dialect(Rust)]
use rattle_bitflags::bitflags;

bitflags! {
    pub struct Events: u16 {
        const READ = 1 << 0;
        const WRITE = 1 << 1;
        const DISCONNECT = 1 << 2;
    }
}
fn main() {
    let mut events = Events::READ | Events::WRITE;
    events.set(Events::WRITE, false);
    assert!(events.contains(Events::READ));
    let wire = Events::from_bits_retain(0x81);
    assert_eq!(wire.to_string(), "READ | 0x80");
    assert_eq!(wire.to_string().parse::<Events>().unwrap(), wire);
}
```

`from_bits` rejects unknown bits, `from_bits_retain` preserves them, and `from_bits_truncate` discards them. Use `const _ = 0xf0;` to reserve valid bits without naming them. `iter_names()` skips redundant aliases, `iter_equal_names()` finds all exact matches, and `iter()` includes any bits left over. `parser::from_str_strict` accepts only names.

`bazelisk test //lib/bitflags:all` checks every pair of 8-bit masks, overlapping names, signed values and lossless formatting.

Use `#[no_display]` before any derives to supply your own `Display`. `parser::to_writer` still emits the standard machine-readable names.

## Forward a mask while editing one option

A display editor knows how to toggle labels. A newer producer has also set bit 7. Keep that bit when saving the edit. Use a separate, strict policy for settings people type by hand.

```rattle
#![dialect(Rust)]

use rattle_bitflags::{bitflags, parser};

bitflags! {
    struct Display: u8 {
        const GRID = 1;
        const LABELS = 2;
    }
}

fn main() {
    let received = 0x81;
    assert!(Display::from_bits(received).is_none());
    assert_eq!(Display::from_bits_truncate(received), Display::GRID);

    let mut saved = Display::from_bits_retain(received);
    saved.set(Display::LABELS, true);
    assert_eq!(saved.bits(), 0x83);

    let requested = parser::from_str_strict::<Display>("GRID | LABELS").unwrap();
    assert_eq!(requested, Display::GRID | Display::LABELS);
    assert!(parser::from_str_strict::<Display>("GRID | 0x80").is_err());
}
```

Keep `from_bits_retain` at the forwarding boundary. Use `from_bits` where an unknown option must invalidate the whole request. `from_bits_truncate` is useful for a local preview that can show only supported options.

## Caveats / Unsupported

The macro defines a new integer wrapper. Applying it to an existing type and conditional per-flag declarations are unsupported. A custom `#[derive(...)]` must come first and include `Clone, Copy`. String parsing is case-sensitive. A names-only export drops unnamed and unknown bits.
