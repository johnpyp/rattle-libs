# Sources and licenses

This native Rattle port follows [Rune](https://github.com/anomalyco/rune/tree/95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415) at `95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415`. Code and tests come from `crates/rune-font`, with character properties from `crates/rune-unicode`. Copyright © 2026 Anomaly. See the [MIT license](../LICENSE).

The character property tables retain their Unicode 17.0.0 data notices. The Universal Shaping Engine [category table](src/ot/complex/use_shaper/table.rt) follows Rune’s Unicode 18.0.0 inputs and Microsoft overrides. The [Arabic joining table](src/ot/complex/arabic.rt) uses Unicode ArabicShaping data. Canonical composition and decomposition share the local [Unicode normalizer](../../normalization/README.md). See the [Unicode License v3](../../normalization/LICENSE-UNICODE).

## Test fonts

The test-only fixtures encode the following unmodified upstream files as base64. The digests are SHA-256 of the decoded bytes. Production code receives all font data from its caller.

| File in the pinned Rune tree | SHA-256 |
| --- | --- |
| `crates/rune-text-fonts/assets/Inter-Regular.ttf` | `40d692fce188e4471e2b3cba937be967878f631ad3ebbbdcd587687c7ebe0c82` |
| `crates/rune-text-fonts/assets/Inter-Medium.ttf` | `97ad806f526e41546d46365bb3a393145f75b7b1568913db74549ad8b8dba872` |
| `crates/rune-text-fonts/assets/Inter-SemiBold.ttf` | `78a843fade9d4612a5567302fb595b56976eb5fcebf4fea5a5912d638bafcde3` |
| `crates/rune-text-fonts/assets/IBMPlexMono-Regular.ttf` | `fe11304a5fe956d5744e9b6a246cc83d90425245e75a62230044966ca96a7f50` |
| `themes/opencode/assets/fonts/InterVariable.ttf` | `0be2399ea925f1f83ff974764761da9860ec50742ed29a5d4c1ffd0c5c7ac3a8` |
| `www/public/fonts/geist.ttf` | `390098231de8e2828bec8da57a21e84db81c61813b14f28c52781edb25ddec1b` |

All six fonts use the SIL Open Font License 1.1. The shared static faces carry the [Inter license](../text/fonts/LICENSE.Inter), [Plex license](../text/fonts/LICENSE.IBMPlexMono) and [Plex notice](../text/fonts/NOTICE.IBMPlexMono). The variable fixtures carry the [Inter license](fixtures/LICENSE.Inter) and [Geist license](fixtures/LICENSE.Geist).
