"""Paint the SGR runs from capture-pane. tmux handles terminal emulation."""

import re
import unicodedata

_BASIC = [
    (0, 0, 0),
    (205, 0, 0),
    (0, 205, 0),
    (205, 205, 0),
    (0, 0, 238),
    (205, 0, 205),
    (0, 205, 205),
    (229, 229, 229),
    (127, 127, 127),
    (255, 0, 0),
    (0, 255, 0),
    (255, 255, 0),
    (92, 92, 255),
    (255, 0, 255),
    (0, 255, 255),
    (255, 255, 255),
]


def _color(n):
    if n < 16:
        return _BASIC[n]
    if n >= 232:
        return (8 + 10 * (n - 232),) * 3
    scale = (0, 95, 135, 175, 215, 255)
    return tuple(scale[(n - 16) // d % 6] for d in (36, 6, 1))


def runs(screen):
    """Yield text, foreground RGB, background RGB and a frozen set of SGR attributes."""
    fg, bg, attrs = _BASIC[7], _BASIC[0], set()
    parts = re.split(r"\x1b\[([0-9;:]*)m", screen)
    for text, sgr in zip(parts[::2], parts[1::2] + [""]):
        if text:
            ink, paper = (bg, fg) if 7 in attrs else (fg, bg)
            yield text, ink, paper, frozenset(attrs)
        codes = iter(int(part.split(":")[0] or 0) for part in sgr.split(";"))
        for code in codes:
            if code == 0:
                fg, bg, attrs = _BASIC[7], _BASIC[0], set()
            elif code in (1, 2, 3, 4, 7, 8, 9):
                attrs.add(code)
            elif code == 22:
                attrs.difference_update((1, 2))
            elif 23 <= code <= 29:
                attrs.discard(code - 20)
            elif code in (38, 48, 58):
                mode = next(codes)
                color = _color(next(codes)) if mode == 5 else tuple(next(codes) for _ in range(3))
                if code == 38:
                    fg = color
                elif code == 48:
                    bg = color
            elif code == 39:
                fg = _BASIC[7]
            elif code == 49:
                bg = _BASIC[0]
            elif 30 <= code <= 37 or 90 <= code <= 97:
                fg = _BASIC[code % 10 + (8 if code >= 90 else 0)]
            elif 40 <= code <= 47 or 100 <= code <= 107:
                bg = _BASIC[code % 10 + (8 if code >= 100 else 0)]


def _cells(text):
    glyph = ""
    for char in text:
        if glyph and not (
            unicodedata.category(char) in ("Mn", "Me", "Cf")
            or glyph.endswith("\u200d")
            or "\U0001f3fb" <= char <= "\U0001f3ff"
        ):
            yield glyph
            glyph = ""
        glyph += char
    if glyph:
        yield glyph


def _braille(glyph, width, height):
    """Braille uses a 2×4 grid. Dots 7 and 8 form the bottom row."""
    mask = ord(glyph) - 0x2800
    for row, bits in enumerate(((0, 3), (1, 4), (2, 5), (6, 7))):
        for col, bit in enumerate(bits):
            if mask & (1 << bit):
                yield (2 * col + 1) * width // 4, (2 * row + 1) * height // 8


def png(path, sgr, width, height):
    try:
        from PIL import Image, ImageDraw, ImageFont
    except ImportError as exc:
        raise RuntimeError("PNG output requires Pillow. Use Python with Pillow installed.") from exc

    fonts = {}
    for bold, italic, suffix in (
        (False, False, ""),
        (True, False, "-Bold"),
        (False, True, "-Oblique"),
        (True, True, "-BoldOblique"),
    ):
        fonts[bold, italic] = ImageFont.truetype(f"DejaVuSansMono{suffix}.ttf", 16)
    regular = fonts[False, False]
    try:
        # The first five faces are proportional. Face 5 is Noto Sans Mono CJK JP.
        wide = ImageFont.truetype("NotoSansCJK-Regular.ttc", 16, index=5)
    except OSError:
        wide = regular
    cw = round(regular.getlength("M"))
    ch = sum(regular.getmetrics())
    image = Image.new("RGB", (width * cw, height * ch), _BASIC[0])
    draw = ImageDraw.Draw(image)
    # A full-width colored row may wrap without another SGR sequence.
    x, y = 0, 0
    for text, fg, bg, attrs in runs(sgr):
        if 2 in attrs:
            fg = tuple((a + b) // 2 for a, b in zip(fg, bg))
        font = fonts[1 in attrs, 3 in attrs]
        for glyph in _cells(text):
            if glyph == "\n":
                x, y = 0, y + ch
                continue
            double = unicodedata.east_asian_width(glyph[0]) in "WF"
            right = x + cw * (2 if double else 1)
            draw.rectangle((x, y, right - 1, y + ch - 1), fill=bg)
            if 8 not in attrs:
                if "\u2800" <= glyph[0] <= "\u28ff":
                    radius = max(1, min(cw // 4, ch // 8))
                    for dx, dy in _braille(glyph[0], cw, ch):
                        a, b = x + dx, y + dy
                        draw.ellipse((a - radius, b - radius, a + radius - 1, b + radius - 1), fill=fg)
                elif double:
                    draw.text((x + cw, y + ch // 2), glyph, fill=fg, font=wide, anchor="mm")
                elif glyph != " ":
                    draw.text((x, y), glyph, fill=fg, font=font)
                if 4 in attrs:
                    draw.line((x, y + ch - 2, right - 1, y + ch - 2), fill=fg)
                if 9 in attrs:
                    draw.line((x, y + ch // 2, right - 1, y + ch // 2), fill=fg)
            x = right
    image.save(path, format="PNG")
