# Rune image decoding

Decode the first displayed frame with explicit limits. The result is a
`rune_paint::Image` you can pass directly to `rune_runtime::image`. Run the
synchronous helpers on a worker or during offline conversion.

```rattle
#![dialect(Rust)]

use rune_image::{FrameRgba, ImageLimits, decode};

fn main() {
    let bytes = FrameRgba::new(2, 1, vec![255, 0, 0, 255, 0, 0, 255, 0])
        .unwrap().png().unwrap();
    let limits = ImageLimits::new().with_max_pixels(256 * 256);
    let image = decode(&bytes, limits).unwrap();
    assert_eq!(image.size(), [2, 1]);
    assert_eq!(image.mip(1).unwrap().pixel(0, 0), Some([255, 0, 0, 128]));
}
```

Depend on `//lib/rune/image:rune_image` and `@rattle//library/std`.
Use `cc_deps = []` on the final binary or test. The [media codecs](../../media)
supply PNG, JPEG, GIF, WebP, BMP and TIFF. The [painter](../paint)
selects the same linear-light mip levels on CPU and GLES.

## Show a picture without blocking the view

Keep a cache for the assets your application reuses. Submit each source
once and store the resulting `ImageHandle` in state. Use `draw(cx)` during
a view build. Completion wakes the view even if the rest of the application
is idle. `poster(cx)` shows an animation’s first frame without running a
clock, which works well in a thumbnail strip.

```rattle
#![dialect(Rust)]

use rune_image::{ImageCache, ImageHandle};
use rune_runtime::{Cx, El, Env, Runtime, image, text};

fn view(icon: &ImageHandle, cx: &mut Cx<ImageHandle>) -> El<ImageHandle> {
    match icon.draw(cx) {
        Some(frame) => image(frame).size(24.0, 24.0),
        None if icon.error().is_some() => text("Icon unavailable"),
        None => text("Loading"),
    }
}

fn main() {
    let data = br#"<svg width="8" height="8"><circle cx="4" cy="4" r="3"/></svg>"#;
    let cache = ImageCache::new();
    let icon = cache.svg(&data[..], 24.0, 2.0);
    let mut ui = Runtime::new(icon.clone(), view, (40.0, 40.0), Env::default());
    ui.frame(0.0);
    // A deterministic test can wait outside the view.
    assert_eq!(icon.wait().unwrap().size(), [48, 48]);
    ui.frame(0.0);
    assert_eq!(icon.intrinsic_size(), Some([8.0, 8.0]));
}
```

This example also uses `//lib/rune/runtime:rune_runtime`. The Rune facade
reexports the main types plus `rattle_rune::images` for the complete API.
[Landscape studies](../examples/images/main.rt) uses this pattern in a
window, including a pause button for the animated beacon.

```sh
bazelisk run //lib/rune/examples:images
bazelisk run //lib/rune/examples:images -- --scene signal --dark --snap /tmp/signal.png
```

### Choose a source and resolution

| Source | Call | Behavior |
| --- | --- | --- |
| Encoded bytes | `cache.load(data)` | Detect format. Keep all bounded animation frames. Default SVG scale is 2×. |
| Square thumbnail | `cache.load_scaled(data, side, scale)` | Fit the first frame into `side × scale` pixels. |
| Preview for a layout | `cache.load_resized(data, [w, h], scale, fit)` | Keep the original intrinsic size. `Fill` retains enough pixels to crop at paint time. |
| Vector icon | `cache.svg(data, side, scale)` | Rasterize SVG or SVGZ for the requested display size. |
| Local file | `cache.file(path, side, scale)` | Read only an explicit path on the decoder worker. The size hint affects vectors. `file_scaled` and `file_resized` request thumbnails. |
| Raw straight RGBA8 | `cache.rgba(w, h, pixels)` | Check the exact byte count and build mips on a worker. |

Byte sources accept a slice, a `Vec<u8>` or an `Arc<[u8]>`. Their identity
includes the source bytes, normalized output options and decode limits.
File identity uses the supplied path and options. Call `cache.evict(handle.id())`
before reloading a changed file or retrying a missing path. Eviction never
invalidates a handle that a view already owns.

For SVG text, load font bytes into `FontSet` and install it with
`cache.with_svg_fonts(Arc::new(fonts))`. Font order and fallback family are
part of SVG identity. The [SVG decoder](../../svg/README.md) loads no host
fonts or network resources. Embedded raster data URLs go through the same
source limits and color handling as ordinary images.

### Bound work before accepting a large source

`probe_raster` reads headers and metadata without decoding pixels. Budget a
large source separately from its thumbnail. `with_max_alloc` covers the
retained decoded frames including all mip levels.

```rattle
#![dialect(Rust)]

use rune_image::{FrameRgba, ImageCache, ImageLimits, probe_raster};

fn main() {
    let bytes = FrameRgba::new(160, 80, [90, 140, 180, 255].repeat(160 * 80))
        .unwrap().png().unwrap();
    let limits = ImageLimits::new()
        .with_max_source_side(1024)
        .with_max_source_pixels(1024 * 1024)
        .with_max_source_alloc(8 * 1024 * 1024)
        .with_max_side(64)
        .with_max_pixels(64 * 64)
        .with_max_alloc(32 * 1024);
    let info = probe_raster(&bytes, limits).unwrap();
    assert_eq!(info.upright_size, Some([160, 80]));

    let cache = ImageCache::new().with_default_limits(limits);
    let a = cache.load_scaled(&bytes[..], 32.0, 2.0);
    let b = cache.load_scaled(bytes, 64.0, 1.0);
    assert_eq!(a.id(), b.id());
    assert_eq!(a.wait().unwrap().size(), [64, 32]);
    assert_eq!(cache.stats().submitted, 1);
}
```

`ImageCache::with_config` controls workers, requests, retained source
bytes, resident entries and decoded bytes. Defaults are two lazy workers,
64 active or queued requests, 64 MiB of queued input, 512 entries and
128 MiB of decoded storage. `ImageError::QueueFull` is a temporary admission
failure. `is_limit()` identifies a codec or image budget refusal.
Use `cache.stats()` to observe hits, charges and evictions. Large results
that cannot fit in the cache are still delivered to existing handles.
A byte-source lookup hashes on the caller, so avoid submitting the same
large buffer on every redraw.

### Choose a JPEG preview policy

The default retains all JPEG samples until the linear-light filter runs.
For photo grids, `ImageLimits::new().with_fast_jpeg(true)` lets a scaled
or resized request decode DCT blocks at a lower resolution. Source budgets
still apply to the original header. Rune chooses the largest power-of-two
reduction with at least twice the requested samples on both axes, then
applies EXIF orientation, ICC conversion and the final resize. Intrinsic
dimensions and cache keys account for the request.

The first reduction works in the JPEG's encoded color space. Fine text,
hatching and dark edges can look darker. Prefer the default for those
images, for exact exports and for comparisons with full-resolution mips.
Full-size loads and other formats keep their normal decode path.

### Play, pause or replace a frame

GIF, APNG and WebP frames are composited before display. `handle.draw(cx)`
schedules the next visible frame on Rune’s logical clock. Reduced motion
keeps automatic playback on the first frame. For independent playback, keep one `AnimationControl` per view and call
`handle.controlled(cx, &control)`. Use `pause`, `play`, `seek` in seconds,
`seek_frame`, `step` and `set_rate` in event handlers. File loop counts
apply until `set_looping` overrides them. `duration()` and `frame_ends()`
use seconds.

For a live producer, clone a `Pixels` slot into a worker and call
`set(width, height, rgba)`. The view calls `pixels.draw(cx)`. Existing
display lists retain their previous frames. To update several dirty
rectangles atomically, pass the complete new source and the affected
regions to `update_rects`.

```rattle
#![dialect(Rust)]

use rune_image::{FrameRgba, PixelRect, Pixels, SurfaceFit, crop, edit, fit};

fn main() {
    let feed = Pixels::from_rgba(2, 1, [10, 30, 80, 255].repeat(2)).unwrap();
    let before = feed.image().unwrap();
    let patch = FrameRgba::new(2, 1, [130, 90, 10, 255].repeat(2)).unwrap();
    let right = PixelRect::new(1, 0, 1, 1);
    assert!(feed.update_rects(&patch, &[right]).unwrap());
    let after = feed.image().unwrap();
    assert_eq!(before.pixels()[4], 10);
    assert_eq!(after.pixels()[4], 130);
    let detail = crop(&after, right).unwrap();
    let png = edit(detail).unwrap().encode(rattle_media::Format::Png).unwrap();
    assert_eq!(FrameRgba::from_png(&png).unwrap().width, 1);
    assert_eq!(fit(&after, [40, 40], SurfaceFit::Fit).unwrap().height, 20);
}
```

This example adds `//lib/media:rattle_media` for the output format. `crop`
uses upright pixel coordinates. `fit` can enlarge, center-crop or stretch.
`edit` moves a frame into the media pipeline so you can flatten, resize
and encode in another format without carrying camera metadata forward.

## Caveats / Unsupported

- The default source and output ceilings are 8,192 pixels per side and
  16,777,216 pixels per frame. Source limits can be raised independently
  for thumbnails. Decode, working memory and cache residency are separate
  budgets. Caller-owned handles, decoder scratch and graphics textures can
  outlive or exceed the resident cache budget.
- Thumbnail helpers reduce ordinary raster images without enlarging them.
  KTX2 previews choose the coarsest supplied mip covering the request,
  which can be larger than the requested box. File previews read only the
  index, descriptors and selected mip ranges. In-memory input is bounded
  by its full encoded length.
- KTX2 supports single-face 2D BC7 and ASTC LDR with no supercompression
  or Zstandard. Compressed blocks expand to RGBA8 on the CPU. Basis,
  cubemaps, HDR textures and direct compressed GPU upload are unsupported.
- ICO and CUR support PNG or Windows bitmap entries. ICNS supports
  PNG-backed representations. No AVIF, HEIF, JPEG XL, EXR or PDF decoder
  is included.
- Rune uses the [media color transform](../../media/README.md#convert-an-image-for-an-srgb-display)
  for stills, previews and animation frames. Output is straight 8-bit
  sRGB. Unknown profiles retain the codec’s original RGB values in a
  viewer. For strict conversion, use `rattle_media::Pipeline::to_srgb` directly.
- Animations retain their bounded frame set in memory. Delays up to 10 ms
  become 100 ms. Use `with_first_frame_only(true)` for previews.
- Live updates replace immutable frames. A changed rectangle may cause a
  full-frame copy and GPU upload. Cache storage is process-local with no
  persistent disk cache, filesystem watching or URL fetching.

Adapted from [Rune’s image stack](https://github.com/anomalyco/rune/tree/95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415/crates/rune-image)
under the [MIT license](../LICENSE). The KTX2 tests include upstream block
decoder vectors and new container fixtures. Run
`bazelisk test //lib/rune/image:rune_image_test //lib/rune/examples:images_test`
to exercise the decoder and viewer.
