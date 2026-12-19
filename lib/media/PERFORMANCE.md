# Image processing measurements

Run `bazelisk run //lib/media/examples:bench` for the
[full benchmark](examples/bench.rt). The program creates a deterministic
960 × 540 RGBA8 gradient and a 1024 × 1024 rotation fixture. The square image
exercises the 4096-byte row stride that can cause cache conflicts when
transposing adjacent rows. The benchmark warms each operation and reports
the median of seven wall-clock samples. File I/O, fixture creation and validation are
outside the timed sections. Each operation creates its own output.

One Linux x86-64 run of the default Bazel build on a shared workstation
used `nice -n 15 taskset -c 6,7`. These are local baselines. Timing and
compression ratio vary with image content, compiler settings and host load.

| Codec | Encoded bytes | Decode (ms) | Encode (ms) |
| --- | ---: | ---: | ---: |
| PNG | 22,480 | 21.45 | 37.16 |
| JPEG | 27,478 | 14.01 | 16.74 |
| WebP lossless | 1,684 | 9.24 | 208.57 |
| GIF | 45,709 | 2.21 | 37.63 |
| BMP | 2,073,722 | 2.13 | 1.64 |
| TIFF raw | 2,073,810 | 0.07 | 0.05 |

| In-memory operation | Median (ms) |
| --- | ---: |
| Nearest to 320 × 180 | 0.29 |
| Bilinear to 320 × 180 | 2.86 |
| Lanczos3 to 320 × 180 | 6.16 |
| Clone and rotate 90° | 0.54 |
| PNG to 320 × 180 PNG thumbnail | 21.06 |

The lossless WebP encoder trades time for compact output on this pattern.
GIF includes palette construction. JPEG uses quality 90 and 4:2:0
subsampling. Decoder timers include the normal metadata path.

## Differential checks

`bazelisk test //lib/media/tests:interop_test` checks palette indices,
bitmap rows, rotation, PNG color labels and GIF ICC sub-blocks using
synthetic bytes and Python's standard library. For an independent decoder
comparison across the six still formats, install FFmpeg and run

```sh
bazelisk build //lib/media/tests:exchange
python3 lib/media/tests/interop.py bazel-bin/lib/media/tests/exchange --external
```

The optional check compares 16 generated files, including indexed PNG,
progressive JPEG, lossless WebP, BMP, GIF and raw, PackBits, LZW and Deflate
TIFF. Eight-bit lossless samples must match exactly. The comparison ignores
hidden RGB only under fully transparent GIF pixels. Conversion from 16 to
8 bits permits one level of rounding difference. The JPEG samples are
grayscale to isolate IDCT rounding from chroma upsampling. Decoded values
may differ by two levels. A separate check computes a linear-light average
from the FFmpeg samples and compares the media pipeline’s one-pixel resize
within one level.

`bazelisk test //lib/media/...` uses local synthetic fixtures. For additional
independent checks, install Bun with `Bun.Image` and ImageMagick, then run

```sh
bazelisk build //lib/media/tests:exchange
bun lib/media/tests/reference.mjs
```

The [reference program](tests/reference.mjs) generates its own in-memory
samples. With Bun 1.4.0 and ImageMagick 7.1.2-38, RGBA comparisons were
exact for the BMP, GIF, JPEG, PNG, TIFF and WebP fixtures, rotation,
nearest-neighbor resize and the ThumbHash placeholder. For the other
tested filters, the mean absolute channel difference against Bun was at
most 0.23 on a 0–255 scale. The maximum difference was 10 near a sharp
edge. The Rattle resizer carries premultiplied floating-point values
between passes. Bun rounds between passes. The inputs are small, synthetic
and deliberately reproducible. These results do not establish universal
pixel identity or throughput on photographs.

## Animation interoperability

The [animation checks](tests/animation.py) compare a standalone Rattle
decoder with small synthetic sequences encoded by FFmpeg n9.1 and
ImageMagick 7.1.2-38. They also generate indexed APNG streams at all
four palette depths, with and without Adam7. These fixtures and the
normal Bazel tests have no external codec dependency.

To regenerate the synthetic sequences locally and check the reverse
direction too, install `ffmpeg`, `ffprobe` and `magick` and run

```sh
bazelisk build //lib/media/tests:exchange
python3 lib/media/tests/animation.py bazel-bin/lib/media/tests/exchange --external
```

The APNG comparison checks every RGBA sample and each frame duration.
The GIF comparison checks displayed colors, alpha and durations. A
cleared pixel can retain hidden RGB in ImageMagick. The reference check
ignores RGB only when alpha is zero.
