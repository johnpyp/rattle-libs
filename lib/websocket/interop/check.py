"""Run Autobahn case files against the standalone loopback peer via Kosoku."""

import argparse
import asyncio
from collections import Counter

from kosoku import FailureError, run_fuzzingclient, run_fuzzingserver


async def test_server(binary, cases):
    peer = await asyncio.create_subprocess_exec(binary, stdout=asyncio.subprocess.PIPE)
    try:
        address = (await peer.stdout.readline()).decode().strip()
        assert address.startswith("127.0.0.1:")
        return await run_fuzzingclient(f"ws://{address}", cases, concurrency=2)
    finally:
        if peer.returncode is None:
            peer.terminate()
        await peer.wait()


async def test_client(binary, cases):
    async with run_fuzzingserver(cases=cases, host="127.0.0.1", port=0) as server:
        peer = await asyncio.create_subprocess_exec(binary, str(server.port))
        try:
            if await peer.wait() != 0:
                raise RuntimeError("Loopback client exited early")
            return await asyncio.wait_for(server.get_result(), timeout=30)
        finally:
            if peer.returncode is None:
                peer.terminate()
                await peer.wait()


async def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("binary")
    parser.add_argument("cases", nargs="*", help="Optional case IDs or globs")
    parser.add_argument("--role", choices=["client", "server", "both"], default="both")
    args = parser.parse_args()
    failed = False
    for role, check in [("server", test_server), ("client", test_client)]:
        if args.role not in {role, "both"}:
            continue
        try:
            results = await asyncio.wait_for(check(args.binary, args.cases or None), timeout=3600)
        except FailureError as error:
            results = error.results
        counts = Counter((r.behavior.value, r.behavior_close.value) for r in results)
        print(role, len(results), dict(counts), flush=True)
        if not results or (not args.cases and len(results) != 517):
            raise RuntimeError("Incomplete case set for Kosoku 0.1.0")
        for result in results:
            if not result.passed:
                failed = True
                print(role, result.case_id, result.result, result.result_close)
    if failed:
        raise SystemExit(1)


if __name__ == "__main__":
    asyncio.run(main())
