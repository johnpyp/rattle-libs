# rattle_compression

```rattle
#![dialect(Rust)]

use rattle_compression::{Result, gzip};

fn main() -> Result<()> {
    let wire = gzip::compress(b"hello, world")?;
    assert_eq!(gzip::decompress(&wire, 1024)?, b"hello, world");
    Ok(())
}
```

Add `//lib/compression:rattle_compression` to `deps`. The library uses only the Rattle standard library. Run the [streaming example](examples/gzip.rt) with `bazelisk run //lib/compression/examples:gzip`.

Run `bazelisk test //lib/compression/...` for the example, edge cases, RFC vectors and two-way interoperability with Python zlib and gzip. Python is a test dependency.

## Pick a format

Use `gzip`, `zlib` or `deflate` for a known wire format. For Zstandard, add
[the independent rattle_zstd library](zstd/README.md) and import it with
`use rattle_zstd as zstd;`. Each library links independently and shares these conventions.

| Task | API |
| --- | --- |
| Compress a byte slice | `compress(bytes)` or `compress_with(bytes, Level::Fast)` |
| Read a complete stream under an output limit | `decompress(wire, max_bytes)` |
| Validate one embedded payload with a known length | `decompress_exact(wire, expected_bytes)` |
| Write or read a stream | `encoder(writer, level)` or `decoder(reader, max_bytes)` |
| Receive fragments | `incremental(max_bytes)` or `single_incremental(max_bytes)` |

The byte limit covers all decompressed output. No decoder reserves memory from
the limit or from an advertised size. `decompress_exact` rejects extra streams
and reports `Error::SizeMismatch` for short output or `Error::LimitExceeded`
for long output. Use `gzip::decompress_single` when one member is required
but only an upper bound is known.

When a protocol negotiates the DEFLATE container at runtime, the same operations
are available on `Format`. For example, `Format::Zlib.decompress(wire, limit)`
reads the envelope used by HTTP `deflate`.

| Module | Wire format | Whole-buffer decoding |
| --- | --- | --- |
| `gzip` | [RFC 1952](https://www.rfc-editor.org/rfc/rfc1952.html) | Verify CRC-32 and size for each member, then concatenate under one limit. |
| `zlib` | [RFC 1950](https://www.rfc-editor.org/rfc/rfc1950.html) | Verify the header and Adler-32. Require exactly one stream. |
| `deflate` | [RFC 1951](https://www.rfc-editor.org/rfc/rfc1951.html) | Require exactly one raw stream. There is no checksum. |

`Level::Balanced` is the default. `Fast` uses a shorter match search and fixed or stored blocks. `Best` searches more candidates. `Stored` applies framing without compression. One decoder handles all four levels.

## Stream data

- `gzip::encoder(writer, level)?` and `zlib::encoder(writer, level)?` write their headers immediately. `deflate::encoder(writer, level)` needs no header and returns the encoder directly. Use `push` or `std::io::Write`. Call `finish()` to write the last block and trailer and recover the writer. Dropping an encoder does no I/O.
- `sync_flush()` or `Write::flush` makes pending input decodable at a byte boundary. `full_flush()` also resets the match history.
- `gzip::decoder(reader, max_size)?` and `zlib::decoder(reader, max_size)?` read headers from a `BufRead` source. `deflate::decoder(reader, max_size)` returns a decoder directly. Use `next_chunk()?` for borrowed bytes, `collect()?` for a vector, or the standard `Read` and `BufRead` traits. A decoder over a slice also supports `collect_exact()` to reject trailing data.
- Read through EOF or call `finish()?` to validate remaining data and recover the buffered reader. Earlier output is provisional until validation succeeds. The typed methods report oversized output as `Error::LimitExceeded`.

## Check a ZIP entry in chunks

Start the IEEE CRC-32 at zero. Pass each result to the next call. For a
ZIP entry, check the uncompressed bytes against the stored checksum.

```rattle
#![dialect(Rust)]

use rattle_compression::crc32;

fn main() {
    let mut crc = 0;
    for chunk in b"123456789".chunks(4) {
        crc = crc32(crc, chunk);
    }
    assert_eq!(crc, 0xcbf43926);
}
```

## Decode incoming fragments

Use `IncrementalDecoder` when input arrives in callbacks or packets. Keep
one decoder per stream and drain each fragment until `next_chunk` returns
`None`. This includes the case where the previous call consumed the last
input byte but the decoder still has output to deliver.

```rattle
#![dialect(Rust)]

use rattle_compression::{Result, gzip};

fn main() -> Result<()> {
    let wire = gzip::compress(b"hello, world")?;
    let mut decoder = gzip::incremental(1024);
    let mut output = Vec::new();
    for mut fragment in wire.chunks(3) {
        while let Some(bytes) = decoder.next_chunk(&mut fragment)? {
            output.extend_from_slice(bytes);
        }
    }
    decoder.finish()?;
    assert_eq!(output, b"hello, world");
    Ok(())
}
```

A sync flush makes the preceding data available without closing the stream.
Call `finish()` once the source ends to reject incomplete streams. Until
then the borrowed output is provisional. `Format::Gzip` verifies and joins
all members under one limit. `Format::Zlib` and `Format::Deflate` each
require a single stream with no trailing bytes.

For one stream inside a larger packet, use `gzip::single_incremental(limit)`,
`zlib::single_incremental(limit)` or `deflate::single_incremental(limit)`.
Drain each fragment the same way. Once `at_frame_boundary()` is true, check
`finish()?` and hand the unconsumed slice back to the surrounding protocol.

## Read a log assembled from gzip files

Concatenating two gzip files produces a valid stream with two members. Choose whether you need the combined log, one member at a time, or an error when extra data follows.

```rattle
#![dialect(Rust)]

use rattle_compression::{Error, Result, gzip};

fn main() -> Result<()> {
    let mut log = gzip::compress(b"north\n")?;
    log.extend_from_slice(&gzip::compress(b"south\n")?);

    assert_eq!(gzip::decompress(&log, 12)?, b"north\nsouth\n");
    assert!(matches!(gzip::decompress(&log, 11), Err(Error::LimitExceeded)));
    assert!(gzip::decompress_single(&log, 12).is_err());

    let first = gzip::decompress_member(&log, 6)?;
    assert_eq!(first.data, b"north\n");
    assert_eq!(gzip::decompress_single(first.rest, 6)?, b"south\n");
    Ok(())
}
```

The two six-byte limits above apply independently. For a variable number of files, pass the remaining byte budget to each call and subtract the verified output length, or use `decompress` to enforce one limit for the whole log.

## Members, dictionaries and messages

**Gzip.** Use `decompress_single` to reject a second member. `single_decoder` stops immediately after the first trailer. `decompress_member` returns a verified member with `header`, `data` and `rest`. `decoder_with_header(reader, max_size, max_metadata)` limits retained metadata separately. The other stream decoders skip optional fields in bounded memory. Use `Header::encoder` to set metadata. Treat names and comments as untrusted Latin-1 bytes.

**Dictionaries.** The `zlib` and `deflate` modules offer `encoder_with_dictionary(writer, level, bytes)` and `decoder_with_dictionary(reader, max_size, bytes)`. Zlib verifies the dictionary ID and reports `DictionaryRequired(id)` when one is missing. Raw DEFLATE requires both ends to agree on the same bytes out of band.

**WebSocket.** For [RFC 7692](https://www.rfc-editor.org/rfc/rfc7692.html#section-7.2), use `deflate::MessageEncoder::new(window_bits)?` for sending and `deflate::MessageDecoder::new(window_bits)?` for receiving. Pass complete compressed messages to `decompress(payload, max_size)`. The `compress(bytes)` result is ready for framing. The codecs handle the four omitted flush bytes and retain the negotiated history (`window_bits` from 8 to 15).

For short messages `Fast` and `Balanced` search a recent suffix. `Best` indexes the whole window. Call `reset()` between messages in each direction with no context takeover. Skip uncompressed messages. Clone the sending context before speculative compression and keep the clone only when sending its result.

## Limit DEFLATE work

A stream can contain many blocks that produce no bytes. Call
`with_block_limits` before reading to cap both the total block count and
the number of empty blocks. Both counts span all gzip members. Use the
same method on `IncrementalDecoder` for fragmented input.

```rattle
#![dialect(Rust)]

use rattle_compression::{Error, Result, gzip};

fn read_archive(input: &[u8]) -> Result<Vec<u8>> {
    gzip::decoder(input, 4 << 20)?.with_block_limits(16_384, 64).collect()
}

fn main() -> Result<()> {
    assert_eq!(read_archive(&gzip::compress(b"abc")?)?, b"abc");
    let empty = gzip::compress(b"")?;
    assert_eq!(read_archive(&empty.repeat(65)), Err(Error::BlockLimitExceeded));
    Ok(())
}
```

The block limits are optional. The decoded byte limit remains independent
and reports `Error::LimitExceeded`. Bound compressed input separately.

## Caveats / Unsupported

- **Formats.** Select the container explicitly. For HTTP `deflate`, choose
  `Format::Zlib`. Raw `Format::Deflate` has no checksum. Automatic detection,
  ZIP archives and random access are unsupported. Encoded bytes and
  compression ratios can differ from zlib’s.
- **Limits.** `max_size` covers decoded bytes across the whole stream.
  Bound input size and time separately. A long gzip comment, empty blocks
  or empty members can consume input without producing output. For prompt
  cancellation, supply bounded fragments and check between calls.
- **Completion.** `IncrementalDecoder::next_chunk` returns `None` at the end
  of the available input, even partway through a trailer. Drain each fragment
  and call `finish()` at the end of the message before committing output.
  After an error discard the decoder.
- **I/O.** Reader and writer adapters require blocking I/O. They cannot
  resume after `WouldBlock`. The incremental decoder accepts slices and
  skips gzip metadata. It has no preset dictionary option. If zlib reports
  `DictionaryRequired`, replay the stream from its header using
  `decoder_with_dictionary`.
- **Gzip boundaries.** The multi-member readers reject trailing bytes,
  including zero padding. `gzip::decoder` waits for EOF after the last
  member. Use `single_decoder` for one member on a persistent connection.
  `decompress_member` retains metadata up to the input size. Use
  `decoder_with_header` for a smaller metadata budget.
- **WebSocket.** The message codecs operate on complete messages in memory.
  The caller negotiates the extension, handles framing and reassembles
  fragments.
