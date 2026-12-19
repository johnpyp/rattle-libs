"""Native desktop tests confined to a disposable Xvfb."""

from .capture import Capture
from .driver import Desktop

__all__ = ["Capture", "Desktop"]
