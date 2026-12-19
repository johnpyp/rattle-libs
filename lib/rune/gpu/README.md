# Rune GPU

Supply a context-bound renderer for a window or leave it out for a headless
capture. This example keeps one display list for both paths.

```rattle
#![dialect(Rust)]

use rune_gpu::{Error, Renderer};
use rune_paint::{Color, DisplayList, FrameRgba, Rect};

fn snapshot(device: Option<&mut Renderer>) -> Result<FrameRgba, Error> {
    let mut list = DisplayList::new();
    list.rect(Rect::new(4., 4., 88., 24.), 6., Color::srgb(0x2658ad));
    if let Some(gpu) = device {
        gpu.draw_retained(&list, 96, 32, 1., Color::WHITE)?;
        gpu.readback(96, 32)
    } else {
        Ok(list.render(96, 32, 1., Color::WHITE)?)
    }
}

fn main() {
    let frame = snapshot(None).unwrap();
    assert_eq!(frame.pixel(0, 0), Some([255; 4]));
}
```

Add `//lib/rune/gpu:rune_gpu`, `//lib/rune/paint:rune_paint` and
`@rattle//library/std` to a hosted target. Use `cc_deps = []` on the final
binary or test for native linking.

The host owns a dedicated OpenGL ES 3 context with an RGBA8, single-sample
default framebuffer. After making it current, create the renderer with
`unsafe { Renderer::current() }`. Keep the same context current on that
thread for all methods and when dropping the renderer. The host swaps after
`draw` or `upload`. Readback is optional and synchronizes the GPU. The last
frame remains available for capture after swapping. [Rune host](../host)
handles context selection, presentation and cleanup for SDL windows.

`draw` reports `FrameKind::Accelerated` for direct drawing. It batches
adjacent shapes, gradients, images and glyphs without changing painter order.
Transforms, rounded clips, layer isolation, all twelve blend modes, color
matrices and separable blur run on the device. Text shaping and rasterization,
path masks and shadow tiles use the same CPU code as [Rune paint](../paint).
The renderer caches their textures between frames. Inspect `statistics()`
for draw calls and upload bytes. Call `forget()` to release retained frames
and cached textures.

For repeated direct draws use `draw_retained`. The Linux window host uses it automatically. It compares the command stream, culls unrelated instances and scissors each affected region, including its clear and any isolated opacity layers. Each presentation copies the complete result from the retained target to the window, even after an unchanged frame. Use `statistics().paint` to inspect raster work. `draw` always starts a fresh frame.

For a CPU producer, pass the complete top-down RGBA8 buffer and
`CpuPainter::damage()` to `upload_region`. The first update and every resize
transfer the full frame. Otherwise only the supplied rectangle is read and
converted. Passing `None` presents the retained frame without an upload.

Image commands use [paint’s mip selection](../paint#draw-a-thumbnail).
Each renderer uploads only the selected level and retains that allocation
while its texture is cached. Rendering the same image at a second scale can
reuse a prior upload when both select the same level.

## Caveats / Unsupported

- Linux needs `libGLESv2.so.2`. The offscreen tests also need EGL and Mesa
  llvmpipe. Run `bazelisk test //lib/rune/gpu:all` for tests that force
  software rendering without opening a window.
- `FrameKind::Cpu` means a full CPU render and upload. This happens for more
  than eight simultaneous analytic clips, nested path masks, filter box
  radii above 32 physical pixels, or excessive command, texture or layer
  storage. The texture budget is 64 MiB. Up to twelve render targets share
  256 MiB. Invalid lists and driver errors return `Err`.
- Partial drawing uses the same [limits as CPU paint](../paint#caveats--unsupported).
  A changed frame still compiles the full GPU plan before culling instances.
  External uploads and CPU fallback invalidate the comparison base.
  The renderer uses premultiplied sRGB RGBA8 internally. Hardware rounding can
  vary. Use [CPU paint](../paint) for deterministic reference screenshots.
- The backend targets OpenGL ES 3 on Linux. Vulkan, Metal, arbitrary
  user shaders, HDR and imported native video surfaces are unsupported.
