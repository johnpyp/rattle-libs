# rattle_emoji

Resolve a shortcode or look up suggestions while someone types.

```rattle
#![dialect(Rust)]
use rattle_emoji::{get, search};

fn main() {
    let rocket = get(":rocket:").unwrap();
    assert_eq!(rocket.glyph, "🚀");
    let thumbs = search("THUMBSUP")[0];
    assert_eq!(thumbs.emoji.glyph, "👍");
    println!("{} {}", rocket.glyph, thumbs.emoji.glyph);
}
```

Add `//lib/emoji:rattle_emoji` and `@rattle//library/std` to your target. Run [the example](examples/shortcodes.rt) with `bazelisk run //lib/emoji:shortcodes`.

`all()` lists 3,972 sequences and components in Unicode display order. `Emoji::shortcodes()` yields the preferred code followed by aliases. `get` matches a whole shortcode, case-insensitively. Supply a bare query to `search` for one result per glyph, with exact matches first, then prefixes, then substrings. A match includes the spelling and byte offset for highlighting.

## Complete a shortcode in a picker

Use the spelling returned by `search` to highlight an alias. The offset points into that ASCII spelling, so byte slicing stays valid even when the glyph contains several Unicode scalars.

```rattle
#![dialect(Rust)]
use rattle_emoji::search;

fn suggestions(query: &str) -> Vec<String> {
    if query.is_empty() {
        return Vec::new()
    }
    search(query).into_iter().take(5).map(|hit| {
        let (before, rest) = hit.shortcode.split_at(hit.offset);
        let (matched, after) = rest.split_at(query.len());
        format!("{} :{before}[{matched}]{after}:", hit.emoji.glyph)
    }).collect()
}

fn main() {
    assert!(suggestions("").is_empty());
    assert_eq!(suggestions("THUMBSUP")[0], "👍 :[thumbsup]:");
    assert_eq!(suggestions("rocket")[0], "🚀 :[rocket]:");
    assert!(suggestions("no_such_short_code").is_empty());
}
```

## Replace only a confirmed token

A composer can keep the typed spelling until the user accepts a completion. Replace just that token, leaving unknown names and surrounding prose intact.

```rattle
#![dialect(Rust)]
use rattle_emoji::get;

fn accept(token: &str) -> &str {
    match get(token) {
        Some(emoji) => emoji.glyph,
        None => token,
    }
}

fn main() {
    assert_eq!(accept(":+1:"), "👍");
    assert_eq!(accept(":woman_scientist_medium_skin_tone:"), "👩🏽\u{200d}🔬");
    assert_eq!(accept(":project_badge:"), ":project_badge:");
}
```

The table combines [Unicode 18.0 emoji-test.txt](https://www.unicode.org/Public/18.0.0/emoji/emoji-test.txt) ([Unicode License v3](LICENSE-UNICODE)) and [gemoji 4.1.0](https://github.com/github/gemoji/tree/v4.1.0) ([MIT](LICENSE-GEMOJI)). The generator keeps fully qualified forms and components, adds ASCII spellings from English names and preserves gemoji on collisions. Run `python3 lib/emoji/unicode/generate.py --check` to verify [the table](src/catalog.txt) against pinned hashes. Add `--source DIR` for offline inputs. Omit `--check` to regenerate. Builds and tests run offline.

## Caveats / Unsupported

- Lookup uses English ASCII shortcodes. `get` accepts `"thumbs_up"` or `":thumbs_up:"`. For `search`, omit the colons and keep the underscores. Spaces, typos, localized names and pasted glyphs have no special handling.
- Both operations scan the built-in catalog. `search` collects every match, so an empty query returns the whole catalog. Use `all()` to browse without allocating a results vector.
- Skin-tone and joined sequences are available only when listed. The library cannot compose variants or load custom emoji. It returns Unicode text, whose appearance depends on the terminal and font.
