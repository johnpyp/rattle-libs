# Upstream compatibility tests

Run the local Rattle unit tests and public examples from the repository root.

```sh
bazelisk test //lib/regex/...
```

## Reproduce a single case offline

The probe accepts one tab-separated case per line. The first request
matches `foo(\d)` against `foo9`. The second asks which of `foo` and
`bar` match the same input.

```sh
bazelisk build //lib/regex/corpus:check
{
  printf 'tu\t10\t10\t0\t4\t666f6f39\t666f6f285c6429\n'
  printf 'tus\t10\t10\t0\t4\t666f6f39\t666f6f\t626172\n'
} | bazel-bin/lib/regex/corpus/check
```

The first line of output, `[[[0, 4], [3, 4]]]`, contains the byte ranges
of the whole match and its first capture. The second, `[0]`, identifies the
first pattern. This is a test protocol for [generated cases](check.py).
Use the [library API](../README.md) for application input.

## Check bounded captures

`bazelisk test //lib/regex/corpus:bounded_test` sends patterns and byte
offsets to a [native Rattle probe](bounded.rt). The [Python oracle](bounded.py)
checks leftmost-first matches, absolute spans for every capture, unset groups,
lookaround, case-insensitive backreferences, atomic groups and possessive
repetition on their shared syntax. The native suite separately checks
variable-length lookbehind, Unicode simple folding, byte mode, cancellation
and resource exhaustion. Python is a test dependency only.

## Run the upstream suites

For the upstream suite, supply the original
[regex 1.13.2 archive](https://static.crates.io/crates/regex/regex-1.13.2.crate).
The runner checks its Cargo SHA-256 digest before reading test files. It
requires Python 3.11+ and the repository's normal Bazel toolchain.

```sh
archive="$(mktemp)"
curl -fsSL https://static.crates.io/crates/regex/regex-1.13.2.crate -o "$archive"
python3 -B lib/regex/corpus/upstream.py "$archive"
rm "$archive"
```

`upstream.py` creates a temporary Bazel package containing the upstream
`misc`, `regression`, `regression_fuzz`, `replace` and `searcher` suites.
It adapts imports, the crate name and capture indexing for Rattle, enables
Unicode and runs the ignored large-repeat regression.
It also compiles every upstream Rust documentation example. The string
`Pattern` example uses Rattle's `re.pattern(hay)` adapter. The runner
targets a 64-bit host, including the size-limit cases guarded by Rust's
`cfg!`. No fetched source is added to the repository.

Expected results are 62 ordinary integration tests, 240 ordinary
documentation examples and four expected panics in isolated processes
(two indexing errors and two invalid pattern macros).

`check.py` feeds the upstream TOML fixtures to the [Rattle probe](src/main.rt).
It compares compilation, match spans, capture groups and matching set IDs.
For each compiled single pattern it also checks that the ordinary and
cancellable range searches agree when the callback never requests a stop.

| Fixtures | Count |
| --- | ---: |
| Text regex | 929 |
| Bytes regex | 113 |
| Text sets | 50 |
| Bytes sets | 7 |
| Additional ranges and anchored searches | 49 |
| Total exercised | 1,148 |

## Caveats / Unsupported

The loader excludes the separate regex-lite suite. Another 50 fixtures
exercise lower-level automata modes, including earliest, overlapping span
and ordered multi-pattern searches outside the public regex API. The
runner prints these separately.

Upstream fixtures exercise completed searches. Local
[cancellation tests](../src/control/tests.rt) check interruption during a
scan and verify that it discards tentative matches. They impose no timing
threshold.

The [Unicode tables](../unicode/README.md) have a separate offline
generator and regression suite.
