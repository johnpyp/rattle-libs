# Check Mermaid compatibility

From the repository root, build the public-API probe, install the development-only reference parser, and compare the renderings.

```sh
bazelisk build //lib/mermaid/interop:inspect
npm ci --prefix lib/mermaid/interop --ignore-scripts
python3 -B lib/mermaid/interop/check.py bazel-bin/lib/mermaid/interop/inspect \
  --download --gallery "$HOME/.cache/mermaid/e2e-13d747ff" --graphs 1024 \
  --widths 1 2 3 4 7 8 10 12 16 20 24 32 40 60 80 100 120 160 220
```

Omit `--download` to rerun offline. The [manifest](corpus.sha256) pins 73 corpus files from [upstream](https://github.com/mermaid-js/mermaid/tree/13d747ff239f31baa2236df0cd7bdcd158704d9c/packages/conformance/corpus). The gallery has a separate aggregate checksum. `--graphs-only` exercises seeded graphs without either corpus. Use `--report /tmp/check.jsonl` to save the differences.

The [reference](oracle.mjs) accepts 5,412 conformance cases, 3,799 examples and 1,024 generated graphs in this run. The 194,465 checks compare one-shot text with a retained document’s ANSI output after stripping styles. Each row must match its joined spans, and the joined rows must reproduce the plain text. The probe also checks widths, control characters and empty results. For flowcharts it checks both graph entry points, then compares available upstream IDs, groups and directed edges with multiplicity. Generated cases check visible labels. No reference JavaScript runs in the library or TUI.

## Caveats / Unsupported

Passing the sample set establishes coverage of these inputs. It cannot establish visual quality, exhaust the grammar or verify every routing decision. Browser layout and interaction are out of scope. See [library limits](../README.md#caveats--unsupported).
