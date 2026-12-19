# One record, five formats

```sh
bazelisk run //examples/formats
bazelisk test //examples/formats:all
```

The [program](src/main.rt) reads TOML, emits a YAML manifest and a JSON request, then carries the same record through Protobuf and FlatBuffers. Neither binary codec needs a code generator.

```rattle
#[derive(Debug, PartialEq, Eq, Serde, Describe, JsonSchema)]
#[serde(deny_unknown_fields)]
struct Project {
    #[serde(id = 1, rename = "name", alias = "title")]
    #[schema(min_length = 1)]
    label: String,
    #[serde(id = 2)]
    tags: Vec<String>,
    #[serde(id = 3)]
    owner: Option<String>,
}
```

An older TOML file can use `title`. The writer and published schemas advertise `name`. Supplying both names at once is an error. Keep the numeric IDs stable when renaming fields.

```json
{"name":"Observatory","tags":["lunar","lab"]}
```

`Serde` provides the encoders and decoders. `Describe` supplies field layout to the binary codecs. `JsonSchema` describes the JSON document, including the minimum length. Validation against that schema is a separate step. The [tests](src/tests.rt) also show generic records, a custom string representation for a port, and the difference between a missing value and an explicit null. TOML cannot represent the latter.

See [Serde](../../lib/serde/README.md), [Protobuf](../../lib/protobuf/README.md) and [FlatBuffers](../../lib/flatbuffers/README.md) for the supported types and wire rules.
