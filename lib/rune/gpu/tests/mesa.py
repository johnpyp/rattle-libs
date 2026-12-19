"""Force llvmpipe and use no real GPU, user configuration or display."""

import os
import subprocess
import sys
import tempfile

with tempfile.TemporaryDirectory() as home:
    env = {
        "HOME": home,
        "XDG_RUNTIME_DIR": home,
        "EGL_PLATFORM": "surfaceless",
        "LIBGL_ALWAYS_SOFTWARE": "1",
        "GALLIUM_DRIVER": "llvmpipe",
        "LP_NUM_THREADS": "1",
        "MESA_SHADER_CACHE_DISABLE": "true",
        "RUNE_TEST_MESA": "1",
    }
    subprocess.run([sys.argv[1]], env=env, check=True, timeout=40)
