# Schema resolution and validation limits

[Quick start](README.md)

## Dialect and semantics

An absent `$schema` selects [draft 2020-12](https://json-schema.org/draft/2020-12/schema). An explicit declaration must be `https://json-schema.org/draft/2020-12/schema` with an optional trailing `#`. Compilation rejects unsupported dialects and unknown required vocabularies. The validator checks [validation keywords](https://json-schema.org/draft/2020-12/json-schema-validation) and [core applicators](https://json-schema.org/draft/2020-12/json-schema-core) directly. It does not load custom metaschemas.

| Area | Behavior |
| --- | --- |
| Values | Boolean schemas, `type` unions, `const`, `enum` and deep equality. Object key order is immaterial. |
| Numbers | Exact decimal comparison and `multipleOf`, including large coefficients and scientific notation. `1`, `1.0` and `10e-1` are equal integers. The [JSON integer codecs](../json/guide.md#exact-numbers-and-output) still require integer spelling when decoding into a machine integer. |
| Strings | Lengths count Unicode scalar values. `pattern` and `patternProperties` search within strings. Use `^` and `$` to match the whole string. |
| Objects | Property counts, `required`, `dependentRequired`, `dependentSchemas`, `properties`, all matching `patternProperties`, `propertyNames`, `additionalProperties` and `unevaluatedProperties`. |
| Arrays | Lengths, `uniqueItems`, `prefixItems`, `items`, `contains` with matching counts and `unevaluatedItems`. |
| Composition | `allOf`, `anyOf`, `oneOf`, `not` and `if`/`then`/`else`. The unevaluated keywords see annotations from successful branches and references at the same instance location. |
| Metadata | `format` uses annotation semantics. Defaults do not change the instance. Content keywords do not decode or execute the contents. Unknown keywords are annotations. Applications can enforce formats and domain rules separately. |

### Locating a violation

`Validator::first_error` returns a `Violation` with the failed keyword and an RFC 6901 JSON Pointer. Only the first failure is returned. A property named `a/b~c` becomes `/a~1b~0c`. For `required` and `dependentRequired`, the pointer identifies the containing object and `missing_property` names the absent key. An invalid additional property points to that property.

A failing `anyOf` or `oneOf` points to the whole value tested against the alternatives. Errors inside rejected alternatives, `not`, `if` conditions and candidate `contains` matches stay local to the branch. An evaluation failure such as a resource limit always propagates.

### Local references

`$ref` and `$dynamicRef` can refer to the root, JSON Pointers, `$anchor` and `$dynamicAnchor`. The validator percent-decodes a fragment before interpreting pointer escapes. Relative URI references resolve against the closest enclosing `$id`. It indexes embedded resources and known subschema locations, including `$defs` and legacy `definitions`. A reference into arbitrary example data or metadata fails. Recursive properties and items are supported.

There is no network or filesystem resolver. If a trusted caller has several local documents, `Validator::with_resources(&schema, &documents)` accepts a `BTreeMap<String, Json>` keyed by absolute retrieval URI. Retrieval names and canonical `$id` values share a registry scoped to that validator. Use `Validator::new` for a self-contained schema.

### Patterns and limits

Patterns use [PCRE2](https://www.pcre.org/current/doc/html/pcre2api.html) in UTF-8 mode with ECMAScript-style character classes, line terminators and end anchors. Use portable expressions. PCRE2 and JavaScript can differ on advanced constructs and Unicode property names. The validator rejects unsupported syntax, recursive subroutines, backtracking control verbs and malformed patterns before validation.

The validator compiles each distinct expression once with [`rattle_pcre2`](../pcre2/README.md#share-limits-across-searches). A validation call shares one matching budget across `pattern` and `patternProperties`, including referenced schemas and unsuccessful branches. The interpreter checks thread CPU time every 128 [automatic callouts](https://www.pcre.org/current/doc/html/pcre2callout.html) and at the end of each search. Exhaustion returns an error even inside `not`.

| Resource | Default ceiling |
| --- | --- |
| Schema plus supplied resources, and separately each instance | 262,144 values, depth 128, 32 MiB of keys, strings and number spellings |
| Schema index | 16,384 subschemas and 1,024 resources. URI references, resolved resource names and anchors are bounded to 4,096 bytes. |
| Evaluation | 128 active schema frames, 1,000,000 work units, 64 MiB of repeated text reads, 16,000,000 decimal division units |
| Compared numbers | 4,096 bytes of number spelling and a signed 32-bit exponent. Powers of ten are kept symbolic. |
| Compiled patterns | 256 distinct patterns per schema set, 4,096 source bytes, 32 KiB after translation, 64 KiB compiled and 64 levels of parentheses per pattern |
| Matching | PCRE2 limits of 100,000 match operations per starting position, depth 512 and 1 MiB of backtracking storage. Each validation has 2,000,000 automatic callouts and a sampled 100 ms thread CPU budget for matching. |

The limits apply to in-memory values. Use [bounded JSON parsing](../json/guide.md#choose-a-budget) when reading files or network data.

## Tests

```sh
bazelisk test //lib/jsonschema/...
```

For the external corpus, use the [JSON Schema Test Suite at b529d5f](https://github.com/json-schema-org/JSON-Schema-Test-Suite/tree/b529d5fbf5e200f4723c3a7f895ca1e8aeb07572/validation/tests). Keep that checkout outside this repository. Set `JSON_SCHEMA_TEST_SUITE` to the absolute path to its root.

```sh
bazelisk run //lib/jsonschema/corpus:check -- "$JSON_SCHEMA_TEST_SUITE/validation/tests"
```

The [runner](corpus/src/main.rt) selects 2020-12 cases with annotation semantics, using only fixture-supplied documents for external references. At that revision it checks 1,355 standard cases and 123 optional cases for decimals, overflows, Unicode, ECMAScript patterns and dynamic references. Three custom-dialect groups are checked separately for explicit rejection. Their seven instances are excluded from the pass count.
