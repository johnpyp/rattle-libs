"""Integration tests against a real tmux PTY, including independent CLI calls."""

import json
import os
from pathlib import Path
import secrets
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch
from zipfile import ZipFile

from tools.screens import Screen, snapshots

HERE = Path(__file__).absolute().parent
READY = HERE / "snapshots/ready.txt"
APP = [sys.executable, str(HERE / "fixture.py")]
CLI = [sys.executable, "-m", "tools.screens"]


class Screens(unittest.TestCase):
    def test_whole_screen_and_diff_without_implicit_updates(self):
        with Screen(APP, width=40, height=6) as term:
            term.assert_snapshot(READY)
            self.assertIn("\x1b[38;2;119;237;187m", term.capture(ansi=True))
            plain, sgr = term.home / "menu.txt", term.home / "menu.ansi"
            with self.assertRaisesRegex(AssertionError, "Missing snapshot"):
                term.assert_snapshot(plain)
            self.assertFalse(plain.exists())
            with patch.dict(os.environ, RATTLE_CAPTURE_SNAPSHOTS="0"):
                term.assert_snapshot(plain, update=True)
                term.assert_snapshot(sgr, update=True, ansi=True)
            term.send("Down")
            screen = term.wait_until(
                lambda text: "> Second" in text and "> First" not in text, "only Second selected"
            )
            self.assertIn("> Second", screen)
            with self.assertRaises(AssertionError) as failure:
                term.assert_snapshot(plain, timeout=0)
            self.assertIn("-> First", str(failure.exception))
            self.assertIn("+> Second", str(failure.exception))
            self.assertEqual(plain.read_bytes(), READY.read_bytes())
            with self.assertRaises(AssertionError) as failure:
                term.assert_snapshot(sgr, ansi=True, timeout=0)
            self.assertIn("\\x1b", str(failure.exception))
            term.send("Up")
            term.assert_snapshot(sgr, ansi=True)
            with self.assertRaisesRegex(AssertionError, "Expected 'absent'"):
                term.wait_for("absent", timeout=0.02)

    def test_private_lifetime_literal_argv_and_sanitized_environment(self):
        program = """import os, sys
from pathlib import Path
assert not os.environ.get("FAKE_CREDENTIAL")
assert os.environ["LABEL"] == "local"
assert os.environ["TMUX"].startswith(str(Path.home().parent / "socket"))
assert sys.argv[1:] == [";", "kill-server", "$(echo bad)", "#{window_name}"]
assert Path.cwd() == Path.home().parent / "work"
Path.home().joinpath("marker").touch()
Path(os.environ["XDG_STATE_HOME"], "other").touch()
print("Isolated")
"""
        args = [sys.executable, "-c", program, ";", "kill-server", "$(echo bad)", "#{window_name}"]
        with patch.dict(os.environ, FAKE_CREDENTIAL="secret", TMUX="not-a-server", XDG_STATE_HOME="/invalid"):
            with self.assertRaisesRegex(RuntimeError, "intentional"):
                with Screen(args, env={"LABEL": "local"}) as term:
                    root = term.root
                    term.wait_for("Isolated")
                    self.assertTrue((term.home / "marker").exists())
                    self.assertTrue((term.state_home / "other").exists())
                    self.assertEqual(root.stat().st_mode & 0o077, 0)
                    raise RuntimeError("intentional")
            self.assertFalse(root.exists())
        for name in ("..", "bad/name", "-S", ""):
            with self.assertRaises(ValueError):
                Screen.attach(name)
        with self.assertRaises(ValueError):
            Screen(APP, env={"HOME": "/invalid"}).start()

    @patch.dict(os.environ, RATTLE_CAPTURE_SNAPSHOTS="0")
    def test_named_cli_across_processes(self):
        name = "menu-" + secrets.token_hex(8)

        def run(*args, data="", ok=True):
            result = subprocess.run(
                [*CLI, args[0], name, *args[1:]], input=data, text=True, capture_output=True, timeout=10
            )
            if ok:
                self.assertEqual(result.returncode, 0, result.stderr)
            else:
                self.assertNotEqual(result.returncode, 0)
            return result.stdout if ok else result.stderr

        with Screen(APP) as other:
            other.wait_for("Ready")
            run("start", "--width", "40", "--height", "6", "--", *APP)
            try:
                named = Screen.attach(name)
                self.assertNotEqual(other.root, named.root)
                self.assertEqual(run("wait", "Ready"), READY.read_text())
                self.assertIn("already in use", run("start", "--", *APP, ok=False))
                run("send", "Down")
                run("wait", "> Second")
                self.assertIn("> First", other.capture())
                run("type", "界 e\u0301 #{pane_id};")
                run("send", "Enter")
                run("wait", "Typed 界 e\u0301 #{pane_id};")
                run("paste", data="one\ntwo")
                run("wait", "Paste one↵two")
                run("resize", "57", "9")
                run("wait", "57 × 9")
                self.assertEqual(len(run("capture").splitlines()), 9)
                self.assertIn("\x1b[", run("capture", "--ansi"))
                saved = str(other.home / "saved.txt")
                run("snapshot", saved, "--update")
                run("snapshot", saved)
                run("send", "Up")
                run("wait", "> First")
                self.assertIn("+++ actual", run("snapshot", saved, "--timeout", "0", ok=False))
            finally:
                run("stop")
            self.assertFalse(named.root.exists())
            self.assertIn("No screen named", run("capture", ok=False))
            other.wait_for("> First")

    def test_failed_start_releases_name_and_single_argument_never_uses_a_shell(self):
        name = "test-" + secrets.token_hex(8)
        with Screen(APP) as host:
            path = host.home / "program ; echo unexpected"
            with self.assertRaisesRegex(ValueError, "Cannot execute"):
                Screen([path], name=name).start()
            path.write_text("#!/usr/bin/env python3\nimport os\nprint(os.getcwd())\n")
            path.chmod(0o700)
            with Screen([path], name=name, cwd=host.home, width=100) as term:
                screen = term.wait_for(str(host.home))
                self.assertNotIn("unexpected", screen)
                with self.assertRaises(ValueError):
                    term.send(";", "kill-server")
                self.assertEqual(term.capture(), screen)

    def test_braille_dot_positions(self):
        from tools.screens.render import _braille

        centers = [(2, 2), (2, 7), (2, 12), (7, 2), (7, 7), (7, 12), (2, 17), (7, 17)]
        for mask in range(256):
            expected = {point for bit, point in enumerate(centers) if mask & (1 << bit)}
            self.assertEqual(set(_braille(chr(0x2800 + mask), 10, 20)), expected)

    def test_export_real_rgb_and_indexed_colors(self):
        try:
            from PIL import Image
        except ImportError:
            self.skipTest("Optional PNG test requires Pillow")
        with Screen(APP, width=40, height=6) as term:
            term.wait_for("Ready")
            file = term.home / "screen.png"
            term.png(file)
            with Image.open(file) as image:
                self.assertEqual(image.format, "PNG")
                self.assertEqual(image.width % 40, 0)
                self.assertEqual(image.height % 6, 0)
                self.assertEqual(image.getpixel((0, 0)), (16, 32, 64))
                colors = {rgb for _, rgb in image.getcolors(1 << 20)}
                self.assertIn((119, 237, 187), colors)
                self.assertIn((255, 175, 0), colors)
        # tmux can carry one color run across a soft wrap.
        program = 'print("\\x1b[48;2;120;121;122m12345678", end="")'
        with Screen([sys.executable, "-c", program], width=4, height=3) as term:
            term.wait_for("5678")
            file = term.home / "wrapped.png"
            term.png(file)
            with Image.open(file) as image:
                self.assertEqual(image.getpixel((0, image.height // 3)), (120, 121, 122))
        with Screen([sys.executable, "-c", 'print("⠁⢀⠀⣿")'], width=6, height=3) as term:
            term.wait_for("⠁⢀⠀⣿")
            file = term.home / "braille.png"
            term.png(file)
            with Image.open(file) as image:
                cw, ch = image.width // 6, image.height // 3
                top = [image.getpixel((i * cw + cw // 4, ch // 8)) for i in range(4)]
                bottom = [image.getpixel((i * cw + 3 * cw // 4, 7 * ch // 8)) for i in range(4)]
                ink, bg = (229, 229, 229), (0, 0, 0)
                self.assertEqual(top, [ink, bg, bg, ink])
                self.assertEqual(bottom, [bg, ink, bg, ink])


class Captures(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.workspace = self.root / "workspace"
        self.path = self.workspace / "app/snapshots/menu/ready.txt"
        self.path.parent.mkdir(parents=True)
        self.path.write_bytes(READY.read_bytes())
        self.outputs = self.root / "outputs"
        self.outputs.mkdir()
        self.capture = {
            "RATTLE_CAPTURE_SNAPSHOTS": "1",
            "TEST_SRCDIR": str(self.root),
            "TEST_WORKSPACE": self.workspace.name,
            "TEST_UNDECLARED_OUTPUTS_DIR": str(self.outputs),
        }

    def archive(self, name="outputs.zip"):
        path = self.root / name
        with ZipFile(path, "w") as archive:
            for file in self.outputs.iterdir():
                archive.write(file, file.name)
        return path

    def command(self, *args, ok=True):
        result = subprocess.run(
            [*CLI, "review", *args], text=True, capture_output=True, timeout=10,
            env={**os.environ, "BUILD_WORKSPACE_DIRECTORY": str(self.workspace)},
        )
        self.assertEqual(result.returncode == 0, ok, result.stderr)
        return result

    def test_real_delayed_redraw_repeated_visit_and_explicit_approval(self):
        class Redraw(Screen):
            pending = False

            def capture(self, *, ansi=False):
                current = super().capture(ansi=ansi)
                if self.pending:
                    self.pending = False
                    self.send("Down")
                return current

        with Redraw(APP, width=40, height=6) as term, patch.dict(os.environ, self.capture):
            term.wait_for("Ready")
            term.pending = True
            term.assert_snapshot(self.path)
            changed = term.capture()
            self.assertIn("> Second", changed)
            term.assert_snapshot(self.path)
            term.send("Up")
            term.wait_for("> First")
            with self.assertRaisesRegex(AssertionError, "repeated visits"):
                term.assert_snapshot(self.path)
            with self.assertRaisesRegex(AssertionError, "Expected"):
                term.wait_for("Never drawn", timeout=0)
        self.assertEqual(len(list(self.outputs.iterdir())), 1)
        archive = self.archive()
        preview = self.command(self.root / "absent.zip", archive)
        self.assertIn("missing capture archive", preview.stderr)
        self.assertIn("--- app/snapshots/menu/ready.txt", preview.stdout)
        self.assertIn("+> Second", preview.stdout)
        self.assertEqual(self.path.read_bytes(), READY.read_bytes())
        self.command(archive, "--apply")
        self.assertEqual(self.path.read_text(), changed)
        self.assertIn("0 changed", self.command(archive).stdout)

    def test_capture_never_creates_updates_or_publishes_an_unsettled_screen(self):
        with Screen(APP, width=40, height=6) as term, patch.dict(os.environ, self.capture):
            term.wait_for("Ready")
            missing = self.path.with_name("absent.txt")
            with self.assertRaisesRegex(AssertionError, "Missing snapshot"):
                term.assert_snapshot(missing)
            with self.assertRaisesRegex(ValueError, "local update"):
                term.assert_snapshot(missing, update=True)
            with self.assertRaisesRegex(AssertionError, "did not settle"):
                term.assert_snapshot(self.path, timeout=0)
            self.assertFalse(missing.exists())
            self.assertEqual(list(self.outputs.iterdir()), [])

    def test_stale_or_conflicting_inputs_reject_the_whole_batch(self):
        second = self.path.with_name("second.txt")
        second.write_text("Before\n")
        with patch.dict(os.environ, self.capture):
            for path in (self.path, second):
                snapshots.record(snapshots.capture_target(path), path.read_text(), "After\n")
        archive = self.archive()
        second.write_text("Edited locally\n")
        error = self.command(archive, "--apply", ok=False)
        self.assertIn("changed since capture", error.stderr)
        self.assertEqual(self.path.read_bytes(), READY.read_bytes())
        self.assertEqual(second.read_text(), "Edited locally\n")
        with patch.dict(os.environ, self.capture):
            target = snapshots.capture_target(second)
            target[0].unlink()
            snapshots.record(target, second.read_text(), "Different\n")
        error = self.command(archive, self.archive("other.zip"), "--apply", ok=False)
        self.assertIn("Conflicting", error.stderr)
        self.assertEqual(self.path.read_bytes(), READY.read_bytes())

    def test_refuse_non_snapshot_paths_missing_files_and_links(self):
        with patch.dict(os.environ, self.capture):
            target = snapshots.capture_target(self.path)
            snapshots.record(target, self.path.read_text(), "Changed\n")
        archive = self.archive()
        outside = self.root / "outside.txt"
        self.path.rename(outside)
        self.command(archive, "--apply", ok=False)
        self.assertFalse(self.path.exists())
        self.path.symlink_to(outside)
        self.command(archive, "--apply", ok=False)
        self.path.unlink()
        os.link(outside, self.path)
        self.command(archive, "--apply", ok=False)
        self.path.unlink()
        self.path.parent.rmdir()
        self.path.parent.symlink_to(self.root)
        outside = outside.rename(self.root / "ready.txt")
        self.command(archive, "--apply", ok=False)
        self.assertEqual(outside.read_bytes(), READY.read_bytes())
        data = json.loads(target[0].read_bytes())
        for name in ("../snapshots/file.txt", "/snapshots/file.txt", "src/app.txt",
                     "snapshots/../file.txt", "snapshots/file.py", "snapshots/.hidden.txt"):
            target[0].write_text(json.dumps({**data, "path": name}))
            self.assertIn("relative path", self.command(self.archive(), "--apply", ok=False).stderr)


if __name__ == "__main__":
    if len(sys.argv) > 1 and Path(sys.argv[1]).name == "screen":
        CLI = [str(Path(sys.argv.pop(1)).absolute())]
    unittest.main()
