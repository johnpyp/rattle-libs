"""Resolve a complete input sequence before emitting the first key."""

# X11 keysym names. Character keysyms come from the server's keyboard map.
_NAMES = {
    "BackSpace": 0xFF08,
    "Backspace": 0xFF08,
    "Tab": 0xFF09,
    "Enter": 0xFF0D,
    "Return": 0xFF0D,
    "Escape": 0xFF1B,
    "Esc": 0xFF1B,
    "Delete": 0xFFFF,
    "Insert": 0xFF63,
    "Home": 0xFF50,
    "Left": 0xFF51,
    "Up": 0xFF52,
    "Right": 0xFF53,
    "Down": 0xFF54,
    "PageUp": 0xFF55,
    "PageDown": 0xFF56,
    "End": 0xFF57,
    "Space": 0x20,
    **{f"F{n}": 0xFFBD + n for n in range(1, 25)},
}
_MODS = {"S": 0xFFE1, "C": 0xFFE3, "M": 0xFFE9, "Super": 0xFFEB}


def sequence(display, keys, *, literal=False):
    chords, characters = [], []
    for name in keys:
        modifiers = []
        if not literal:
            while len(name) > 1 and "-" in name:
                mod, name = name.split("-", 1)
                if mod not in _MODS:
                    raise ValueError(f"Unknown desktop modifier {mod!r}.")
                modifiers.append(mod)
        if len(name) == 1 and name.isprintable():
            # X11 Unicode keysyms use a 0x01 prefix beyond Latin-1.
            value = ord(name)
            symbol = value if value <= 255 else 0x01000000 | value
            characters.append(symbol)
        elif name in _NAMES:
            symbol = _NAMES[name]
            display.lookup(symbol)
        else:
            raise ValueError(f"Unknown desktop key {name!r}.")
        chords.append((modifiers, symbol))

    display.add_characters(characters)
    output = []
    for modifiers, symbol in chords:
        code, shifted = display.lookup(symbol)
        if shifted:
            modifiers.append("S")
        output.append([display.lookup(_MODS[mod])[0] for mod in dict.fromkeys(modifiers)] + [code])
    return output
