"""Exercise opt-in registration on the fixture's display and a private D-Bus."""

from pathlib import Path
import sys

from tools.desktop import Desktop


with Desktop([Path(sys.argv[1]).absolute()], width=240, height=100) as desk:
    desk.wait_for_title("Window ready")
    desk.send("C-M-x")
    desk.wait_for_title("Unrelated chord")
    desk.send("C-M-k")
    desk.wait_for_title("Background received")
    desk.send("C-M-k")
    desk.wait_for_title("Released")
    desk.close_window()
    desk.wait_for_exit()
