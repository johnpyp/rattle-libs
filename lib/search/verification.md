# Search compatibility checks

Run `bazelisk test //lib/search/...` for the core, I/O, native regex and PCRE2
suites. The 53 tests cover short reads, interrupted reads, binary conversion,
bounded input, context windows, cross-line replacements, empty matches,
matcher validation, error propagation and sink ordering. The
[context test](src/tests.rt) also checks every six-line match arrangement
against direct window membership.

For integration testing, use [the command harness](../../tools/ripgrep/README.md)
with a distinct ripgrep 16.0.0 reference. These checks include file traversal,
matching, reporting and command options beyond this library.

```sh
bazelisk build //tools/ripgrep:rg
search=bazel-bin/tools/ripgrep/rg
python3 tools/ripgrep/tests/upstream.py "$search"
python3 tools/ripgrep/tests/upstream.py --native-only "$search"
python3 tools/ripgrep/tests/compare.py "$search" /usr/bin/rg --seed 17 --cases 2500 --verbose
python3 tools/ripgrep/tests/compare.py "$search" /usr/bin/rg --seed 81 --cases 12500 --verbose
```

The port passed 385 tests with the upstream PCRE2 suite enabled and 385
in the native-only run. The randomized command checks compared exit status,
stdout and stderr after parsing JSON and removing elapsed times.

| Seed | Comparisons | Agreed | Reference aborted | Other differences |
| --- | ---: | ---: | ---: | ---: |
| 17 | 2,500 | 2,498 | 2 | 0 |
| 81 | 12,500 | 12,496 | 3 | 1 |

All five reference aborts involved `-v -C1 -m1`. The Rattle command
returned results. The one other difference is reproducible with a
malformed UTF-8 record in a regular file.

```sh
file=$(mktemp)
printf 'a\377\n' >"$file"
/usr/bin/rg --no-config -P -w --count-matches 'o?' "$file"
"$search" --no-config -P -w --count-matches 'o?' "$file"
rm -- "$file"
```

With PCRE2 10.45 and JIT enabled, the reference reported one match and
exited 0. The port reported no matches and exited 1. Its
[PCRE2 binding](../pcre2/src/ffi.rt) uses the interpreter for tolerant UTF
subjects ending inside malformed text. This avoids relying on JIT behavior
for empty word boundaries there. Results can vary across PCRE2 builds.

These checks sample behavior. They do not establish full equivalence or
formal correctness.
