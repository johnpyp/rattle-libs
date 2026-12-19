# rattle_jsonschema_derive

Derive JSON Schema draft 2020-12 from the same [Serde](../../serde/README.md) record you use for encoding and decoding.

```rattle
#![dialect(Rust)]

use rattle_json::{from_value, json, to_value};
use rattle_jsonschema_derive::{JsonSchema, schema_for};
use rattle_serde::{Optional, Serde};

#[derive(Serde, JsonSchema)]
/// Find books in the library catalog.
struct Search {
    /// Text to match in a title or author name.
    #[schema(min_length = 1, max_length = 500)]
    query: String,
    /// Maximum number of matches to return.
    #[schema(minimum = 1, maximum = 100)]
    limit: Optional<u8>,
}

fn main() -> rattle_serde::Result<()> {
    let schema = schema_for::<Search>();
    println!("{}", schema.pretty());
    let value = json!({"query": "botany"});
    let request: Search = from_value(&value)?;
    assert_eq!(request.limit.0, None);
    assert_eq!(to_value(&request)?, value);
    Ok(())
}
```

The schema requires `query`. You can omit `limit`, but a supplied limit must be an integer from 1 to 100. Use `Option<u8>` to also accept null, or `Presence<u8>` to keep null distinct from omission. [Validate before decoding](guide.md#validate-before-decoding) to enforce the bounds.

`schema_for::<Search>()` and `Search::json_schema()` produce the same document without a sample value. Put a type's doc comments below the derive so Rattle passes them to the macro. Comments on types, fields and variants become descriptions.

## Normalize an incoming page before publishing it

```rattle
#![dialect(Rust)]

use rattle_json::{from_value, json, to_value};
use rattle_jsonschema::Validator;
use rattle_jsonschema_derive::{JsonSchema, schema_for};
use rattle_serde::Serde;

#[derive(Serde, JsonSchema)]
#[serde(deny_unknown_fields)]
struct Page<T> {
    #[serde(id = 1, rename = "items", alias = "entries")]
    values: Vec<T>,
    #[serde(id = 2, default)]
    cursor: String,
}

fn main() -> Result<(), String> {
    let incoming = json!({"entries":["Nature","Science"]});
    let schema = schema_for::<Page<String>>();
    let check = Validator::new(&schema)?;
    assert!(!check.is_valid(&incoming)?);

    let page: Page<String> = from_value(&incoming).map_err(|e| e.to_string())?;
    let outgoing = to_value(&page).map_err(|e| e.to_string())?;
    assert_eq!(outgoing, json!({"items":["Nature","Science"],"cursor":""}));
    assert!(check.is_valid(&outgoing)?);
    Ok(())
}
```

The schema describes the published `items` spelling. This importer deliberately accepts `entries` and normalizes it with Serde. It rejects other unknown keys. A missing `cursor` becomes an empty string during decoding. The numbered fields can also be used with binary codecs.

For a public endpoint that should reject aliases, validate the original input before decoding. This example adds `//lib/jsonschema:rattle_jsonschema` and `cc_deps = []` to the executable. See the [validator build notes](../README.md#build) for the PCRE2 dependency.

For fields and enum payloads, `#[serde(with = module)]` uses `module::Schema` to describe the encoded value. An explicit `wire_type` takes precedence. See the [adapter tests](examples/src/tests/wire.rt) and [type map](guide.md#which-values-fit).

## Build

Add `//lib/jsonschema/derive:rattle_jsonschema_derive`, `//lib/serde:rattle_serde`, `//lib/json:rattle_json` and `@rattle//library/std` to `deps` and set `proved = False`. The [runtime validator](../README.md) is a separate dependency.

The [catalog example](examples/src/main.rt) adds a language filter and a tagged enum for the library branch. Its [tests](examples/src/tests.rt) also cover recursive records.

```sh
bazelisk run //lib/jsonschema/derive/examples:search
bazelisk test //lib/jsonschema/derive/...
```

## Caveats / Unsupported

- Generated record schemas accept canonical names and reject extra keys by default. Use [`#[serde(flatten)]`](../../serde/guide.md#retain-additional-fields) to describe and retain extra keys with a typed map. Serde reads aliases and otherwise ignores extra keys unless the record specifies `#[serde(deny_unknown_fields)]`.
- The derive supports named records and externally tagged enums with unit or single-value variants. Generic parameters must be plain type names. For tuple structs, custom tags or other representations, implement `JsonSchema::schema_in` or supply an adapter's wire type.
- The derive trusts the [declared wire type](guide.md#wire-types-and-omission), including its null and omission rules. Test custom adapters against the schema. A Serde default permits omission without adding a JSON Schema `default` or checking the supplied default value.
- Omission works only for record members. In a list, or on a field with `serialize_always`, an absent `Optional<String>` writes null, which its string schema rejects. Use `Option<String>` where null is valid.
- The derive omits the root `$schema` declaration. Select draft 2020-12 in external validators, especially for recursive records that use `$anchor`.
- Decoding alone does not enforce [field constraints](guide.md#constrain-fields). The validator treats `format` as an annotation.
- Even valid numbers can fail conversion. JSON Schema accepts `1.0` as an integer, while the typed reader requires integer spelling. A `number` can also exceed a float's range.
