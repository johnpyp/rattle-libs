"""End-to-end checks with a disposable Xvfb and a native Rune client."""

import os
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

from tools.desktop import Capture, Desktop

APP = Path(sys.argv.pop(1)).absolute()


class NativeWindow(unittest.TestCase):
    @patch.dict(os.environ, DISPLAY=":invalid", UNRELATED_CREDENTIAL="example")
    def test_native_window_receives_literal_argv_input_resize_and_close(self):
        args = [";", "$(false)", "two words"]
        with Desktop([APP, *args], width=224, height=116, title="Test Δ") as d:
            root = d.root
            self.assertEqual(root.stat().st_mode & 0o077, 0)
            self.assertEqual((d.home / "argv").read_text().splitlines(), args)
            self.assertTrue(d.state_home.is_dir())
            d.wait_for_title("224x116")
            first = d.settled()
            self.assertEqual(first.size, (224, 116))
            self.assertEqual(first.pixel(0, 0), (18, 35, 52))
            d.type("Test /model #1?")
            d.wait_for_title("[Test /model #1?]")
            typed = d.wait_until(lambda frame: frame.pixel(0, 0) == (255, 63, 98), "typed indicator")
            self.assertEqual(typed.changed(first), 1)
            self.assertEqual(typed.crop(0, 0, 2, 1).rgb, bytes([255, 63, 98, 18, 35, 52]))
            d.type(" éΔ日本⚡")
            d.wait_for_title("[Test /model #1? éΔ日本⚡]")
            d.send("C-k", "S-Tab")
            d.wait_for_title("backtab []")
            d.send("Enter")
            d.wait_for_title("entered")
            d.click(28, 52)
            d.wait_for_title("press 28,52 to 28,52")
            d.drag(24, 27, 64, 31)
            d.wait_for_title("press 24,27 to 64,31")
            d.scroll(20, 10, -1)
            d.wait_for_title("up")
            d.scroll(20, 10)
            d.wait_for_title("down")
            d.park()
            d.wait_for_title("left")
            d.resize(282, 130)
            d.wait_for_title("282x130")
            self.assertEqual(d.capture().size, (282, 130))
            d.close_window()
            d.wait_for_exit()
        self.assertFalse(root.exists())
        self.assertEqual(os.environ["DISPLAY"], ":invalid")

    def test_snapshot_diff_hard_failure_and_isolated_artifacts(self):
        with TemporaryDirectory() as temp:
            folder = Path(temp)
            path = folder / "fixture.png"
            outputs = folder / "outputs"
            outputs.mkdir()
            with patch.dict(os.environ, TEST_UNDECLARED_OUTPUTS_DIR=str(outputs)):
                with Desktop(
                    [APP], width=170, height=88, env={"XDG_STATE_HOME": folder / "test-profile"}
                ) as d:
                    self.assertEqual(d.state_home, folder / "test-profile")
                    with self.assertRaisesRegex(AssertionError, "Missing snapshot"):
                        d.assert_snapshot(path)
                    self.assertFalse(path.exists())
                    clean = d.assert_snapshot(path, update=True)
                    self.assertEqual(clean, Capture.load(path))
                    d.type("x")
                    d.wait_for_title("[x]")
                    with self.assertRaisesRegex(AssertionError, "1 of 14960 pixels changed"):
                        d.assert_snapshot(path, timeout=0)
                    actual = Capture.load(outputs / "desktop-fixture-actual.png")
                    diff = Capture.load(outputs / "desktop-fixture-diff.png")
                    self.assertEqual(diff.pixel(0, 0), (255, 32, 145))
                    self.assertEqual(actual.pixel(0, 0), (255, 63, 98))
                    self.assertEqual(clean, Capture.load(path))
                    d.send("C-k")
                    self.assertEqual(d.assert_snapshot(path), clean)
                    with self.assertRaisesRegex(AssertionError, "impossible"):
                        d.wait_until(lambda frame: False, "impossible", timeout=0)

    def test_concurrent_displays_have_separate_input_and_profiles(self):
        with Desktop([APP], width=220, height=128) as first:
            first.type("first")
            first.wait_for_title("[first]")
            with Desktop([APP], width=220, height=128) as second:
                self.assertNotEqual(first.home, second.home)
                second.wait_for_title("[]")
                self.assertEqual(first.capture().changed(second.capture()), 1)
                second.type("second")
                second.wait_for_title("[second]")
                first.send("C-k")
                first.wait_for_title("[]")
                self.assertIn("[second]", second.title)
            first.type("active")
            first.wait_for_title("[active]")

    def test_invalid_input_is_rejected_without_partial_dispatch(self):
        with Desktop([APP], width=180, height=90) as d:
            with self.assertRaises(ValueError):
                d.send("a", "Unknown-Key")
            with self.assertRaises(ValueError):
                d.type("b\x00")
            with self.assertRaises(ValueError):
                d.click(-1, 0)
            with self.assertRaises(ValueError):
                d.resize(2810, 1890)
            d.type("q")
            d.wait_for_title("[q]")

    def test_cannot_select_an_existing_display_or_reuse_personal_profiles(self):
        for variable in (
            "HOME",
            "DISPLAY",
            "WAYLAND_DISPLAY",
            "XAUTHORITY",
            "XDG_RUNTIME_DIR",
            "XDG_STATE_HOME",
        ):
            with self.assertRaises(ValueError):
                Desktop([APP], env={variable: "/"}).start()
        with self.assertRaises(TypeError):
            Desktop("an application")
        app = Desktop([sys.executable, "-c", "raise SystemExit(7)"], timeout=2)
        with self.assertRaisesRegex(RuntimeError, "exited with 7"):
            app.start()
        self.assertIsNone(app.root)


if __name__ == "__main__":
    unittest.main()
