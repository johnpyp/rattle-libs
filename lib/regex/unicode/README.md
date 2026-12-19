# Unicode data for rattle_regex

Match scripts in a whole field. `scx=Hira` includes characters shared with
Hiragana, such as the long sound mark at the end of this example.

```rattle
#![dialect(Rust)]
use rattle_regex::Regex;

fn main() {
    let pattern = Regex::new(r"^\p{Greek}+\s+\p{scx=Hira}+$").unwrap();
    assert!(pattern.is_match("Σίσυφος あー"));
    assert!(!pattern.is_match("English あー"));
}
```

## Classify names without compiling a pattern per field

Both examples use `//lib/regex:rattle_regex` and `@rattle//library/std`.
A lexer can resolve a pair of Unicode properties once, then reuse them
across tokens. The rule here accepts digits only after the first character.

```rattle
#![dialect(Rust)]
use rattle_regex::UnicodeClass;

fn main() {
    let first = UnicodeClass::new("ID_Start").unwrap();
    let rest = UnicodeClass::new("ID_Continue").unwrap();
    let identifier = |name: &str| {
        let mut chars = name.chars();
        chars.next().is_some_and(|ch| first.contains(ch))
            && chars.all(|ch| rest.contains(ch))
    };
    assert!(identifier("π2"));
    assert!(!identifier("2π"));
    assert!(!identifier(""));
}
```

The [Rattle implementation](../src/unicode.rt) uses Unicode 16.0.0 from [regex-syntax 0.8.12](https://crates.io/crates/regex-syntax/0.8.12). Builds use the checked-in data offline. Case-insensitive expressions use simple, locale-independent case folding. For example, `K`, `k` and `K` match one another, and `ß` remains a single scalar.

## Reproduce the tables

From the repository root, use a cached `regex-syntax-0.8.12.crate` or fetch the exact source archive.

```sh
archive=$(mktemp)
curl --fail --location --silent --show-error \
  https://static.crates.io/crates/regex-syntax/regex-syntax-0.8.12.crate \
  --output "$archive"
python3 lib/regex/unicode/generate.py "$archive" --check
rm "$archive"
bazelisk test //lib/regex:rattle_regex_test
```

Omit `--check` to regenerate. The [standard-library Python script](generate.py) verifies the archive SHA-256 before reading it. When moving to a new release, review property aliases, unsupported values, the Unicode version, licenses and [reference totals](../src/unicode/tests.rt) together.

- [fast.rt](../src/unicode/fast.rt) contains sorted word intervals and directed simple-fold pairs for allocation-free lookups in the matcher.
- [index.txt](../src/unicode/index.txt) maps normalized names to ASCII byte offsets. A dash identifies a recognized name with no character set, allowing a precise diagnostic for unsupported values.
- [sets.txt](../src/unicode/sets.txt) stores each distinct class once. A row lists hexadecimal gaps and optional inclusive extents. For example, `30+9 7+19` encodes `0–9` and `A–Z`. Age classes include assignments from earlier versions. Surrogate code points are excluded.

The test suite visits all 2,236 accepted property spellings in the index, checks case folding and word membership for every Unicode scalar, and exercises both the string and byte regex APIs. The pinned reference contains 796 word intervals and 3,034 directed, nonidentity simple folds.

The [Unicode data license](LICENSE-UNICODE) and [upstream MIT license](LICENSE-MIT) accompany the generated data.

## ECMAScript property names

With `bounded::RegexBuilder::ecmascript(true)`, property aliases are case sensitive. Use `\p{Letter}` or `\p{gc=L}` for letters, and `\p{Script=Greek}` or `\p{sc=Grek}` for Greek script. The ordinary regex builder also accepts loose spellings such as `\p{Greek}`.

The [dialect table](../src/syntax/ecma/data.rt) contains the exact spellings for 99 binary property aliases, 80 general category aliases and 336 script aliases. It reuses the regular engine's sets. The one additional set, `Changes_When_NFKC_Casefolded`, comes from `DerivedNormalizationProps.txt`. To check the table against [Unicode 16.0.0](https://www.unicode.org/Public/zipped/16.0.0/UCD.zip), run the [generator](ecma.py) with the pinned archive.

```sh
ucd=$(mktemp)
curl --fail --location --silent --show-error \
  https://www.unicode.org/Public/zipped/16.0.0/UCD.zip --output "$ucd"
python3 -B lib/regex/unicode/ecma.py "$ucd" --check
rm "$ucd"
```

## Caveats / Unsupported

Property lookup follows the bundled Unicode version. It performs no text normalization. A character class decides scalar membership only. A language can impose additional identifier rules. An unknown or unavailable property returns `None` from `UnicodeClass::new`.
