# Inert Code Mode replay

The probe runs Codex `exec` cells in Rattle's Psychoscript interpreter. It has no command runner, filesystem tools, network tools or external JavaScript host. It counts output calls and discards their arguments. Only counts and fixed diagnostic labels appear in the report.

```sh
bazelisk test //tools/codemode:all
bazelisk build //tools/codemode:probe
python3 tools/codemode/replay.py bazel-bin/tools/codemode/probe ./synthetic-rollouts --checkpoint
```

Use a JSONL rollout or a directory containing only the rollouts to measure. The adapter selects `response_item` records whose payload is a `custom_tool_call` named `exec`. Each file starts a fresh probe. Repeated nonempty call IDs replay to rebuild inherited state but count once across files. Missing IDs count separately. `--before` takes an exclusive, timezone-aware ISO timestamp. `--limit` caps counted cells.

The probe itself accepts one JSON object per line with a string `source`, an array of tool `names` and optional `reset` and `checkpoint` flags. Each cell gets a fresh realm. Only serializable `store` values survive until reset. Checkpoint mode snapshots and restores the guest before answering each asynchronous batch, including a single batch of concurrent calls.

## Reading a report

A completed cell reached the end or called `exit()`. Every tool returns the same successful stub with empty output and content. Code that parses a real result may fail on that stub. `failure_context` distinguishes failures after a missing load, after a stub response, or before any response, in that priority order. Diagnostic labels use message matching and can reflect guest-thrown text. The adapter recognizes `tools.name` and `eval(load(...))` by source patterns, so comments and computed names can affect counts.

The tests use disposable synthetic rollouts and a repeatable stream of stored helpers, comparing both checkpoint modes against independently predicted counts.
