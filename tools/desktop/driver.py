"""Drive one real window on a fresh private Xvfb server."""

import math
import os
from pathlib import Path
import subprocess
import time

from .capture import Capture, dimensions
from .keys import sequence
from .session import Session


def _seconds(value):
    if not math.isfinite(value) or value < 0:
        raise ValueError("Use a finite nonnegative timeout.")
    return value


def _artifacts(name, actual, diff=None):
    folder = os.environ.get("TEST_UNDECLARED_OUTPUTS_DIR")
    if not folder:
        return ""
    stem = f"desktop-{Path(name).stem}"
    actual.png(Path(folder) / f"{stem}-actual.png")
    if diff:
        diff.png(Path(folder) / f"{stem}-diff.png")
    return f" See {stem}-actual.png in the test outputs."


class Desktop:
    """A focused native client owned for the duration of a with block."""

    def __init__(
        self, argv, *, width=1200, height=800, cwd=None, env=None, timeout=12.0, title=None, screen=None
    ):
        self._session = Session(argv, cwd, env)
        self._requested = dimensions(width, height)
        self._screen = dimensions(*(screen or (max(2560, width), max(1600, height))))
        if width > self._screen[0] or height > self._screen[1]:
            raise ValueError("Use a larger private screen for this window size.")
        self._title = title
        self._window = None
        self.timeout = _seconds(timeout)
        if not self.timeout:
            raise ValueError("Startup timeout must be positive.")

    @property
    def root(self):
        return self._session.root

    @property
    def home(self):
        return self._session.home

    @property
    def state_home(self):
        return self._session.state_home

    @property
    def _display(self):
        self._session.check()
        return self._session.display

    @property
    def title(self):
        return self._display.title(self._window)

    @property
    def size(self):
        return self._display.geometry(self._window)[2:]

    def _deadline(self, timeout):
        return time.monotonic() + (self.timeout if timeout is None else _seconds(timeout))

    def _search(self):
        deadline = self._deadline(None)
        previous = None
        while True:
            windows = list(self._display.windows())
            matches = [
                (wid, box)
                for wid, box, title in windows
                if min(box[2:]) > 1 and (not self._title or self._title in title)
            ]
            if len(matches) == 1 and previous == matches[0]:
                return previous[0]
            previous = matches[0] if len(matches) == 1 else None
            if time.monotonic() >= deadline:
                names = [name for _, _, name in windows]
                raise AssertionError(
                    f"Expected one stable visible window matching {self._title!r}. "
                    f"Found {names!r}. {self._session.log()}"
                )
            time.sleep(0.04)

    def start(self):
        self._session.start(self._screen, self.timeout)
        try:
            self._window = self._search()
            self.resize(*self._requested)
            self._display.focus(self._window)
            if self._screen != self._requested:
                self.park()
            # SDL suppresses the activation click. Let the focus notification
            # reach the newly mapped client before injecting the first event.
            time.sleep(0.14)
            self._display.check_focus(self._window)
            return self
        except BaseException:
            self.stop()
            raise

    def close_window(self):
        """Send the normal window-close request. The client may ask for confirmation."""
        self._display.close_window(self._window)

    def wait_for_exit(self, *, timeout=None):
        """Require clean process exit, independently of teardown."""
        seconds = self.timeout if timeout is None else _seconds(timeout)
        try:
            status = self._session.app.wait(timeout=seconds)
        except subprocess.TimeoutExpired:
            raise AssertionError(f"Application still running after {seconds:g} seconds.") from None
        if status:
            raise AssertionError(f"Application exited with {status}. {self._session.log()}")

    def stop(self):
        self._window = None
        self._session.stop()

    def __enter__(self):
        return self.start()

    def __exit__(self, *exc):
        self.stop()

    def wait_for_title(self, part, *, timeout=None):
        deadline = self._deadline(timeout)
        while True:
            title = self.title
            if part in title:
                return title
            if time.monotonic() >= deadline:
                raise AssertionError(f"Expected {part!r} in title {title!r}.")
            time.sleep(0.025)

    def resize(self, width, height):
        dimensions(width, height)
        if width > self._screen[0] or height > self._screen[1]:
            raise ValueError("Use a larger private screen for this window size.")
        self._display.resize(self._window, width, height)
        deadline = self._deadline(None)
        while self.size != (width, height):
            if time.monotonic() >= deadline:
                raise AssertionError(f"Expected window size {(width, height)}, received {self.size}.")
            time.sleep(0.025)

    def _input(self):
        display = self._display
        display.check_focus(self._window)
        return display

    def _keys(self, keys, literal):
        display = self._input()
        for group in sequence(display, keys, literal=literal):
            display.chord(group)
        display.check_focus(self._window)

    def send(self, *keys):
        """Press named keys and chords such as Down, Enter, C-k and S-Tab."""
        if not keys:
            raise ValueError("Pass at least one key.")
        self._keys(keys, False)

    def type(self, text):
        """Type literal printable characters with the private server's keymap."""
        if not isinstance(text, str):
            raise TypeError("Pass a string to type().")
        self._keys(text, True)

    def _point(self, x, y, *, captured=False):
        left, top, w, h = self._display.geometry(self._window)
        if type(x) is not int or type(y) is not int:
            raise ValueError("Use integer pixel coordinates.")
        if captured:
            if not (0 <= left + x < self._screen[0] and 0 <= top + y < self._screen[1]):
                raise ValueError("Drag endpoint lies outside the private screen.")
        elif not (0 <= x < w and 0 <= y < h):
            raise ValueError(f"Point {(x, y)} lies outside the {w} by {h} window.")
        return left + x, top + y

    def move(self, x, y):
        display = self._input()
        display.move(*self._point(x, y))
        display.check_focus(self._window)

    def park(self):
        """Move outside the client for a frame without a hover target."""
        display = self._input()
        left, top, w, h = display.geometry(self._window)
        x, y = self._screen[0] - 1, self._screen[1] - 1
        if left <= x < left + w and top <= y < top + h:
            if left <= 0 and top <= 0:
                raise ValueError("A full-screen window leaves no room to park the pointer.")
            x, y = 0, 0
        display.move(x, y)
        display.check_focus(self._window)

    def _click(self, x, y, button, count):
        display = self._input()
        display.move(*self._point(x, y))
        for _ in range(count):
            display.button(button, True)
            display.button(button, False)
        display.check_focus(self._window)

    def click(self, x, y, *, button=1, count=1):
        if button not in (1, 2, 3) or count not in (1, 2, 3):
            raise ValueError("Use buttons 1 to 3 and a single, double or triple click.")
        self._click(x, y, button, count)

    def scroll(self, x, y, steps=1):
        """Positive clicks move toward the end of the document."""
        if type(steps) is not int or not 1 <= abs(steps) <= 100:
            raise ValueError("Use 1 to 100 positive or negative scroll steps.")
        self._click(x, y, 5 if steps > 0 else 4, abs(steps))

    def drop_files(self, paths, x, y):
        """Offer local fixture files in order. Acceptance precedes the application's read."""
        base = (self.root / "work").resolve()
        uris = []
        for path in paths:
            path = Path(path).resolve(strict=True)
            if not path.is_relative_to(base) or not path.is_file():
                raise ValueError("Drop only fixture files created under desk.root / 'work'.")
            uris.append(path.as_uri() + "\r\n")
        display = self._input()
        display.drop_files(self._window, *self._point(x, y), "".join(uris).encode("ascii"))
        display.check_focus(self._window)

    def drag(self, x1, y1, x2, y2, *, button=1):
        if button not in (1, 2, 3):
            raise ValueError("Use a mouse button between 1 and 3.")
        display = self._input()
        left, top = self._point(x1, y1)
        right, bottom = self._point(x2, y2, captured=True)
        display.move(left, top)
        display.button(button, True)
        for i in range(1, 9):
            display.move(left + (right - left) * i // 8, top + (bottom - top) * i // 8)
        display.button(button, False)
        display.check_focus(self._window)

    def capture(self):
        """Return visible client pixels, excluding the X11 pointer sprite."""
        return Capture(*self._display.capture(self._window))

    def png(self, path):
        return self.capture().png(path)

    def _until(self, predicate, explain, timeout):
        deadline = self._deadline(timeout)
        while True:
            frame = self.capture()
            if predicate(frame):
                return frame
            remaining = deadline - time.monotonic()
            if remaining <= 0:
                raise AssertionError(explain(frame))
            time.sleep(min(0.03, remaining))

    def wait_until(self, predicate, description, *, timeout=None):
        def failure(frame):
            output = _artifacts("timeout", frame)
            return f"Expected {description} in {self.title!r} {frame.size}.{output}"

        return self._until(predicate, failure, timeout)

    def settled(self, *, timeout=None, quiet=0.18):
        _seconds(quiet)
        previous, since = None, None

        def stable(frame):
            nonlocal previous, since
            now = time.monotonic()
            if frame != previous:
                previous, since = frame, now
            return now - since >= quiet

        return self.wait_until(stable, f"an unchanged frame for {quiet:g} seconds", timeout=timeout)

    def assert_snapshot(self, path, *, update=False, timeout=None):
        """Require a whole matching frame. Only explicit updates write baselines."""
        path = Path(path)
        if update is True:
            return self.settled(timeout=timeout).png(path)
        if not path.is_file():
            output = _artifacts(path, self.capture() if timeout == 0 else self.settled(timeout=timeout))
            raise AssertionError(f"Missing snapshot {path}. Review it before updating.{output}")
        expected = Capture.load(path)

        def failure(frame):
            summary, diff = frame.difference(expected)
            output = _artifacts(path, frame, diff)
            return f"Desktop snapshot {path} failed. {summary}{output}"

        return self._until(expected.__eq__, failure, timeout)
