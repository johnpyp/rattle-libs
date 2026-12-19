# Matching paths

A glob matches the entire input. Paths are byte strings with `/` as a Unix
directory separator. Matching never canonicalizes a path, performs I/O,
validates UTF-8 or treats leading dots specially.

| Syntax | Meaning |
| --- | --- |
| `?` and `*` | One byte, or zero or more bytes. By default these can cross `/`. |
| `**/a` | `a` at any depth, including the root. |
| `a/**/b` | `a/b` or any number of intermediate directories. |
| `a/**` | Descendants of `a`. The slash is required. |
| `[0-9]`, `[!x]`, `[[:alpha:]]` | Byte range, complement and ASCII class. |
| `{a,b,{c,d}}` | Alternatives, nested up to 100 levels. |

`Glob::new` uses defaults. The `GlobBuilder` switches are independent.

- `literal_separator(true)` excludes `/` from single-component wildcards
  and bracket expressions. Recursive wildcards still cross components.
- `case_insensitive(true)` folds ASCII including ranges and classes.
- `empty_alternates(true)` lets `v{1,}` match both `v1` and `v`.
- `allow_unclosed_class(true)` treats a missing closing bracket as literal.
- `backslash_escape(false)` preserves a backslash literally. `escape` wraps
  wildcard characters in bracket expressions and leaves backslashes intact.

```rattle
use rattle_glob::{escape, GlobBuilder, ErrorKind};

let name = r"draft\[v2]*?";
let pattern = escape(name);
let exact = GlobBuilder::new(&pattern).backslash_escape(false).build().unwrap();
assert!(exact.is_match(name));

let error = GlobBuilder::new("[z-a]").build().unwrap_err();
assert_eq!(error.kind(), &ErrorKind::InvalidRange('z', 'a'));
assert_eq!(error.glob(), Some("[z-a]"));
```

## Sets and reuse

`GlobSet::new` accepts owned or borrowed patterns. `GlobSetBuilder::build`
snapshots its contents, and `GlobSet::add` extends a set directly. Duplicate
patterns retain separate indices. `matches_all` is true for an empty set and
`is_match` is false. Use `matches_into` to clear and refill a result buffer.
Every query also accepts a prepared path through its `*_candidate` variant.
For ordered rules, `last_match_where(&file, |id| enabled[id])` combines
selection and matching without allocating a result list. The predicate
may run in any order, so keep it free of side effects.

```rattle
use rattle_glob::{Candidate, Glob, GlobSet, Scratch};

let set = GlobSet::new([
    Glob::new("**/[[:alpha:]]*.c").unwrap(),
    Glob::new("*.h").unwrap(),
]).unwrap();
let mut memory = Scratch::new();
let mut hits = Vec::new();

let path = Candidate::from_bytes(b"\xff/src/main.c");
set.matches_with(&path, &mut hits, &mut memory);
assert_eq!(hits, vec![0]);
set.matches_with(&Candidate::new("LICENSE"), &mut hits, &mut memory);
assert!(hits.is_empty());
```

Clones share immutable compiled patterns. A `Candidate` borrows its input
and computes its final component and extension once. Keep a `Scratch` per
worker to reuse the state lists across matches. Literal names and
single-star globs require no matcher allocation. More complex patterns use
a Thompson NFA with work bounded by pattern size times input length.
Brace alternatives compile to branches without Cartesian expansion.
Larger sets index exact paths, file names, required extensions and literal
edge bytes, then verify each candidate with its compiled pattern.

## Interoperability

`Glob::glob()` returns the source spelling. `Glob::compile_matcher` returns
a cheap handle to the same program. `Glob::regex()` exports an anchored
globset-style byte regex. If you send it to a regex engine, enable
dot-matches-newline and byte mode to preserve filename semantics.

As in globset, a literal basename rule such as `**/..` in a set skips the
parent component. A pattern like `**/[.][.]` can still match its bytes.
A direct `Glob` or `GlobMatcher` works on raw bytes. No Windows separator
normalization or automatic path cleaning is performed.

```sh
bazelisk test //lib/glob/...
python3 lib/glob/tests/upstream.py /path/to/ripgrep-16.0.0
```

The second command checks pinned source hashes, translates the public Unix
behavior tests in a temporary directory and runs 252 cases against the
Rattle library. It omits private Rust parser-token and optimizer inspection.
Native tests also check buffer reuse, invalid UTF-8, indexed versus direct
matching, typed errors and optional Serde round trips.
