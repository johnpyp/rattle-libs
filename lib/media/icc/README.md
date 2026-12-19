# Color conversion for image buffers

Convert pixels with an explicit source profile and destination. Compile once
and reuse the transform across every row or frame. The library uses Rattle’s
standard library alone and never consults installed display profiles.

## Convert straight RGBA8 to sRGB

For an image with a CICP label, give `Profile::from_cicp` the primaries,
transfer, matrix and full-range flag in that order. Here a half-intensity
linear sample becomes 188 in sRGB. Alpha stays at 90.

```rattle
#![dialect(Rust)]

use rattle_icc::{Destination, Profile};

fn main() -> Result<(), rattle_icc::Error> {
    let linear = Profile::from_cicp([1, 8, 0, 1])?;
    let convert = linear.transform(Destination::Srgb)?;
    let mut pixel = [128, 0, 255, 90];
    convert.apply_rgba(&mut pixel)?;
    assert_eq!(pixel, [188, 0, 255, 90]);
    Ok(())
}
```

Add `//lib/media/icc:rattle_icc` and `@rattle//library/std` to your target.
Use `Destination::DisplayP3` for an sRGB-transfer Display P3 buffer.
`apply_rgb` accepts packed three-byte pixels. Both methods reject incomplete
pixels before writing. Pass straight-alpha samples and do premultiplication
in linear light when you filter or composite them.

## Use a profile from a photo

With [the media pipeline](../README.md#convert-an-image-for-an-srgb-display),
call `to_srgb()` before rendering to handle both PNG color labels and ICC.
Use the direct transform below when the caller has already selected the
profile or needs to reuse it across multiple buffers.

The [media decoder](../README.md) reassembles an embedded ICC profile in
`image.metadata.icc`. This application treats an untagged image as sRGB
and reports unsupported profiles. It removes the original profile only
after conversion so an encoder cannot apply the source tag to new pixels.

```rattle
#![dialect(Rust)]

use rattle_icc::Transform;
use rattle_media::Image;

fn for_display(image: &mut Image) -> Result<(), rattle_icc::Error> {
    if let Some(profile) = image.metadata.icc.as_deref() {
        let convert = Transform::to_srgb(profile)?;
        convert.apply_rgba(image.pixels.rgba_mut())?;
        image.metadata.icc = None;
    }
    Ok(())
}

fn main() {
    let mut image = Image::from_rgba(1, 1, vec![12, 24, 36, 128]).unwrap();
    for_display(&mut image).unwrap();
    assert_eq!(image.pixels.rgba(), &[12, 24, 36, 128]);
    image.metadata.icc = Some(vec![0; 16]);
    assert!(for_display(&mut image).is_err());
    assert!(image.metadata.icc.is_some());
}
```

This example also needs `//lib/media:rattle_media`. For a different target,
use `Profile::parse(bytes)?`, inspect `color_space()` and call `transform`.
Gray profiles read luminance from the first channel of each expanded pixel.

## Work with floating-point planes

`convert_to` compiles a profile-to-profile transform. Supply normalized
samples in equally long planes. Allocate the larger of `input_channels()`
and `output_channels()` planes, with the result in the first output planes.

```rattle
#![dialect(Rust)]

use rattle_icc::{Intent, Profile};

fn main() -> Result<(), rattle_icc::Error> {
    let source = Profile::from_cicp([1, 8, 0, 1])?;
    let destination = Profile::from_cicp([1, 13, 0, 1])?;
    let convert = source.convert_to(&destination, Intent::RelativeColorimetric)?;
    let mut red = [0.5, 0.0];
    let mut green = [0.0, 0.0];
    let mut blue = [0.0, 1.0];
    convert.apply(&mut [&mut red, &mut green, &mut blue])?;
    assert!((red[0] - 0.735).abs() < 0.002);
    assert!(blue[1] > 0.999);
    Ok(())
}
```

## Caveats / Unsupported

- ICC v2 and v4 profiles are capped at 16 MiB and 1,024 tags. Curve and
  lookup-table sizes have separate limits. This is a reader and converter.
  It cannot author profiles.
- Packed conversion accepts RGB and Gray profiles. Floating-point input
  additionally supports CMYK with an appropriate input lookup table.
  Destinations for plane conversion need an invertible RGB matrix and
  tone curves, or a Gray curve. Device-link and CMYK output are unsupported.
- Rendering intent selects among available A2B tables. The library does
  not perform black-point compensation, perceptual gamut mapping for
  matrix profiles or HDR tone mapping. CICP input must be full-range RGB
  with a supported transfer function. PQ and HLG are unsupported.
- Results are numerical conversions into the chosen space. Tag, store or
  present the result according to your application's output format.

Adapted from [Anomaly Rune’s ICC engine and synthetic fixtures](https://github.com/anomalyco/rune/tree/95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415/crates/rune-image/src/icc).
The [MIT license](LICENSE) is included. Run
`bazelisk test //lib/media/icc:rattle_icc_test` for profile, buffer and
color conversion tests.
