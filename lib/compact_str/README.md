# rattle_compact_str

Keep small UTF-8 values inline. Add `//lib/compact_str:rattle_compact_str` and `@rattle//library/std` to the target’s `deps`.

```rattle
#![dialect(Rust)]
use rattle_compact_str::{CompactString, CompactStringExt, format_compact};

fn main() {
    let mut label = CompactString::const_new("queue");
    label.push_str(" ⇢ ");
    label += format_compact!("{:02}", 7);
    assert_eq!(label, "queue ⇢ 07");
    assert!(!label.is_heap_allocated());
    assert_eq!(["one", "two"].join_compact(", "), "one, two");
}
```

Ordinary values up to 24 bytes fit inline. `const_new` borrows static strings of any length until the first edit. `from_string_buffer` keeps an existing allocation. Use `shrink_to_fit` to move a short value back inline. `from_utf8`, `from_utf16`, `from_utf16le` and `from_utf16be` offer strict and lossy decoding.

## Reuse a buffer, then store a short label

A parser may hand you an owned `String` with room for a full line. Take that allocation while you edit the text, then release the excess when storing a short result.

```rattle
#![dialect(Rust)]
use rattle_compact_str::CompactString;

fn main() {
    let mut line = String::with_capacity(256);
    line.push_str("name=東京");
    let mut city = CompactString::from_string_buffer(line);
    assert!(city.is_heap_allocated());
    city.replace_range(..5, "");
    city.shrink_to_fit();
    assert_eq!(city, "東京");
    assert!(!city.is_heap_allocated());
}
```

## Choose a decoding policy

Use strict decoding for keys that must survive a round trip. A preview can use replacement characters for damaged input while the original bytes stay available for diagnostics.

```rattle
#![dialect(Rust)]
use rattle_compact_str::CompactString;

fn main() {
    let raw = b"job-\xff";
    assert_eq!(CompactString::from_utf8(raw).unwrap_err().valid_up_to(), 4);
    let preview = CompactString::from_utf8_lossy(raw);
    assert_eq!(preview, "job-�");

    let wide = [0x004fu16, 0x004b, 0xd83d, 0xde80];
    assert_eq!(CompactString::from_utf16(wide).unwrap(), "OK🚀");
}
```

Run `bazelisk test //lib/compact_str:all`. Tests exercise the same Unicode edits on inline, static and heap-backed values.

## Caveats / Unsupported

- This safe Rattle implementation uses a tagged representation. Its size and ABI differ from Rust’s [compact_str](https://docs.rs/compact_str/). The 24-byte threshold counts UTF-8 bytes.
- Edits check character boundaries. Draining promotes inline text to a `String` so the standard library can own the drain iterator. Retaining, case conversion and collecting a new value may allocate.
- No unchecked constructors, raw mutable bytes or mutable `str` views. Use `replace_range` or `into_string` when editing.
