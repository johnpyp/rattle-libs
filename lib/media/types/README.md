# Media identification

```rattle
#![dialect(Rust)]

use rattle_media_types::{Format, Kind, sniff};

fn main() {
    let header = b"RIFF\x24\0\0\0WEBP";
    let format = sniff(header).unwrap();
    assert_eq!(format, Format::Webp);
    assert_eq!(format.kind(), Kind::Image);
    assert_eq!(format.mime(), "image/webp");
    assert_eq!(Format::from_mime("image/JPG"), Some(Format::Jpeg));
}
```

Depend on `//lib/media/types:rattle_media_types`. Run
`bazelisk test //lib/media/types:all` for the library and [example](examples/identify.rt).

`sniff` accepts a file prefix or a whole file and examines at most
`HEADER_BYTES` (512) without allocation. `Format::from_mime` checks a declared
type separately, ignoring ASCII case, surrounding whitespace and parameters.
`format.mime()` returns its canonical spelling. Both lookups return `None`
for unknown values.

## Recognized signatures

| Kind | Values returned by `sniff` |
| --- | --- |
| Image | `Jpeg`, `Png`, `Gif`, `Webp`, `Bmp`, `Tiff`, `Heic`, `Heif`, `Avif` |
| Audio | `Wav`, `Mp3`, `Mp4Audio`, `Flac`, `Ogg`, `Aac` |
| Video | `Mp4`, `Mov`, `Webm`, `Mpeg`, `Avi` |
| Document | `Pdf` |

The image signatures follow
[Bun's format reader](https://github.com/oven-sh/bun/blob/a3362f02d662fde79adbfcbea00ad2d55380e0fb/src/runtime/image/codecs.rs).
An ISO media header containing `mif1` or `msf1` falls back to `Heif`
unless a more specific HEIC or AVIF brand is visible. An `M4A ` brand
yields `Mp4Audio`. The explicit MIME names `audio/m4a` and `audio/webm`
also select `M4a` and `WebmAudio` respectively. Those two variants are
available only by MIME lookup. See the [alias table](src/lib.rt) for all spellings.

## Caveats / Unsupported

A signature can match a truncated file. MP4, Ogg and WebM headers cannot
establish which tracks or codecs are inside. The classifier does no track
inspection, file I/O or decoding. Use the [image pipeline](../README.md)
for PNG, JPEG, WebP, BMP, GIF and classic TIFF. Callers decide which
formats to accept and where the underlying bytes may be sent.
