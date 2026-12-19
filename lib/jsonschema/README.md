# rattle_jsonschema

Validate [rattle_json](../json/README.md) values against JSON Schema draft 2020-12. Compile a schema once to check a stream of records, or use `validate(&schema, &value)?` for a single document. References resolve offline and decimal comparisons preserve every digit.

## Find the invalid row in an inventory import

```rattle
#![dialect(Rust)]

use rattle_json::{json, parse};
use rattle_jsonschema::Validator;

fn main() -> Result<(), String> {
    let schema = json!({
        "type": "array",
        "items": {
            "type": "object",
            "properties": {
                "sku": {"type": "string", "pattern": "^[a-z][a-z0-9-]*$"},
                "stock": {"type": "integer", "minimum": 0}
            },
            "required": ["sku", "stock"]
        }
    });
    let validator = Validator::new(&schema)?;
    let rows = parse(r#"[{"sku":"tea","stock":12},{"sku":"rice","stock":-1}]"#)
        .map_err(|error| error.to_string())?;
    if let Some(issue) = validator.first_error(&rows)? {
        println!("{} failed {}", issue.instance_path, issue.keyword);
    }
    Ok(())
}
```

This prints `/1/stock failed minimum`. Call `rows.pointer(&issue.instance_path)` to inspect the invalid value. The empty path denotes the root. For a missing field, the path selects its parent object and `issue.missing_property` holds the absent name.

| When you need to | Use |
| --- | --- |
| Check a schema without an instance | `check_schema(&schema)?` |
| Stop at the first invalid record | `validator.validate(&record)?` |
| Filter records by validity | `validator.is_valid(&record)?` |
| Highlight a field in an editor | `validator.first_error(&record)?` |

`first_error` returns `None` for a valid document. Its paths can include private object keys. The ordinary string errors from `validate` omit names and values. Resource limits and evaluation errors return `Err` in every API.

## Reuse an offline product catalog

A shipment and an invoice can refer to the same product-code schema. Register it once per validator under its absolute URI. The relative `$ref` resolves against the enclosing `$id`. No file or web request is needed.

```rattle
#![dialect(Rust)]

use rattle_json::json;
use rattle_jsonschema::Validator;
use std::collections::BTreeMap;

fn main() -> Result<(), String> {
    let schema = json!({
        "$id": "https://schemas.example.test/warehouse/shipment.json",
        "type": "array",
        "items": {"$ref": "sku.json"}
    });
    let mut catalog = BTreeMap::new();
    catalog.insert("https://schemas.example.test/warehouse/sku.json".to_owned(),
        json!({"type":"string", "pattern":"^[A-Z]{3}-[0-9]{4}$"}));

    let check = Validator::with_resources(&schema, &catalog)?;
    assert!(check.is_valid(&json!(["TEA-0001", "FIG-0002"]))?);
    let issue = check.first_error(&json!(["TEA-0001", "fig"]))?.unwrap();
    assert_eq!(issue.instance_path, "/1");
    assert_eq!(issue.keyword, "pattern");
    Ok(())
}
```

A validation issue belongs to the submitted shipment. An error from constructing or running the validator, such as a missing schema or an exhausted pattern budget, needs attention from the caller. Keep those paths separate when reporting import failures.

## Caveats / Unsupported

- Only draft 2020-12 is supported. An absent `$schema` selects that draft. Other dialects, custom metaschemas and unknown required vocabularies fail compilation. Unknown keywords add no validation, so a misspelled constraint can silently let data through.
- References resolve offline. Supply external documents explicitly with `Validator::with_resources`, keyed by absolute retrieval URI. The resolver indexes recognized schema locations such as `$defs`. References into arbitrary example data fail.
- `format` is an annotation. The optional format-assertion vocabulary is unsupported. Content keywords do not decode embedded data, and `default` never fills missing values. Check dates, addresses and encoded content in application code when those checks matter.
- Patterns use bounded PCRE2 matching with ECMAScript compatibility rules. Advanced constructs and Unicode property names can differ from JavaScript. Check patterns at compilation and handle [resource-limit errors](guide.md#patterns-and-limits) separately from invalid data.
- `first_error` reports one failure. A failing `anyOf` or `oneOf` identifies the tested value as a whole, without a list of rejected branches. Use `is_valid` when you only need the decision.

## Build

Add `//lib/jsonschema:rattle_jsonschema`, `//lib/json:rattle_json` and `@rattle//library/std` to `deps`. Set `proved = False` and include `cc_deps = []` on the executable or test. The validator uses [`rattle_pcre2`](../pcre2/README.md#share-limits-across-searches) internally. Install the 8-bit PCRE2 development library with Unicode support, version 10.34 or newer.

See [deriving a schema](derive/README.md) for typed records and [the validation guide](guide.md) for reference resolution, pattern compatibility, limits and the upstream test suite.
