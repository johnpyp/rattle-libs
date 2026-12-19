# Search compatibility checks

Run `bazelisk test //lib/search/... //examples/ripgrep:all` for the core, I/O,
linear and bounded matchers, CLI and generated command reference. Coverage
includes short and interrupted reads, binary conversion, context windows,
cross-line replacements, empty matches, syntax validation and budget errors.
The [context test](src/tests.rt) also checks every six-line arrangement
against direct window membership.

## Check a command against a reference

Use a separate ripgrep 16.0.0 reference. The [command harness](../../examples/ripgrep/README.md)
exercises traversal, output and command options beyond this library.

```sh
bazelisk build //examples/ripgrep:rg
search=bazel-bin/examples/ripgrep/rg
python3 examples/ripgrep/tests/upstream.py "$search"
python3 examples/ripgrep/tests/compare.py "$search" /usr/bin/rg --bounded --strict
python3 examples/ripgrep/tests/compare.py "$search" /usr/bin/rg --seed 17 --cases 2500 --verbose
python3 examples/ripgrep/tests/printing.py "$search" /usr/bin/rg
```

The upstream runner uses the pinned integration harness without optional
features. Its `regression::r2480` expects `-e ')('` to match every line.
A generated grouping in that command turns the malformed pattern into
`(?:)()`. The Rattle command rejects the unmatched parentheses with exit
status 2. It also checks expressions before adding scopes for `-w`, `-x`
or repeated `-e`. To match a literal `)(`, use `-F`.

## Observed results

One Linux x86-64 run against ripgrep 16.0.0 produced these results.

| Check | Agreed | Total |
| --- | ---: | ---: |
| Unmodified upstream integration tests | 384 | 385 |
| Lookaround, references, atomic groups, possessive repetition and match offsets | 180 | 180 |
| Printer cases, including JSON, hyperlinks and color, seed 73328 | 5,608 | 5,608 |
| Randomized commands, seed 17 | 2,470 | 2,500 |

In the randomized set the reference aborted twice on inverted context
with `-C1 -m1`. Seven differences were parse diagnostics. The other 21
involved `-P`, with 13 stdout differences and eight exit-status differences.

## Interpret comparisons

The randomized checks compare exit status, stdout and stderr after parsing
JSON and removing elapsed times. A reference abort is counted separately.
Parse diagnostics show the supplied expression without an extra scope.
With `-P`, the reference uses its own engine. In Rattle this spelling
selects [bounded native regex](regex/README.md#match-repeated-text-and-lookaround).
Expect differences in accepted syntax, smart case, malformed UTF-8, empty
matches and trailing line anchors. Check changes to a specific behavior
with [matcher cases](regex/src/bounded/tests.rt) and
[command cases](../../examples/ripgrep/tests/commands.py).

These checks sample behavior. They do not establish equivalence or formal
correctness.
