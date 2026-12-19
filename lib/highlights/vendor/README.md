# Pierre Highlights 0.7.0

`highlights.wasm` is the unmodified `dist/highlights.wasm` from
`@pierre/highlights` 0.7.0, as distributed in
[Rune at 95bb1eb](https://github.com/anomalyco/rune/tree/95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415/crates/rune-highlights/vendor).
Its SHA-256 is `522209e3b15305ec34483a671a7b6771f3597460aff473048b64dd7377f0c4d4`.
`LICENSE-APACHE` is the package license. The aliases and capture names
in `src/langs.rt` derive from `languages.js` and `token-types.js`.

The build verifies the digest before reading any sections. It translates
the fixed integer, lane and memory instructions into a private Rattle
crate. The generated image changes six embedded fence IDs to plain text
after validating all alias buckets. This keeps nested Markdown, MDX and
Org fences consistent with direct lookup. The two Unicode identifier
imports use the regex library's Unicode properties. The three external
lexer hooks return zero.

For an update, review the module, license, catalog and disabled cases
together. Verify the exported live document ABI, the compiled query graph,
the record layout and the complete alias table. Update the digest only
after review. Run the native and upstream comparison suites described
in the parent guide.
