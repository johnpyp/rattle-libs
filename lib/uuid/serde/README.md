# rattle_uuid_serde

```rattle
#![dialect(Rust)]

use rattle_serde::{Serde, Value, from_value, to_value};
use rattle_uuid::Uuid;
use rattle_uuid_serde::AsCompact;

#[derive(Serde, Debug, PartialEq)]
struct Record {
    key: Uuid,
}

fn main() -> rattle_serde::Result<()> {
    let row = Record { key: Uuid::now_v7() };
    let document = to_value(&row)?;
    assert_eq!(from_value::<Record>(&document)?, row);
    assert_eq!(to_value(&row.key)?, Value::String(row.key.compact()));
    Ok(())
}
```

Add `//lib/uuid/serde:rattle_uuid_serde`, `//lib/uuid:rattle_uuid`, `//lib/serde:rattle_serde` and `@rattle//library/std` to `deps`. Use `cc_deps = []` and `proved = False` on the binary or test.

Import one named implementation at module scope. The choice applies to serialization, deserialization and `Describe`.

| Import | Wire value |
| --- | --- |
| `AsUuid` | Hyphenated UUID text. The writer uses lowercase hex. |
| `AsCompact` | Exactly 22 case-sensitive [Base62 digits](../README.md#formats). |
| `AsBytes` | Exactly 16 bytes in network order. |

## Mix formats in a single record

Use the module default for an ordinary field and choose a format for the others. Each of `hyphenated`, `compact` and `bytes` offers `required` for `Uuid` and `optional` for `Option<Uuid>`. The format supplies the matching wire type for `Describe` and schema derives.

```rattle
#![dialect(Rust)]

use rattle_serde::{Describe, Result, Serde, Value, from_value, to_value};
use rattle_uuid::Uuid;
use rattle_uuid_serde::{AsUuid, bytes, compact};

#[derive(Serde, Describe, Debug, PartialEq)]
struct Entry {
    id: Uuid,
    #[serde(with = compact::required)]
    token: Uuid,
    #[serde(with = bytes::optional)]
    parent: Option<Uuid>,
}

fn main() -> Result<()> {
    let id = Uuid::NAMESPACE_URL;
    let row = Entry { id, token: id, parent: Some(id) };
    let doc = to_value(&row)?;
    assert_eq!(from_value::<Entry>(&doc)?, row);
    let Value::Object(fields) = doc else { unreachable!() };
    assert_eq!(fields["id"], Value::String(id.to_string()));
    assert_eq!(fields["token"], Value::String(id.compact()));
    assert_eq!(fields["parent"], Value::Bytes(id.as_bytes().to_vec()));
    Ok(())
}
```

Keep one explicit named import even when every field uses an adapter. Serde looks up the type’s omission and missing-field behavior through that import. On an optional field, a missing member or null reads as `None`. A writer normally omits `None`. Add `serialize_always` to write null.

## Accept text at an API and store bytes

Put each adapter in its own module. The API decodes hyphenated text. The storage writer sees the same `Uuid` and emits a byte string. This keeps the domain type independent of either representation.

```rattle
#![dialect(Rust)]

use rattle_serde::Value;

mod api {
    use rattle_serde::{Result, Value, from_value};
    use rattle_uuid::Uuid;
    use rattle_uuid_serde::AsUuid;

    pub fn read(input: &Value) -> Result<Uuid> {
        from_value(input)
    }
}

mod storage {
    use rattle_serde::{Result, Value, to_value};
    use rattle_uuid::Uuid;
    use rattle_uuid_serde::AsBytes;

    pub fn write(id: &Uuid) -> Result<Value> {
        to_value(id)
    }
}

fn main() -> rattle_serde::Result<()> {
    let input = Value::String("00112233-4455-6677-8899-aabbccddeeff".into());
    let id = api::read(&input)?;
    let stored = storage::write(&id)?;
    assert_eq!(stored, Value::Bytes(id.as_bytes().to_vec()));
    assert!(api::read(&stored).is_err());
    Ok(())
}
```

Use a byte-string format such as [CBOR](../../cbor/README.md) for the storage side. To exchange compact text instead, select `AsCompact` in that module.

## Caveats / Unsupported

- Import the adapter by name. A wildcard import does not select an implementation.
- Each reader accepts only its chosen representation. For example, `AsCompact` rejects a hyphenated UUID. Check `kind()` separately if a field requires a specific UUID version.
- `AsBytes` requires a format that presents a byte string to Serde. It rejects text and arrays of numbers. Use a text adapter for JSON.
