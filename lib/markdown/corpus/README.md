# Verification and source data

Run `bazelisk test //lib/markdown/...`. The tests are offline. They serialize the same events consumed by the terminal and compare the result with upstream HTML.

| Input | Coverage |
|---|---|
| [CommonMark 0.31.2](https://spec.commonmark.org/0.31.2/spec.json) | All 652 examples |
| [GitHub Flavored Markdown 0.29](https://github.github.com/gfm/) | All 24 examples marked as extensions, including both checkbox examples |
| [cmark-gfm implementation cases](https://github.com/github/cmark-gfm/blob/7fe8904ee31fa24b772ae565c4908b1394850de6/test/extensions.txt) | 27 non-footnote cases, including a malformed-address case with no HTML expectation |

The 676 specification examples also run byte by byte and at every possible single split. The implementation cases enable single-tilde strikeout and normalize the checkbox attribute order and closing slash. The published GFM examples compare byte for byte. Extra tests cover malformed UTF-8, CRLF boundaries, terminal controls, nested lists, table resizing, reference amendments, long open fences and preview work.

The test data in `src/tests/*.txt` adapts examples from John MacFarlane’s [CommonMark specification](https://spec.commonmark.org/0.31.2/), the [GitHub Flavored Markdown specification](https://github.com/github/cmark-gfm/blob/7fe8904ee31fa24b772ae565c4908b1394850de6/test/spec.txt) and Yuki Izumi’s cmark-gfm extension tests. These fixtures are distributed under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/). The generator extracts examples, records their identifiers and substitutes visible symbols for line endings, tab characters and empty fields.

## Refresh

```sh
python3 lib/markdown/corpus/generate.py --check
```

The [generator](generate.py) verifies SHA-256 digests before transforming files. Pass `--source DIR` for a local copy of the seven inputs named in `FILES`. Omit `--check` to update the checked-in fixtures and tables.

- [WHATWG named character references](https://html.spec.whatwg.org/entities.json) under the [WHATWG notice](../LICENSE-WHATWG).
- [gemoji aliases](https://github.com/github/gemoji/blob/fadaeaf1f1a9be82b321316a6c5502e43138b2f6/db/emoji.json) under the [MIT license](../LICENSE-GEMOJI).
- [Unicode 17.0 case folding and character properties](https://www.unicode.org/Public/17.0.0/ucd/) under the [Unicode License v3](../LICENSE-UNICODE).
