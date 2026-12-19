"""Run a compiled probe against a fresh, Unix-socket-only PostgreSQL instance."""

import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory


def run(probe):
    with TemporaryDirectory(prefix="rattle-pg-", dir="/tmp") as root:
        env = {"HOME": root, "LC_ALL": "C", "PATH": "/usr/bin:/bin"}
        if initdb := os.environ.get("TEST_INITDB"):
            pg = Path(initdb).resolve().parent
        else:
            pg = Path(subprocess.check_output(["pg_config", "--bindir"], env=env, text=True).strip())
        data = Path(root) / "data"
        subprocess.run([
            pg / "initdb", "-D", data, "--username=tester", "--auth-local=trust",
            "--auth-host=reject", "--no-sync", "--encoding=UTF8", "--no-locale",
        ], env=env, stdout=subprocess.DEVNULL, check=True)
        command = [pg / "pg_ctl", "-D", data, "-s", "-w"]
        settings = f"-c listen_addresses='' -k {root} -c unix_socket_permissions=0700"
        try:
            subprocess.run([
                *command, "-l", Path(root) / "server.log", "-o", settings, "start",
            ], env=env, check=True)
            result = subprocess.run([probe], env=dict(env, TEST_PG_SOCKET=root), stderr=subprocess.PIPE, timeout=25)
            if result.returncode:
                sys.stderr.buffer.write(result.stderr)
                result.check_returncode()
            assert b"private-notice" not in result.stderr
        finally:
            if (data / "postmaster.pid").exists():
                subprocess.run([*command, "-m", "fast", "stop"], env=env, check=True)


if __name__ == "__main__":
    run(sys.argv[1])
