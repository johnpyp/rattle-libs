# rattle_serde

## Apply a partial update

A request can leave a seat assignment alone, clear it or set a new seat. Use `Presence<T>` for those three choices. This example needs only `//lib/serde:rattle_serde` and `@rattle//library/std`.

```rattle
#![dialect(Rust)]

use rattle_serde::{Presence, Serde, Value, from_value, to_value};

#[derive(Serde)]
struct Edit {
    seat: Presence<u16>,
}

fn apply(current: Option<u16>, request: &Value) -> rattle_serde::Result<Option<u16>> {
    let edit: Edit = from_value(request)?;
    Ok(match edit.seat {
        Presence::Missing => current,
        Presence::Null => None,
        Presence::Value(number) => Some(number),
    })
}

fn main() -> rattle_serde::Result<()> {
    let unchanged = to_value(&Edit { seat: Presence::Missing })?;
    let cleared = to_value(&Edit { seat: Presence::Null })?;
    let moved = to_value(&Edit { seat: Presence::Value(12) })?;
    assert_eq!(apply(Some(7), &unchanged)?, Some(7));
    assert_eq!(apply(Some(7), &cleared)?, None);
    assert_eq!(apply(Some(7), &moved)?, Some(12));
    Ok(())
}
```

For JSON these updates are `{}`, `{"seat":null}` and `{"seat":12}`. When both absence and null mean “no seat,” use `Option<u16>`. When absence is allowed but a supplied seat must be a number, use `Optional<u16>`.

## Move a project between formats

One record can travel through [JSON](../json/README.md), [TOML](../toml/README.md) and [YAML](../yaml/README.md). Use `#[derive(Serde)]` for both directions, or choose `Serialize` or `Deserialize` separately.

```rattle
#![dialect(Rust)]

use rattle_serde::{Serde, Value};
use std::collections::BTreeMap;

#[derive(Serde, Debug, PartialEq)]
struct Project {
    #[serde(rename = "displayName", alias = "name")]
    name: String,
    tags: Vec<String>,
    owner: Option<String>,
    #[serde(flatten)]
    extra: BTreeMap<String, Value>,
}

fn main() -> Result<(), String> {
    let text = "name = 'Atlas'\ntags = ['maps', 'books']\nfeatured = true";
    let project: Project = rattle_toml::from_str(text).map_err(|e| e.to_string())?;
    let yaml = rattle_yaml::to_string(&project).map_err(|e| e.to_string())?;
    let copy: Project = rattle_yaml::from_str(&yaml).map_err(|e| e.to_string())?;
    assert_eq!(project, copy);

    let json = rattle_json::to_string(&copy).map_err(|e| e.to_string())?;
    println!("{json}");
    Ok(())
}
```

```json
{"displayName":"Atlas","tags":["maps","books"],"featured":true}
```

Add `//lib/serde:rattle_serde`, `@rattle//library/std` and whichever formats you use to the target's `deps`. The example uses `//lib/json:rattle_json`, `//lib/toml:rattle_toml` and `//lib/yaml:rattle_yaml`. The core itself uses only the Rattle standard library.

`alias` reads the old key. `rename` selects the key every writer emits. An absent `owner` stays absent. Use `Optional<String>` when the owner may be absent but null is invalid, or `Presence<String>` to keep missing, null and a name distinct.

`#[serde(flatten)]` retains `featured` in `project.extra` and writes it at the original level. [Use a typed map](guide.md#retain-additional-fields) to preserve new protocol fields while editing the ones you know.

Add `#[serde(serialize_always)]` to an `Option<T>` field to write `None` as null. Use `#[serde(default)]` or `#[serde(default = path)]` to [supply a value for an absent key](guide.md#choose-when-to-use-a-default).

Supplying both `name` and `displayName` fails, even if they agree. The [verified field reader](selection/README.md) ensures that adding or reordering aliases cannot silently replace a matched value.

- [Field rules, adapters and schema metadata](guide.md)
- [Dates, times, native literals and epoch units](../datetime/serde/README.md)
- [UUID text and binary field formats](../uuid/serde/README.md)
- [Glob patterns and ordered pattern sets](../glob/serde/README.md)
- [Run a typed round trip without a format crate](examples/src/main.rt)

```sh
bazelisk run //lib/serde/examples:roster
bazelisk test //lib/serde/...
```

## Caveats / Unsupported

- Derives support named records and enums with unit or single-value variants. Wrap several values in a named record, as in `Booked(Reservation)`. For custom tagging, implement the traits directly.
- A record can flatten one string-keyed map. Nested records can each have their own map. Combining `flatten` with `deny_unknown_fields`, other Serde field options or a nested struct is unsupported. Protobuf and FlatBuffers require explicit field IDs, so use a named map there.
- For [borrowed fields](guide.md#serialize-borrowed-fields) such as `&str`, `&[T]` and `&T`, derive `Serialize` and optionally `Describe`. `Serde` also derives `Deserialize`, which cannot borrow from the input. Use owned fields such as `String` and `Vec<T>` for reads.
- Derives accept named lifetimes followed by plain type parameters, as in `GuestList<'a, T>`. Each generated implementation adds its trait bound to every type parameter. Declarations with explicit bounds, `where` clauses, const generics or type parameter defaults require manual implementations.
- Built-in maps require `String` keys even when the values borrow. For numeric or compound keys, serialize a list of key/value records.
- Omission works only on record fields. In lists and maps, `None`, `Optional(None)` and `Presence::Missing` become null. TOML cannot encode null, so omit that member or choose an explicit value.
- `Presence<T>` cannot distinguish a payload that encodes as null from an explicit null. In JSON, `Presence::Value(None)` reads back as `Presence::Null`. Wrap the payload in a record to keep those cases distinct.
- A field’s `deserialize_with` function only runs for a present value, including explicit null. Defaults apply only when all spellings of a member are absent.
- The [proof](selection/README.md) covers field selection, decoder choice, error keys and presence conversions. The format parser must handle repeated occurrences of the same input key before building a map.
