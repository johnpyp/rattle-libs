"""Exact RGB comparisons and small, independent PNG artifacts for Bazel."""

import ctypes as c
from dataclasses import dataclass, field
import os
from pathlib import Path
from tempfile import NamedTemporaryFile


def dimensions(width, height):
    if any(type(n) is not int or not 0 < n <= 8192 for n in (width, height)):
        raise ValueError("Use integer dimensions between 1 and 8192 pixels.")
    if width * height > 16_777_216:
        raise ValueError("Frame exceeds 16 megapixels.")
    return width, height


# libpng's simplified API. Bazel workers already link libpng through the
# desktop stack. No Python graphics packages or shell converters are needed.
class _Image(c.Structure):
    _fields_ = [
        ("opaque", c.c_void_p),
        ("version", c.c_uint32),
        ("width", c.c_uint32),
        ("height", c.c_uint32),
        ("format", c.c_uint32),
        ("flags", c.c_uint32),
        ("entries", c.c_uint32),
        ("error", c.c_uint32),
        ("message", c.c_char * 64),
    ]

    def check(self, success):
        if not success:
            raise ValueError(self.message.decode(errors="replace") or "PNG conversion failed.")


_png = c.CDLL("libpng16.so.16")
_ptr = c.POINTER(_Image)
_png.png_image_begin_read_from_file.argtypes = [_ptr, c.c_char_p]
_png.png_image_finish_read.argtypes = [_ptr, c.c_void_p, c.c_void_p, c.c_int32, c.c_void_p]
_png.png_image_write_to_file.argtypes = [
    _ptr,
    c.c_char_p,
    c.c_int,
    c.c_void_p,
    c.c_int32,
    c.c_void_p,
]
_png.png_image_free.argtypes = [_ptr]
_png.png_image_free.restype = None
_RGB = 2


@dataclass(frozen=True)
class Capture:
    """A complete, immutable X11 client window, row-major RGB8."""

    width: int
    height: int
    rgb: bytes = field(repr=False)

    def __post_init__(self):
        dimensions(self.width, self.height)
        if not isinstance(self.rgb, bytes) or len(self.rgb) != 3 * self.width * self.height:
            raise ValueError("Expected exactly three bytes per pixel.")

    @property
    def size(self):
        return self.width, self.height

    def pixel(self, x, y):
        if not (0 <= x < self.width and 0 <= y < self.height):
            raise IndexError((x, y))
        i = 3 * (y * self.width + x)
        return tuple(self.rgb[i : i + 3])

    def crop(self, x, y, width, height):
        dimensions(width, height)
        if x < 0 or y < 0 or x + width > self.width or y + height > self.height:
            raise ValueError("Crop exceeds the captured window.")
        first = 3 * (y * self.width + x)
        stride = 3 * self.width
        data = b"".join(
            self.rgb[i : i + width * 3] for i in range(first, first + height * stride, stride)
        )
        return Capture(width, height, data)

    def _different(self, other):
        if self.size != other.size:
            raise ValueError(f"Frame dimensions differ: {self.size} and {other.size}.")
        if self.rgb == other.rgb:
            return
        stride = 3 * self.width
        for start in range(0, len(self.rgb), stride):
            if self.rgb[start : start + stride] == other.rgb[start : start + stride]:
                continue
            for i in range(start, start + stride, 3):
                if self.rgb[i : i + 3] != other.rgb[i : i + 3]:
                    yield i

    def changed(self, other):
        """Number of pixels with at least one changed RGB channel."""
        return sum(1 for _ in self._different(other))

    def difference(self, expected):
        """A summary and a magenta map of the changed pixels."""
        if self.size != expected.size:
            return f"Expected {expected.size} pixels, received {self.size}.", None
        output = bytearray(len(self.rgb))
        count = right = bottom = 0
        left, top = self.size
        first = None
        for i in self._different(expected):
            y, x = divmod(i // 3, self.width)
            if first is None:
                first = x, y
            count += 1
            left, top = min(left, x), min(top, y)
            right, bottom = max(right, x), max(bottom, y)
            output[i : i + 3] = b"\xff\x20\x91"
        if first is None:
            return "All pixels match.", None
        summary = (
            f"{count} of {self.width * self.height} pixels changed in "
            f"({left}, {top}) through ({right}, {bottom}). At {first}, "
            f"expected {expected.pixel(*first)}, received {self.pixel(*first)}."
        )
        return summary, Capture(self.width, self.height, bytes(output))

    def png(self, path):
        path = Path(path)
        path.parent.mkdir(parents=True, exist_ok=True)
        image = _Image(version=1, width=self.width, height=self.height, format=_RGB)
        with NamedTemporaryFile(dir=path.parent, delete=False) as temp:
            name = temp.name
        try:
            image.check(_png.png_image_write_to_file(image, os.fsencode(name), 0, self.rgb, 0, None))
            os.replace(name, path)
        finally:
            _png.png_image_free(image)
            Path(name).unlink(missing_ok=True)
        return self

    @classmethod
    def load(cls, path):
        image = _Image(version=1)
        try:
            image.check(_png.png_image_begin_read_from_file(image, os.fsencode(path)))
            w, h = dimensions(image.width, image.height)
            image.format = _RGB
            rgb = c.create_string_buffer(w * h * 3)
            image.check(_png.png_image_finish_read(image, None, rgb, 0, None))
            return cls(w, h, rgb.raw)
        finally:
            _png.png_image_free(image)
