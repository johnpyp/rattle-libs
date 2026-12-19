# rattle_text

Use the web codecs to convert between encodings. Use the file reader when you need a byte limit, strict errors or UTF-32 input. This example converts a Windows Shift_JIS document to EUC-JP and checks both conversions for lost characters.

```rattle
#![dialect(Rust)]

use rattle_text::encoding_rs::{Encoding, EUC_JP};

fn main() {
    let source = Encoding::for_label(b"windows-31j").unwrap();
    let (text, _, malformed) = source.decode(b"\x93\xfa\x96{\x8c\xea");
    assert!(!malformed);
    assert_eq!(text.as_ref(), "日本語");

    let (bytes, _, unmappable) = EUC_JP.encode(&text);
    assert!(!unmappable);
    assert_eq!(bytes.as_ref(), b"\xc6\xfc\xcb\xdc\xb8\xec");
}
```

Add `//lib/text:rattle_text` and `@rattle//library/std` to your Bazel target. Run the [example](examples/src/main.rt) with `bazelisk run //lib/text/examples:transcode`. The codecs use native Rattle and embedded tables.

## Web encodings

`rattle_text::encoding_rs` follows the default [encoding_rs 0.8.44 API](https://docs.rs/encoding_rs/0.8.44/encoding_rs/). Use `for_label_no_replacement` to reject labels like `iso-2022-kr` that would turn nonempty input into one replacement character.

- `decode` returns text, the encoding selected after BOM sniffing and an error flag. Malformed input becomes U+FFFD. `decode_with_bom_removal` strips only a matching mark. `decode_without_bom_handling` retains marks. Its `_and_without_replacement` variant fails on malformed input.
- `encode` returns bytes, the output encoding and an error flag. Unmappable characters become decimal HTML references. UTF-16 and replacement encodings produce UTF-8 by web rules. Unchanged ASCII and valid UTF-8 can borrow the input.
- [mem](src/encoding_rs/mem.rt) provides Unicode validation, conversions and right-to-left checks. `mem::decode_latin1(b"\x80")` gives U+0080. The web label `latin1` selects Windows-1252 and decodes that byte as €.

## Incremental conversion

A network read can split a character between two packets. Reuse the decoder so it can hold the first byte of the Shift_JIS character until the second arrives.

```rattle
#![dialect(Rust)]

use rattle_text::encoding_rs::{CoderResult, SHIFT_JIS};

fn main() {
    let mut decoder = SHIFT_JIS.new_decoder_without_bom_handling();
    let mut text = String::with_capacity(32);
    let (status, read, error) = decoder.decode_to_string(b"\x93", &mut text, false);
    assert_eq!(status, CoderResult::InputEmpty);
    assert_eq!(read, 1);
    assert!(!error && text.is_empty());

    let (status, _, error) = decoder.decode_to_string(b"\xfa", &mut text, true);
    assert_eq!(status, CoderResult::InputEmpty);
    assert!(!error);
    assert_eq!(text, "日");
}
```

Use one [decoder](src/encoding_rs/decoder.rt) or [encoder](src/encoding_rs/encoder.rt) per stream. Slice methods count UTF-8 bytes or UTF-16 units. Append methods use only spare capacity.

Pass `last = true` for the final chunk. On `OutputFull`, provide more space and pass the unread suffix again, even if empty. ISO-2022-JP may need a final ASCII escape. Allow at least four UTF-8 bytes or two UTF-16 units when decoding and 14 bytes when encoding with numeric references.

Use `*_without_replacement` to handle errors yourself. Resume at the returned read count. `Malformed(length, after)` reports the malformed byte count and lookahead. `Unmappable(ch)` has consumed the reported character.

## File readers

`rattle_text::Encoding` accepts string labels and excludes replacement. Convert to a web encoding with `as_web_encoding()`. UTF-32LE and UTF-32BE are file decoders only.

```rattle
#![dialect(Rust)]

use rattle_text::{Decoder, Encoding};
use std::io::{self, Read};

fn main() -> io::Result<()> {
    let codec = Encoding::for_label("latin1").unwrap();
    let mut text = String::new();
    let input = &b"5 \x80"[..];
    Decoder::new(codec).strict_reader(input).read_to_string(&mut text)?;
    assert_eq!(text, "5 €");
    Ok(())
}
```

`codec.decode` returns UTF-8 bytes. `codec.decode_strict` returns a String or an error with the original byte offset. `Decoder::new(codec).decode_with_limit(input, 4096)` caps output at 4096 bytes. Readers use an 8 KiB input buffer. A strict reader returns the valid prefix before `InvalidData`. Inspect `reader.error()` for the offset.

`Decoder::auto()` and `decode_auto` transcode marked UTF-16, strip a UTF-8 mark and otherwise pass bytes through unchanged. Explicit decoders honor UTF-8 and UTF-16 marks by default. Use `bom_sniffing(false)` to retain marks, `utf8_passthru(true)` to strip UTF-8 marks while keeping the selected codec, or `utf32_bom(true)` to give four-byte marks priority.

## Diagnose a failed import

A three-byte field containing a Windows-1252 euro sign expands to five bytes in UTF-8. The output limit is measured after conversion. An error points back to the source byte that would exceed it.

```rattle
#![dialect(Rust)]

use rattle_text::{DecodeError, Decoder, Encoding, ErrorKind};

fn main() -> Result<(), DecodeError> {
    let source = Encoding::for_label("windows-1252").unwrap();
    let field = b"5 \x80";
    let bytes = Decoder::new(source).decode_with_limit(field, 5)?;
    assert_eq!(bytes, "5 €".as_bytes());

    let limit = Decoder::new(source).decode_with_limit(field, 4).unwrap_err();
    assert_eq!(limit.kind, ErrorKind::OutputLimit);
    assert_eq!(limit.offset, 2);

    let utf8 = Encoding::for_label("utf-8").unwrap();
    let malformed = utf8.decode_strict(b"\xef\xbb\xbfOK\xff").unwrap_err();
    assert_eq!(malformed.kind, ErrorKind::Malformed);
    assert_eq!(malformed.offset, 5);
    Ok(())
}
```

The offset includes a leading byte order mark even after the decoder strips it. `decode_with_limit` replaces malformed sequences. For strict validation with a size budget, read from a `strict_reader` in chunks and check the accumulated byte count before accepting each chunk.

## Tests and data

Run `bazelisk test //lib/text/...`. To regenerate both indexes from [pinned WHATWG data](https://github.com/whatwg/encoding/tree/2e7ee1f8bbbb92f5d35a932e72fb01f8e1bc84ca), run `python3 lib/text/generate.py`. Pass `--source DIR` for local copies of `indexes.json`, `encodings.json` and `LICENSE`.

Redistribute the [WHATWG data notice](LICENSE-WHATWG) and [Mozilla MIT notice](LICENSE-encoding_rs) for material adapted from encoding_rs. Its designated test cases are public domain.

## Caveats / Unsupported

- Rattle has no mutable `str` slices. Fixed-length `*_to_str` methods take `&mut String` and overwrite up to its current byte length. Use `decode_to_string` to append.
- Keep UTF-16 surrogate pairs in the same `encode_from_utf16` call. Each unpaired half becomes U+FFFD before encoding.
- Legacy round trips can change bytes. GB18030 decodes both `A3 A0` and `A1 A1` as U+3000 and encodes it as `A1 A1`.
- The port requires Rattle's standard library. It omits upstream's optional Serde integration, SIMD acceleration and selectable fast encoding tables.
