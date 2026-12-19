# Image processing notices

This native Rattle implementation adapts the image algorithms in
[Bun revision a3362f02d662fde79adbfcbea00ad2d55380e0fb](https://github.com/oven-sh/bun/tree/a3362f02d662fde79adbfcbea00ad2d55380e0fb/src/runtime/image).
The reference files include `codecs.rs`, `codec_bmp.rs`, `codec_gif.rs`,
`exif.rs`, `quantize.rs`, `thumbhash.rs`, `Image.rs`, and
[`src/jsc/bindings/image_resize.cpp`](https://github.com/oven-sh/bun/blob/a3362f02d662fde79adbfcbea00ad2d55380e0fb/src/jsc/bindings/image_resize.cpp).
The Rattle pipeline uses its own typed boundaries, portable kernels, storage,
compositing, codecs and tests. It does not link Bun, JavaScriptCore or Highway.

- Bun is [MIT-licensed](https://github.com/oven-sh/bun/blob/a3362f02d662fde79adbfcbea00ad2d55380e0fb/LICENSE.md). The MIT permission and warranty terms are in [LICENSE.bun](LICENSE.bun).
- [ThumbHash](https://github.com/evanw/thumbhash) was developed by Evan Wallace and released into the public domain.
- This software is based in part on the work of the Independent JPEG Group. See [JPEG notices](jpeg/NOTICE.md).
- The WebP codec includes work derived from libwebp. See its [license](webp/LICENSE.libwebp) and [patent notice](webp/PATENTS.libwebp).
- The file formats used here are documented in the [PNG specification](https://www.w3.org/TR/png-3/), [GIF89a specification](https://www.w3.org/Graphics/GIF/spec-gif89a.txt), [TIFF 6.0 specification](https://pdfa.org/wp-content/uploads/2020/07/TIFF6.pdf), [Windows bitmap headers](https://learn.microsoft.com/en-us/windows/win32/api/wingdi/ns-wingdi-bitmapv4header) and [WebP container specification](https://developers.google.com/speed/webp/docs/riff_container).
