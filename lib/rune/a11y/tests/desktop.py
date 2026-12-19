"""Exercise an attached Rune window under a private session and accessibility bus."""

import os
import subprocess
import tempfile
import time

from lib.rune.a11y.tests.atspi import API, ROOT, Atspi, enable, eventually, isolated


HINT = "Open confirmation options"


class Desktop(Atspi):
    def attach(self):
        super().attach()
        return self.tree("Controls")

    def tree(self, expected):
        def read():
            items = self.items()
            assert "synthetic-" not in str(items)
            tree = {item[6]: item for item in items}
            return tree if expected in tree else None

        return eventually(read)


def native_client(address):
    # Use the real consumer library too. In particular, it independently
    # interprets the registry, Cache.GetItems and every interface list.
    import ctypes

    os.environ["AT_SPI_BUS_ADDRESS"] = address
    atspi = ctypes.CDLL("libatspi.so.0")
    obj, integer, string = ctypes.c_void_p, ctypes.c_int, ctypes.c_char_p

    def bind(name, result, *args):
        fn = getattr(atspi, "atspi_" + name)
        fn.argtypes = args
        fn.restype = result
        return fn

    count = bind("accessible_get_child_count", integer, obj, obj)
    child = bind("accessible_get_child_at_index", obj, obj, integer, obj)
    name = bind("accessible_get_name", string, obj, obj)
    role = bind("accessible_get_role", integer, obj, obj)
    actions = bind("accessible_get_action_iface", obj, obj)
    action_name = bind("action_get_action_name", string, obj, integer, obj)
    click = bind("action_do_action", integer, obj, integer, obj)
    text = bind("accessible_get_text_iface", obj, obj)
    content = bind("text_get_text", string, obj, integer, integer, obj)
    value = bind("accessible_get_value_iface", obj, obj)
    current = bind("value_get_current_value", ctypes.c_double, obj, obj)
    assert bind("init", integer)() == 0
    desktop = bind("get_desktop", obj, integer)(0)
    assert desktop and count(desktop, None) == 1
    controls = child(desktop, 0, None)
    for label in (b"Rune test", b"Inbox", b"Controls"):
        assert controls and name(controls, None) == label
        if label != b"Controls":
            controls = child(controls, 0, None)
    nodes = {}
    for i in range(count(controls, None)):
        node = child(controls, i, None)
        assert node
        nodes[name(node, None)] = node
    # libatspi returns a transfer-full GArray of AtspiRelation pointers.
    class Relations(ctypes.Structure):
        _fields_ = [("data", ctypes.POINTER(obj)), ("len", ctypes.c_uint)]

    relations = bind("accessible_get_relation_set", ctypes.POINTER(Relations), obj, obj)
    kind = bind("relation_get_relation_type", integer, obj)
    targets = bind("relation_get_n_targets", integer, obj)
    target = bind("relation_get_target", obj, obj, integer)
    unref = atspi.g_object_unref
    unref.argtypes = [obj]
    unref.restype = None
    array_unref = atspi.g_array_unref
    array_unref.argtypes = [ctypes.POINTER(Relations)]
    array_unref.restype = None

    def relation(node, expected, other):
        result = relations(node, None)
        assert result and result.contents.len == 1
        link = result.contents.data[0]
        assert kind(link) == expected and targets(link) == 1
        peer = target(link, 0)
        assert peer == other
        unref(peer)
        unref(link)
        array_unref(result)

    hint = child(nodes[b"Popovers"], 0, None)
    assert hint and name(hint, None) == HINT.encode()
    relation(hint, 7, nodes[b"Open"])
    relation(nodes[b"Open"], 8, hint)
    unref(hint)
    assert role(nodes[b"Passcode"], None) == 40
    assert not text(nodes[b"Passcode"])
    assert not actions(nodes[b"Disabled"])
    assert content(text(nodes[b"Draft"]), 0, -1, None).decode() == "aβ 文"
    assert current(value(nodes[b"Scale"]), None) == 7
    send = actions(nodes[b"Send"])
    assert send and action_name(send, 0, None) == b"click"
    assert click(send, 0, None)
    bind("exit", integer)()


def monitor(bus, tree):
    command = ["stdbuf", "-oL", "gdbus", "monitor", "--address", bus.address, "--dest", bus.name]
    with tempfile.TemporaryFile(mode="w+t") as log:
        events = subprocess.Popen(command, stdout=log)
        try:
            exercise(bus, tree)
        finally:
            events.terminate()
            events.wait(timeout=3)
        log.seek(0)
        output = log.read()
    for signal in (
        "TextChanged", "TextCaretMoved", "TextSelectionChanged", "StateChanged",
        "SelectionChanged", "PropertyChange", "ChildrenChanged", "Cache.AddAccessible", "Cache.RemoveAccessible",
    ):
        assert signal in output, (signal, output)
    assert "synthetic-" not in output


def exercise(bus, tree):
    assert bus.get(ROOT, "Application.ToolkitName") == "Rune"
    assert bus.get(ROOT, "Accessible.Name") == "Rune test"
    bus.bus("set-property", ROOT, "Application", "Id", "i", 42, reject=True)
    send, draft, level, disabled, password, opener = [
        tree[key][0][1] for key in ("Send", "Draft", "Scale", "Disabled", "Passcode", "Open")
    ]
    # The popup has one physical parent and an independently discoverable
    # owner. Elision on screen must not shorten its accessible text.
    host, hint = (tree[key][0][1] for key in ("Popovers", HINT))
    assert bus.get(hint, "Accessible.Parent") == tree["Popovers"][0]
    assert bus.call(host, "Accessible.GetChildren") == [[tree[HINT][0]]]
    assert bus.call(opener, "Accessible.GetChildren") == [[]]
    assert bus.call(hint, "Accessible.GetRelationSet") == [[[7, [tree["Open"][0]]]]]
    assert bus.call(opener, "Accessible.GetRelationSet") == [[[8, [tree[HINT][0]]]]]
    assert bus.call(host, "Accessible.GetRelationSet") == [[]]
    assert bus.call(hint, "Text.GetText", "ii", 0, -1) == [HINT]
    assert bus.call(send, "Action.GetName", "i", 0) == ["click"]
    assert bus.call(send, "Component.GetExtents", "u", 1)[0][2:] == [130, 34]
    assert bus.call(send, "Component.GetExtents", "u", 0)[0][2:] == [130, 34]
    assert bus.call(send, "Component.GetExtents", "u", 2)[0][2:] == [130, 34]
    folders = tree["Folders"][0][1]
    assert bus.get(folders, "Selection.NSelectedChildren") == 1
    assert bus.call(folders, "Selection.GetSelectedChild", "i", 0) == [tree["All"][0]]
    assert bus.call(folders, "Selection.SelectChild", "i", 1) == [True]
    eventually(lambda: bus.call(folders, "Selection.IsChildSelected", "i", 1) == [True])
    assert bus.call(folders, "Selection.GetSelectedChild", "i", 0) == [tree["Archive"][0]]
    assert bus.call(folders, "Selection.ClearSelection") == [False]
    assert API + "Action" not in tree["Disabled"][5]
    bus.call(disabled, "Action.DoAction", "i", 0, reject=True)
    assert API + "Text" not in tree["Passcode"][5]
    bus.call(password, "Text.GetText", "ii", 0, -1, reject=True)
    bus.call(password, "EditableText.SetTextContents", "s", "no", reject=True)

    assert bus.call(draft, "Text.GetText", "ii", 0, -1) == ["a🍏β 文"]
    assert API + "Action" not in tree["Draft"][5]
    assert bus.call(draft, "Component.GrabFocus") == [True]
    assert bus.get(draft, "Text.CharacterCount") == 5
    assert bus.call(draft, "Text.GetCharacterAtOffset", "i", 1) == [ord("🍏")]
    assert bus.call(draft, "Text.GetCharacterExtents", "iu", 1, 1)[3] > 0
    assert bus.call(draft, "Text.GetStringAtOffset", "iu", 1, 3) == ["a🍏β 文", 0, 5]
    chars = bus.call(draft, "Text.GetBoundedRanges", "iiiiuuu", 0, 0, 420, 340, 1, 3, 3)[0]
    assert [r[:3] for r in chars] == [[0, 5, "a🍏β 文"]], chars
    first = bus.call(draft, "Text.GetCharacterExtents", "iu", 0, 1)
    chars = bus.call(draft, "Text.GetBoundedRanges", "iiiiuuu", *first, 1, 3, 3)[0]
    assert [r[:3] for r in chars] == [[0, 1, "a"]], chars
    assert bus.call(draft, "Text.GetBoundedRanges", "iiiiuuu", 0, 0, 0, 0, 1, 0, 0) == [[]]
    bus.call(draft, "Text.SetCaretOffset", "u", 1, reject=True)
    bus.call(draft, "EditableText.InsertText", "isi", 0, "β", 1, reject=True)
    too_long = "x" * (64 * 1024 + 1)
    assert bus.call(draft, "EditableText.SetTextContents", "s", too_long) == [False]
    assert bus.call(draft, "Text.GetText", "ii", 0, -1) == ["a🍏β 文"]
    assert bus.call(draft, "Text.SetCaretOffset", "i", 6) == [False]
    assert bus.call(draft, "Text.SetCaretOffset", "i", 2) == [True]
    eventually(lambda: bus.get(draft, "Text.CaretOffset") == 2)
    assert bus.call(draft, "Text.AddSelection", "ii", 1, 2) == [True]
    eventually(lambda: bus.call(draft, "Text.GetNSelections") == [1])
    assert bus.call(draft, "Text.GetSelection", "i", 0) == [1, 2]
    assert bus.call(draft, "EditableText.InsertText", "isi", 2, "!", 1) == [True]
    eventually(lambda: bus.call(draft, "Text.GetText", "ii", 0, -1) == ["a🍏!β 文"])
    assert bus.call(draft, "EditableText.DeleteText", "ii", 1, 3) == [True]
    eventually(lambda: bus.call(draft, "Text.GetText", "ii", 0, -1) == ["aβ 文"])
    assert bus.call(draft, "EditableText.PasteText", "i", 0) == [False]

    assert bus.get(level, "Value.CurrentValue") == 3.0
    bus.bus("set-property", level, "Value", "CurrentValue", "d", 11, reject=True)
    bus.bus("set-property", level, "Value", "CurrentValue", "d", 7)
    eventually(lambda: bus.get(level, "Value.CurrentValue") == 7.0)
    native_client(bus.address)
    sent = bus.tree("Delivered")
    assert sent["Sent"][0][1] == send
    assert bus.call(opener, "Action.DoAction", "i", 0) == [True]
    modal = bus.tree("Close")
    assert "Confirm" in modal and "Sent" not in modal and "Draft" not in modal
    assert HINT not in modal and "Popovers" not in modal and "Open" not in modal
    bus.call(hint, "Accessible.GetRelationSet", reject=True)
    bus.call(send, "Action.DoAction", "i", 0, reject=True)
    assert bus.call(modal["Close"][0][1], "Action.DoAction", "i", 0) == [True]
    restored = bus.tree("Sent")
    assert "Close" not in restored
    restored_hint = restored[HINT][0][1]
    assert bus.call(restored_hint, "Accessible.GetRelationSet") == [[[7, [restored["Open"][0]]]]]


def desktop_test(fixture):
    enable(False)
    bus = Desktop()
    app = subprocess.Popen([str(fixture)])
    try:
        time.sleep(0.25)
        assert app.poll() is None and bus.children() == []
        # A separately provisioned window can use the same private registry
        # without relying on the desktop setting. Its placement and lifetime
        # stay independent of the ordinary desktop window.
        direct = subprocess.Popen(
            [str(fixture)], env=dict(os.environ, RUNE_A11Y_TEST_ADDRESS=bus.address)
        )
        try:
            explicit = bus.attach()
            assert bus.get(ROOT, "Accessible.Name") == "Rune explicit"
            enable(True)
            eventually(lambda: len(bus.children()) == 2)
            assert bus.call(explicit["Quit"][0][1], "Action.DoAction", "i", 0) == [True]
            assert direct.wait(timeout=3) == 0
            eventually(lambda: len(bus.children()) == 1)
        finally:
            if direct.poll() is None:
                direct.terminate()
            direct.wait(timeout=3)
        tree = bus.attach()
        monitor(bus, tree)
        enable(False)
        eventually(lambda: not bus.children())
        previous = bus.name
        enable(True)
        resumed = bus.attach()
        assert bus.name != previous and "Sent" in resumed
        assert bus.call(resumed["Quit"][0][1], "Action.DoAction", "i", 0) == [True]
        assert app.wait(timeout=3) == 0
        eventually(lambda: not bus.children())
    finally:
        if app.poll() is None:
            app.terminate()
        app.wait(timeout=3)


if __name__ == "__main__":
    isolated(desktop_test)
