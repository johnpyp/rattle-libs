# rattle_metadata

```rattle
#![dialect(Rust)]
use rattle_json::json;
use rattle_metadata::{matches, merge};

fn main() {
    let current = json!({"editor":{"folder":"docs","draft":true}});
    let saved = merge(&current, &json!({"editor":{"draft":null,"line":5}})).unwrap();
    assert!(matches(&saved, &json!({"editor":{"folder":"docs"}})));
    assert_eq!(saved, json!({"editor":{"folder":"docs","line":5}}));
}
```

Add `//lib/metadata:rattle_metadata`, `//lib/json:rattle_json` and `@rattle//library/std` to your target. Run the [example](examples/src/main.rt) with `bazelisk run //lib/metadata/examples:editor`.

`validate` accepts a complete object of up to 8 KiB encoded as compact UTF-8 JSON. `merge` checks that limit after applying JSON Merge Patch. A null current value starts empty. A null patch returns `{}`. Use `request.field("metadata")` to distinguish an omitted patch from a reset.

`matches` checks a literal subset at each object level. Arrays and scalar values compare exactly. An empty filter accepts missing metadata. Inside a filter, null requires an explicit null. Every key is literal, including dots, slashes and dollar signs.

## Update a saved view without losing other settings

An absent `metadata` member keeps the saved view. A nested null removes one key. A top-level null clears the whole object. The patch replaces the column list in one operation and leaves the sort order alone.

```rattle
#![dialect(Rust)]

use rattle_json::{Json, json};
use rattle_metadata::{matches, merge, validate};

fn update(saved: &Json, request: &Json) -> Result<Json, String> {
    match request.field("metadata") {
        Some(patch) => merge(saved, patch),
        None => Ok(saved.clone()),
    }
}

fn main() -> Result<(), String> {
    let saved = json!({"view":{"columns":["name","date"],"sort":"name","pin":true}});
    validate(&saved)?;
    let request = json!({"metadata":{"view":{"columns":["size"],"pin":null}}});
    let changed = update(&saved, &request)?;

    assert_eq!(changed, json!({"view":{"columns":["size"],"sort":"name"}}));
    assert!(matches(&changed, &json!({"view":{"sort":"name"}})));
    assert!(!matches(&changed, &json!({"view":{"pin":null}})));
    assert_eq!(update(&saved, &json!({}))?, saved);
    assert_eq!(update(&saved, &json!({"metadata":null}))?, json!({}));
    Ok(())
}
```

Use `validate` when accepting a complete object and `merge` when accepting a patch. Save the returned value only on success. The original object remains available if the edited result exceeds the limit.

## Caveats / Unsupported

- `merge` accepts only objects or null at the top level. A null member deletes its key. Arrays are replaced in full. `validate` permits explicit null members in a complete object.
- `matches` returns false for a non-object filter. It supports no path expressions, comparison operators or wildcards.
- The 8 KiB limit applies to validated objects and merge results. Callers handle size limits on incoming patches and filters.
