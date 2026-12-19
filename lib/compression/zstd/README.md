# rattle_zstd

```rattle
#![dialect(Rust)]

use rattle_zstd::{Result, compress, decompress_exact};

fn main() -> Result<()> {
    let original = b"layer one\nlayer two\n";
    let frame = compress(original)?;
    assert_eq!(decompress_exact(&frame, original.len())?, original);
    Ok(())
}
```

Add `//lib/compression/zstd:rattle_zstd` and `@rattle//library/std` to
`deps`. The codec is written in Rattle. It uses [rattle_xxhash](../../digest/xxhash/README.md)
for content checksums. No system codec is needed by consumers. The [DEFLATE family](../README.md)
uses the same buffer and stream vocabulary and links separately.

## Choose the frame boundary

| API | Contract |
| --- | --- |
| `decompress(wire, max_bytes)` | Concatenate standard frames and skip bounded metadata under one output budget. |
| `decompress_single(wire, max_bytes)` | Require one standard frame and reject trailing bytes, including another frame. |
| `decompress_exact(wire, expected_bytes)` | One standard frame whose output must match a known length, such as a KTX2 mip level. |
| `Header::parse(wire)` | Inspect the first header and its byte length without allocating a window. |

Every decoder requires an output budget. `DecodeOptions::new(max_bytes)`
also limits the advertised window to 128 MiB, the total number of frames
and blocks to 1,048,576 each, and skipped payloads to 64 MiB in total.
Use `max_window`, `max_frames`, `max_blocks` and `max_skippable_bytes` to
change those limits. The history grows with actual decoded bytes. Skipped
payloads are discarded as they arrive. `skippable_frame(id, data)` accepts
IDs from 0 through 15.

## Stream data

Run [the streaming example](examples/stream.rt) with
`bazelisk run //lib/compression/zstd:stream`.

- `encoder(writer, Level::Balanced)?` accepts `push` or `Write`. A flush
  finishes the pending block while retaining history. Call `finish()?`
  to write the final block and checksum, flush and recover the writer.
  Dropping an encoder performs no I/O.
- `decoder(reader, max_bytes)` reads concatenated frames from a `BufRead`
  source. Use `Read`, `BufRead`, borrowed `next_chunk()?` or `collect()?`.
  For one embedded frame, use `single_decoder(reader, limit)`.
  Call `finish()?` to validate the rest and recover the reader. Output is
  provisional until EOF or successful completion.
- `incremental(max_bytes)` accepts fragments. Drain each
  fragment until `next_chunk` returns `None`, then call `finish` at EOF.
  `single_incremental(max_bytes)` stops at one frame and leaves any suffix
  in the final fragment. Check `at_frame_boundary()` after draining.

```rattle
#![dialect(Rust)]

use rattle_zstd::{Result, compress, incremental};

fn main() -> Result<()> {
    let frame = compress(b"three bytes per packet")?;
    let mut stream = incremental(1024);
    let mut output = Vec::new();
    for mut packet in frame.chunks(3) {
        while let Some(chunk) = stream.next_chunk(&mut packet)? {
            output.extend_from_slice(chunk);
        }
    }
    stream.finish()?;
    assert_eq!(output, b"three bytes per packet");
    Ok(())
}
```

## Encoding and dictionaries

`compress` uses `Level::Balanced` and emits a content size and checksum.
Choose another strategy with `compress_with(bytes, level)`. A streaming encoder
omits the unknown content size. `EncodeOptions` controls checksums and
compression level. `Stored` writes raw blocks. `Fast` uses a single match
candidate and predefined or single-symbol sequence tables. `Balanced` adds
adaptive FSE and Huffman coding. `Best` searches longer chains with one
position of lookahead.

Use `Dictionary::raw(bytes)` for a shared history prefix or
`Dictionary::parse(bytes)?` for a formatted dictionary. Pass it with
`.dictionary(dict)` on both options types. Clones borrow the same bytes and
share parsed tables. A frame with a nonzero dictionary ID requires a
matching dictionary. A frame without an ID uses the explicitly supplied
dictionary, if any. No automatic dictionary retrieval occurs.

## Caveats / Unsupported

The encoder uses a 128 KiB match window and up to that much dictionary
history. It can read trained dictionaries but does not train them.
Compression levels are local strategies and do not imply byte-for-byte
agreement with another encoder. Use a separate decoder per dictionary when
a stream switches IDs. Legacy, magicless and seek-table indexing formats
are unsupported. Random access and multithreaded encoding are outside this
package.

## Format and tests

The implementation and numeric tables follow
[RFC 8878, sections 3–5](https://www.rfc-editor.org/rfc/rfc8878.html#section-3)
and the [Zstandard format description](https://github.com/facebook/zstd/blob/v1.5.7/doc/zstd_compression_format.md).
See [LICENSE-IETF](LICENSE-IETF) for the numeric code tables.
The Linux interoperability test uses the system reference implementation.
Run `bazelisk test //lib/compression/zstd:all` with `libzstd.so.1` available
for two-way interoperability, dictionary and fragmented-input checks.
