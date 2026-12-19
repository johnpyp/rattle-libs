# Unicode normalization

Use `//lib/normalization:rattle_normalization` to normalize UTF-8 text in any of the four [Unicode 17.0.0 normalization forms](https://www.unicode.org/reports/tr15/tr15-57.html). NFC and NFD preserve canonical equivalence. The compatibility forms also fold distinctions such as ligatures and circled digits.

```rust
#![dialect(Rust)]

use rattle_normalization::{Form, nfc, nfkd};

fn main() {
    assert_eq!(nfc("A\u{30a}"), "Å");
    assert_eq!(nfkd("ﬁ ①"), "fi 1");
    assert!(Form::Nfc.is_normalized("é"));
}
```

`nfc`, `nfd`, `nfkc` and `nfkd` return an owned string. Use `Form::normalize` when choosing the form at runtime.

## Streaming

A combining mark in the next chunk can change the previous chunk’s final character. Use the same `Normalizer` for every chunk, then call `finish` to flush the last sequence and reset the state. `push` consumes a single Unicode scalar. `pending` counts the unflushed decomposed scalars.

```rust
#![dialect(Rust)]

use rattle_normalization::{Form, Normalizer};

fn main() {
    let mut input = Normalizer::new(Form::Nfc);
    let mut output = String::new();
    input.push_str("caf", &mut output);
    input.push_str("e", &mut output);
    input.push('\u{301}', &mut output);
    input.finish(&mut output);
    assert_eq!(output, "café");
}
```

`canonical_combining_class` returns a character’s combining class. `compose` checks one pair against canonical composition rules, including Hangul and composition exclusions. The caller handles blocking marks.

For a glyph lookup use `decompose_canonical_one(ch)`. It yields `Decomposed::Expansion(first, second)` for a pair or `Decomposed::Singleton(value)` for an unchanged scalar or a canonical singleton. For example, `각` splits into `가` and `ᆨ`. A second step splits `가` into `ᄀ` and `ᅡ`. This lets a shaper check font coverage at each stage. Compatibility mappings and mark ordering remain separate.

## Data and tests

`bazelisk test //lib/normalization:all` runs offline. It checks all 20,034 rows of [NormalizationTest.txt](https://www.unicode.org/Public/17.0.0/ucd/NormalizationTest.txt), singleton stability outside Part 1, and streaming across character boundaries.

`python3 lib/normalization/generate.py --check` verifies the checked-in tables and cases against three checksum-pinned [Unicode Character Database files](https://www.unicode.org/Public/17.0.0/ucd/). To use local data, pass an unpacked UCD directory containing `UnicodeData.txt`, `DerivedNormalizationProps.txt` and `NormalizationTest.txt`. Omit `--check` to regenerate. The tables and test cases use the [Unicode License v3](LICENSE-UNICODE).

## Caveats / Unsupported

- All inputs must be valid UTF-8. Decode bytes before pushing text.
- The normalizer retains a combining sequence until it can safely emit it. Memory depends on the longest sequence. It never inserts stream-safe break characters.
- Compatibility normalization can change presentation and meaning. It does not implement case folding, collation, transliteration or identifier security checks.
