"""Black-box replay tests using only generated, disposable inputs."""

import json
from pathlib import Path
from random import Random
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest


HELPER = "async (cmd,max_output_tokens=1800)=>text((await tools.exec_command({cmd,max_output_tokens})).output)"
INSTALL = f"store('', '{HELPER}')"
INVOKE = "await eval(load(''))('fixture')"
MARKER = "synthetic-cell-marker"
EARLY = "2026-01-01T01:59:59+02:00"
CUTOFF = "2026-01-01T00:00:00+00:00"


def variations():
    """Predict the stream from the chosen actions, without interpreting any JS."""
    rng = Random(0xC0DEC)
    keys = ["", "one", "quoted'key", 'two "words"', "back\\slash", "spectrum ☀", "line\nbreak"]
    # Distinct print counts make overwriting a stored helper observable.
    helpers = [
        (HELPER, 1),
        ("async (cmd, max_output_tokens = 1800) => {"
         "const {output}=await tools.exec_command({cmd,max_output_tokens}); text(output); notify(output)}", 2),
        ("(async function(cmd, max_output_tokens=1800) {"
         "const r=await tools.exec_command({cmd,max_output_tokens}); text(r); text(r.output); text(cmd)})", 3),
    ]
    state = {}
    for step in range(108):
        reset = step % 18 == 0
        if reset:
            state.clear()
        key = rng.choice(keys)
        quoted = json.dumps(key, ensure_ascii=False)
        source = []
        if rng.randrange(3) == 0:
            helper, prints = rng.choice(helpers)
            state[key] = prints
            source.append(f"store({quoted}, {json.dumps(helper)})")
        if key not in state:
            source.append(f"await eval(load({quoted}))('fixture')")
            expected = {"loads": 1, "missing": 1, "diagnostic": "not callable"}
        else:
            batches = rng.randint(1, 3)
            calls = 0
            for _ in range(batches):
                width = rng.choice([1, 1, 2, 4, 8])
                calls += width
                args = rng.choice(["'fixture'", "'fixture', 0", "'fixture', 1800"])
                invoke = f"eval( load( {quoted} ) )({args})"
                if width == 1:
                    source.append("await " + invoke)
                else:
                    source.append("await Promise.all([" + ", ".join([invoke] * width) + "])")
            expected = {"tools": calls, "loads": calls, "prints": calls * state[key], "checkpoints": batches}
        yield {"source": ";\n".join(source), "reset": reset}, expected


def event(identifier, source, timestamp=EARLY):
    payload = {"type": "custom_tool_call", "name": "exec", "input": source}
    if identifier is not None:
        payload["call_id"] = identifier
    return {"type": "response_item", "payload": payload, "timestamp": timestamp}


class Replay(unittest.TestCase):
    def setUp(self):
        directory = TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)

    def probe(self, cells):
        lines = [row if isinstance(row, str) else json.dumps(row, ensure_ascii=False) for row in cells]
        result = subprocess.run(
            [PROBE], cwd=self.root, env={}, input="\n".join(lines) + "\n",
            capture_output=True, text=True, timeout=15, check=True,
        )
        self.assertEqual(result.stderr, "")
        self.assertNotIn(MARKER, result.stdout)
        replies = result.stdout.splitlines()
        self.assertEqual(len(replies), len(lines))
        return [json.loads(line) for line in replies]

    def rollout(self, name, *rows):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        with path.open("w", encoding="utf-8") as file:
            for row in rows:
                print(row if isinstance(row, str) else json.dumps(row), file=file)
        return path

    def replay(self, *flags, path=None, status=0):
        result = subprocess.run(
            [sys.executable, "-B", REPLAY, PROBE, path or self.root, *flags],
            cwd=self.root, env={}, capture_output=True, text=True, timeout=15,
        )
        self.assertEqual(result.returncode, status, result.stderr)
        self.assertEqual(result.stderr, "")
        self.assertNotIn(MARKER, result.stdout)
        return json.loads(result.stdout)

    def test_generated_stored_helpers_match_the_same_model_with_and_without_restore(self):
        trace = [
            ({"source": INSTALL}, {}),
            ({"source": INVOKE}, {"loads": 1, "tools": 1, "prints": 1, "checkpoints": 1}),
            ({"source": INSTALL + "; " + INVOKE}, {"loads": 1, "tools": 1, "prints": 1, "checkpoints": 1}),
            *variations(),
        ]
        for checkpoint in (False, True):
            rows = [{**cell, "names": ["exec_command"], "checkpoint": checkpoint} for cell, _ in trace]
            replies = self.probe(rows)
            for step, (actual, (_, expected)) in enumerate(zip(replies, trace)):
                counts = dict(tools=0, prints=0, loads=0, missing=0, checkpoints=0)
                counts.update(expected)
                if not checkpoint:
                    counts["checkpoints"] = 0
                with self.subTest(step=step, checkpoint=checkpoint):
                    self.assertEqual(actual, counts)

    def test_cli_returns_only_counts_and_fixed_labels_even_after_bad_input(self):
        source = f"""
            store('', '{MARKER}'); text(load('')); notify('{MARKER}');
            image('{MARKER}'); audio('{MARKER}'); generatedImage('{MARKER}');
            await tools.exec_command({{cmd: 'printf {MARKER} > marker.txt'}});
            exit(); text('unreachable');
        """
        replies = self.probe([
            '{"source":"' + MARKER,
            {"source": MARKER},
            {"source": source, "names": ["exec_command"]},
            {"source": f"throw new Error('{MARKER}')", "names": []},
            {"source": "text(load(''))", "names": []},
        ])
        empty = dict(tools=0, prints=0, loads=0, missing=0, checkpoints=0)
        self.assertEqual(replies, [
            {"diagnostic": "bad input"},
            {"diagnostic": "bad input"},
            dict(empty, tools=1, prints=5, loads=1),
            dict(empty, diagnostic="ExecutionFailure"),
            dict(empty, prints=1, loads=1),
        ])
        self.assertEqual(list(self.root.iterdir()), [])

    def test_forks_rebuild_inherited_state_but_count_shared_calls_only_once(self):
        shared = [event("install", INSTALL), event("first", INVOKE)]
        self.rollout("a.jsonl", *shared, event(None, f"text('{MARKER}')"))
        self.rollout("b/fork.jsonl", *shared, event(None, INVOKE), event("batch", """
            await Promise.all([tools.exec_command({cmd:'fixture'}), tools.apply_patch('fixture')]);
            await tools.write_stdin({});
        """))
        self.rollout("c.jsonl", event("cold", INVOKE),
                     event("stub", "JSON.parse((await tools.exec_command({cmd:'fixture'})).output)"),
                     event("unbound", "text(unknownFixture)"))
        self.assertEqual(self.replay("--checkpoint"), {
            "counts": dict(rollouts=3, inherited=2, cells=8, completed=5, tools=6, loads=3, missing=1, checkpoints=5),
            "failures": {"not callable": 1, "invalid JSON": 1, "unknown name": 1},
            "failure_context": dict(after_missing_load=1, after_stub_response=1, before_stub_response=1),
            "stored_helpers": {"completed": 2, "not callable": 1},
        })
        limited = self.replay("--limit", "4")
        self.assertEqual(limited["counts"], dict(
            rollouts=2, inherited=2, cells=4, completed=4, tools=2, loads=2, missing=0, checkpoints=0,
        ))
        self.assertEqual(limited["stored_helpers"], {"completed": 2})

    def test_malformed_rows_cannot_seed_the_store_or_stop_later_cells(self):
        # Each malformed shape passes the byte prefilter. Reject it before
        # it reaches either the guest or the set of inherited call IDs.
        bad = event("rejected", INSTALL)
        self.rollout(
            "malformed.jsonl", [bad], {**bad, "payload": [bad["payload"]]},
            {**bad, "payload": None, "ignored": bad["payload"]},
            event(["bad-id"], INSTALL), event({"bad-id": MARKER}, INSTALL),
            event("rejected", INVOKE), event(None, "text(1)"),
        )
        self.assertEqual(self.replay(), {
            "counts": dict(rollouts=1, cells=2, completed=1, tools=0, loads=1, missing=1, checkpoints=0),
            "failures": {"not callable": 1},
            "failure_context": {"after_missing_load": 1},
            "stored_helpers": {"not callable": 1},
        })

    def test_cutoff_is_strict_timezone_aware_and_precedes_deduplication(self):
        ignored = event("ignored", f"text('{MARKER}')")
        path = self.rollout(
            "selected.jsonl",
            '{"type":"custom_tool_call","name":"exec",',
            {**ignored, "type": "event_msg"},
            {**ignored, "payload": {**ignored["payload"], "type": "function_call"}},
            event("empty", None), event("no-offset", INVOKE, "2025-12-31T22:00:00"),
            event("bad-date", INVOKE, "invalid"), event("late", INVOKE, "2026-01-01T00:00:01Z"),
            event("same-id", INVOKE, "2025-12-31T19:00:00-05:00"),
            event("same-id", "store('alias', 'async () => text(await tools.fixture_read({}))')"),
            event("use-alias", "await eval(load('alias'))()"),
        )
        self.rollout("unrelated.txt", event("ignored-extension", INVOKE))
        self.rollout("empty.jsonl", event("late", INVOKE, CUTOFF))
        self.assertEqual(self.replay("--before", CUTOFF), {
            "counts": dict(rollouts=1, cells=2, completed=2, tools=1, loads=1, missing=0, checkpoints=0),
            "failures": {}, "failure_context": {}, "stored_helpers": {"completed": 1},
        })
        self.assertEqual(self.replay("--before", EARLY, path=path, status=1), {
            "counts": {}, "failures": {}, "failure_context": {}, "stored_helpers": {},
        })


if __name__ == "__main__":
    PROBE = Path(sys.argv.pop(1)).resolve(strict=True)
    REPLAY = Path(sys.argv.pop(1)).resolve(strict=True)
    unittest.main()
