# JSON Schema derive reference

[Quick start](README.md)

## Which values fit

Use `JsonSchema` on named records and enums with unit or single-payload variants. Both can have generic type parameters. [Serde](../../serde/README.md) and `JsonSchema` use the same names and wire types.

| Rattle type | Generated schema |
| --- | --- |
| Named struct | Object with declared fields as keys. Closed by default. Required names follow declaration order. |
| `#[serde(flatten)]` on a string-keyed map | The map's value schema becomes `additionalProperties`. Input aliases remain reserved. |
| `Optional<T>` | A record member may be omitted. A supplied value must match `T`, including when it is null. |
| `Option<T>` | Either `T` or null. A record member of this type can also be omitted. |
| `Presence<T>` | Same schema as `Option<T>`. Serde preserves the difference between an omitted member and an explicit null. |
| `std::ops::Range<T>` | Object with `start` and `end` fields of type `T`. Ordinary optional member rules apply. |
| `Vec<T>` | Array with one item schema. |
| `[T; N]` | Array with `minItems` and `maxItems` set to `N`. Serde also checks the exact length. |
| `Bytes` | Array of integers from 0 to 255. |
| `BTreeMap<String, T>` | Object with arbitrary keys and values of type `T`. |
| `String`, `bool`, `Number`, `f32`, `f64` | String, boolean, or number as appropriate. |
| `Temporal` | String, as emitted by a native date or time adapter in JSON. |
| Signed and unsigned integers | Integer with exact bounds for the target width, including 128-bit types. |
| `Json`, `rattle_serde::Value` | Any JSON value, including null. The field is still required. |
| Unit variants | A string from the declared names. Documented variants carry their own descriptions. |
| Single-payload variants | A closed object containing exactly the named tag and its value. The tag is required even for nullable payloads. |

Nested schemas are inline. Recursive records such as a tree with `children: Vec<Tree>` get local `$anchor` and `$ref` links. A custom wire type can implement `JsonSchema::schema_in(context: &mut Context) -> Json`. Pass that context to nested types and use `context.named::<Self>(|context| ...)` around a recursive body.

## Public field and tag names

```rattle
#![dialect(Rust)]
use rattle_json::{from_value, json, to_value};
use rattle_jsonschema_derive::JsonSchema;
use rattle_serde::{Presence, Serde};

#[derive(Serde, JsonSchema)]
#[serde(deny_unknown_fields)]
struct Profile {
    /// Public screen name.
    #[serde(rename = "displayName", alias = "name")]
    #[schema(min_length = 1)]
    display_name: String,
    #[serde(rename = "lastSeen")]
    #[schema(format = "date-time")]
    last_seen: Presence<String>,
}

fn main() -> rattle_serde::Result<()> {
    let profile: Profile = from_value(&json!({"name": "Ada"}))?;
    assert_eq!(to_value(&profile)?, json!({"displayName": "Ada"}));
    assert_eq!(Profile::json_schema().get("required"), &json!(["displayName"]));
    Ok(())
}
```

`rename` selects the name in encoded JSON and in the published schema. It works on fields and enum variants. An `alias` lets the decoder read an older name. The derive rejects duplicate names and aliases within a record or enum at compile time.

The closed schema accepts only published names. To accept input aliases, decode first and validate the re-encoded value. To enforce the public contract, validate incoming requests directly. The [profile test](examples/src/tests.rt) exercises both paths with nested enum tags and RGB arrays.

A [flattened map](../../serde/guide.md#retain-additional-fields) opens the object to additional keys. For example, `BTreeMap<String, u8>` accepts additional integer values from 0 through 255. Documentation and field constraints on this map apply to each additional value. If a declared member has aliases, `propertyNames` excludes those spellings from published output.

## Wire types and omission

`#[serde(with = module)]` supplies `module::Schema` for a record field or an enum payload. For separate `serialize_with` and `deserialize_with` functions, use `wire_type = String` or another explicit wire type. An explicit wire type overrides the module's schema. Choose a type that describes the adapter's null and omission behavior too.

- `Optional<String>` accepts an omitted member and rejects null. `Optional<Option<String>>` also accepts null and preserves it.
- `Option<T>` reads a missing or null member as `None` and omits it on output. `Presence<T>` omits `Missing` and writes `Null` as null.
- `#[serde(default)]` and `#[serde(default = path)]` make a member optional. Serde supplies its value only when missing. Schema generation never calls the default function.
- `#[serde(serialize_always)]` writes a member even if Serde would omit it. For instance, `Option::None` writes null. The schema still permits omission on input.

## Constrain fields

Put `#[schema(...)]` on a record field or a variant carrying a value. Constraints intersect with the wire type's schema. For example, `#[schema(maximum = 500)]` on a `u8` still caps the value at 255.

| Values | Supported keys |
| --- | --- |
| Strings | `min_length`, `max_length`, `pattern`, `format` |
| Numbers | `minimum`, `maximum`, `exclusive_minimum`, `exclusive_maximum`, `multiple_of` |
| Arrays | `min_items`, `max_items`, `unique_items` |
| Objects | `min_properties`, `max_properties` |

Use integer bounds, nonnegative counts, a positive integer for `multiple_of`, a string for `pattern` and a boolean for `unique_items`. Rattle checks the names and argument types. The validator checks the schema, including regex syntax. Rules on `Option<T>` and `Presence<T>` constrain the value of `T` and still permit null.

`format` takes a string such as `"date-time"` or `"uri"`. The validator treats it as an annotation. Use an application check when the exact format matters.

## Validate before decoding

Add `//lib/jsonschema:rattle_jsonschema` to the [quick start dependencies](README.md) and set `cc_deps = []` on the binary or test to link the [validator](../README.md). A limit of 101 fits the record's `u8` field but exceeds the catalog's page size. Validate the document before decoding to enforce that rule.

```rattle
#![dialect(Rust)]

use rattle_json::{from_value, json};
use rattle_jsonschema::Validator;
use rattle_jsonschema_derive::{JsonSchema, schema_for};
use rattle_serde::{Optional, Serde};

#[derive(Serde, JsonSchema)]
struct Search {
    #[schema(min_length = 1, max_length = 500)]
    query: String,
    #[schema(minimum = 1, maximum = 100)]
    limit: Optional<u8>,
}

fn main() -> Result<(), String> {
    let schema = schema_for::<Search>();
    let validator = Validator::new(&schema)?;
    let too_many = json!({"query": "botany", "limit": 101});
    assert!(from_value::<Search>(&too_many).is_ok());
    assert!(!validator.is_valid(&too_many)?);

    let value = json!({"query": "botany", "limit": 20});
    validator.validate(&value)?;
    let search: Search = from_value(&value).map_err(|e| e.to_string())?;
    assert_eq!(search.limit.0, Some(20));
    Ok(())
}
```

The schema rejects unknown fields and enforces field constraints. By default the decoder ignores extra members. Add `#[serde(deny_unknown_fields)]` to the record to reject unknown keys during decoding too. Declared aliases still work.

JSON Schema treats `1.0` and `1e0` as integers. The typed integer reader requires integer spelling such as `1`.
