"""Exercise custom RFC 3339 parsers alongside FromStr, flags and environment values."""

from pathlib import Path
from subprocess import run
import sys

binary = Path(sys.argv[1]).absolute()


def schedule(*args, offset=None, error=None):
    env = {} if offset is None else {"SCHEDULE_OFFSET": offset}
    result = run([binary, *args], capture_output=True, env=env, text=True, timeout=5)
    if error is not None:
        assert result.returncode == 1 and not result.stdout, result
        assert error in result.stderr and "secret" not in result.stderr, result
        return result.stderr
    assert result.returncode == 0 and not result.stderr, result
    return result.stdout


meeting = ("preview", "--start", "2024-02-29T23:00:00Z")
assert schedule(*meeting) == "2024-02-29T23:00:00Z\n"
assert schedule(*meeting, offset="+02:00") == "2024-03-01T01:00:00+02:00\n"
assert schedule("--offset", *meeting, offset="+02:00") == "2024-02-29T23:00:00Z\n"
assert schedule(*meeting, "--offset", "-v", offset="secret") == "2024-02-29T23:00:00Z\n0 excluded dates\n"
assert schedule("preview", "--start=2024-02-29T23:00:00.123400+03:00", "--repeat") == (
    "2024-02-29T20:00:00.1234Z\nDaily at 20:00:00.1234\n"
)
assert schedule("--offset=-03:00", *meeting, offset="secret") == "2024-02-29T20:00:00-03:00\n"
assert schedule("-v", *meeting, "-v", "--skip=2024-03-01,2024-03-05", "--skip", "2024-03-06",
                "--repeat", "--at", "08:30", "--offset", "+01:00", offset="+04:00") == (
    "2024-03-01T00:00:00+01:00\nDaily at 08:30:00\n3 excluded dates\n"
    "- 2024-03-01\n- 2024-03-05\n- 2024-03-06\n"
)
assert schedule("-vvv", *meeting).endswith("0 excluded dates\n")
assert schedule(*meeting, "--quiet", "--repeat").count("\n") == 1
assert "SCHEDULE_OFFSET" in schedule("preview", "--help", offset="secret")
schedule(*meeting, offset="secret", error="Invalid value for --offset")
schedule(*meeting, "--skip", "2023-02-29", error="Invalid value for --skip")
schedule(*meeting, "--skip", "2024-02-01,,2024-02-03", error="Supply")
schedule(*meeting, "--at", "08:30", error="requires --repeat")
schedule("-q", *meeting, "--verbose", error="either --verbose or --quiet")
schedule("-" + "v" * 256, *meeting, error="Invalid value for --verbose")
schedule("preview", "--start", "invalid-secret", error="Invalid value for --start")

# These shorter ISO spellings are accepted by the general date/time parser.
# The schedule's field-specific RFC 3339 parsers require seconds and separators.
schedule("preview", "--start=2024-02-29T23:00Z", error="Invalid value for --start")
schedule(*meeting, "--offset=+0100", error="Invalid value for --offset")
schedule(*meeting, "--skip=20240301", error="Invalid value for --skip")
schedule(*meeting, offset="-00:00", error="Invalid value for --offset")
schedule(*meeting, "--skip=2024-03-01,secret", error="Invalid value for --skip")
schedule(*meeting, "--repeat", "--at=secret", error="Invalid value for --at")
