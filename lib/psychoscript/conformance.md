# Comparing the interpreter with PsychoScript

Run `bazelisk test //lib/psychoscript/...` for the self-contained tests,
including the session example, a small independent recording set, and the
[flow contracts and mutation tests](flow/README.md).

The larger comparisons read a separate checkout of
[anomalyco/psychoscript at e51492a](https://github.com/anomalyco/psychoscript/tree/e51492a4010f5341ea0786803a53aeaa5a9eec96).
Set `UPSTREAM` to that checkout and run each command from the repository root.

```sh
python3 -B lib/psychoscript/corpus/upstream.py "$UPSTREAM"
python3 -B lib/psychoscript/corpus/upstream.py "$UPSTREAM" --typescript
python3 -B lib/psychoscript/corpus/upstream.py "$UPSTREAM" --language
python3 -B lib/psychoscript/corpus/upstream.py "$UPSTREAM" --sum-oracle
```

## Results

| Inputs | Direct | Checkpoint | Agreement between modes |
| --- | ---: | ---: | ---: |
| JavaScript programs in `rust/conformance/cases` | 446/447 | 446/447 | 447/447 |
| TypeScript parity table, including JavaScript controls | 36/36 | 36/36 | 36/36 |
| Literal language assertions from ten test files | 266/266 | 266/266 | 266/266 |
| Individual sums compared with exact arithmetic | 814/814 | 814/814 | 814/814 |

**The first command exits with a failure for `std-sum-precise`.** The
comparison deliberately reports every difference. The recording expects
`-1.0000000000000002` for `Math.sumPrecise([-1])` and `-Infinity` for
`Math.sumPrecise([-Number.MAX_VALUE])`. Rattle keeps the exact finite inputs
`-1` and `-1.7976931348623157e+308`. In total 256 of the 814 result strings
in this recording differ.

The independent `--sum-oracle` check instruments an in-memory copy of that
program. It captures the input and result bits using guest `DataView`,
sums the actual binary64 inputs as exact Python fractions and rounds once
to binary64. It checks overflow and signed zero and introduces a host wait
partway through the run. The published recording stays unchanged.

## What the comparison checks

The driver verifies a pinned SHA-256 digest for each input suite and writes
a temporary Bazel test package. Only the Rattle interpreter runs the extracted
guest programs. The library has no dependency on Python, the upstream
checkout or either upstream implementation.

- Direct mode starts a fresh interpreter. Checkpoint mode restores the
  initial state, each host handoff and the terminal state. At every stop
  it checks the outstanding calls, response, step count and heap charge
  again after restore. The TypeScript suite also exercises separately
  compiled code. Use `--mode direct`,
  `--mode checkpoint` or `--filter async` to narrow a run.
- Each test compares JSON results recursively, treating numbers as binary64,
  and checks captured logs. Uncaught failures must match the diagnostic
  kind. The TypeScript table also checks the first message line and UTF-16
  location where supplied. The two modes must agree on the whole response.
- The language suite extracts 194 literal assertions and 72 string and
  regular expression vectors without evaluating the test modules or their
  expected-value expressions. These include upstream adaptations covered by
  the [Test262 license](https://github.com/anomalyco/psychoscript/blob/e51492a4010f5341ea0786803a53aeaa5a9eec96/test/test262/LICENSE.test262).
- The fixture host supplies fixed echo, upload, failure and status replies.
  Its deterministic bytes exercise Web Crypto lengths and view aliasing only.
  Benchmark programs use larger limits than ordinary runs, including a
  256 MiB logical heap, 64 MiB checkpoints and 50 million steps. The
  default checkpoint limit remains 16 MiB. The test profile lives in
  `corpus/src/main.rt` in the repository.

## Coverage limits

The results apply to the selected fixtures and host replies. They exclude
other upstream SDK suites, full Test262, real providers and external module
loaders. See [runtime limits and host responsibilities](README.md).

String operations preserve isolated UTF-16 units. Locale comparison covers
deterministic root, English, German, Spanish and Swedish rules. Locale
formatting and date parsing are narrower than browser implementations.

Regular expressions use the linear engine for ordinary patterns. The
extended matcher handles lookarounds, capture backreferences and UTF-16
boundaries with step and storage charges. It caps patterns at 64 KiB, group
and class nesting at 64, active assertions at 24 and Unicode property
operands at 128. Full Unicode set strings, emoji properties of strings and
exact Unicode case folding remain incomplete. Pattern compilation has size
bounds and can run between cancellation checks.
