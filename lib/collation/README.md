# Unicode collation

Use `//lib/collation:rattle_collation` for deterministic text ordering and equality. A `Collator` compares canonically equivalent Unicode strings equally. Choose the language explicitly or use `Collator::default()` for root order. This code does not read system locale settings.

```rust
#![dialect(Rust)]

use rattle_collation::{Collator, Sensitivity};
use std::cmp::Ordering;

fn main() {
    let swedish = Collator::new("sv-SE").unwrap().numeric(true);
    let mut names = ["Öland", "fil10", "Åland", "fil9", "Zebra"];
    names.sort_by_cached_key(|name| swedish.sort_key(name));
    assert_eq!(names, ["fil9", "fil10", "Zebra", "Åland", "Öland"]);

    let search = Collator::new("de").unwrap().sensitivity(Sensitivity::Base);
    assert_eq!(search.compare("Straße", "STRASSE"), Ordering::Equal);
}
```

Use `compare` for one pair, or cache `sort_key` when sorting the same strings repeatedly. `try_sort_key` lets a caller interrupt key construction by returning an error from a work callback.

For UTF-16 sources, pass an iterator of code units to `sort_key_utf16` or `try_sort_key_utf16`. Each valid surrogate pair has the same weights as the corresponding scalar in UTF-8. An unpaired surrogate keeps its own implicit weights.

## Locale and comparison options

| Tag | Ordering |
| --- | --- |
| `und`, `en` | Unicode CLDR root order |
| `de` | German standard. `de-u-co-phonebk` groups umlauts with the corresponding vowel plus e |
| `sv` | Swedish Å, Ä and Ö follow Z. `sv-u-co-trad` also groups W with V |
| `es` | Spanish Ñ follows N. `es-u-co-trad` also treats CH and LL as letters |

An optional script and region are accepted, such as `en-US`. The language selects the rules. Explicit `numeric`, `case_first` or `collation` options override the corresponding `kn`, `kf` or `co` locale keyword. `ignore_punctuation` skips variable-weight entries. Numeric ordering compares runs of Unicode decimal digits by magnitude without rounding. Leading zeros have no effect.

`Sensitivity::Base` compares primary weights. `Accent` also compares accents. `Case` compares primary weights and letter case. The default `Variant` includes accents, case and other tertiary differences.

## Data and tests

The [CLDR 48 root table](https://github.com/unicode-org/cldr/blob/release-48/common/uca/allkeys_CLDR.txt), [Unicode 17.0.0 character data](https://www.unicode.org/Public/17.0.0/ucd/UnicodeData.txt) and [language rules](https://github.com/unicode-org/cldr/tree/release-48/common/collation) carry the [Unicode License v3](LICENSE-UNICODE). The implementation follows the [Unicode Collation Algorithm](https://www.unicode.org/reports/tr10/tr10-53.html) for level ordering and implicit weights.

`bazelisk test //lib/collation:all` runs offline. Run `python3 lib/collation/generate.py --check` to verify checksum-pinned generated tables. Optionally pass a local directory with `allkeys_CLDR.txt` and `UnicodeData.txt`. Omit `--check` to regenerate.

## Caveats / Unsupported

- Locale support covers the listed Latin tailorings. Unsupported languages and collation variants return an error. There is no automatic fallback to another language.
- Matching uses contiguous contractions of up to three decomposed scalars. Discontiguous contractions, backwards accent ordering, script reordering, quaternary distinctions and arbitrary ICU rule syntax are outside this library.
- Compare keys created with the same configuration and data version. Keep the original text for display and persistence.
