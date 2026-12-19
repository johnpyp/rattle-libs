# rattle_atif

```rattle
#![dialect(Rust)]

use rattle_atif::{Error, Trajectory};
use rattle_json::json;

fn main() -> Result<(), Error> {
    let mut run = Trajectory::new("Observatory", "1");
    run.user("Count the samples.");
    let step = run.agent("Checking.");
    step.call("one", "count", &json!({"path":"samples"}))?;
    step.result("one", "2");
    run.agent("Two samples.");
    let text = run.pretty()?;
    assert_eq!(text.parse::<Trajectory>()?, run);
    println!("{text}");
    Ok(())
}
```

Run the [example](examples/main.rt) with `bazelisk run //lib/atif:example`. Add `//lib/atif:rattle_atif` and `@rattle//library/std` to a Rattle target. This example uses `//lib/json:rattle_json` for a literal. An ordinary serializable record works for arguments too.

This library reads and writes [Agent Trajectory Interchange Format v1.8](https://github.com/harbor-framework/harbor/blob/main/rfcs/0001-trajectory-format.md). A trajectory owns its data. To read it as Markdown, use [rattle_atrf](../atrf/README.md).

## Record a run

- Use `system`, `user` and `agent` to append steps with consecutive IDs. Each returns the new step for further edits. Strings keep their boundaries. `Vec<ContentPart>` can mix text, images and audio in order.
- Group calls from one inference on its agent step. Use `call` for an argument object or `invoke(ToolCall::custom("cell-1", "exec", "plot(x)"))` for freeform source. Link results by ID on that same step. `observe` also accepts results without a tool.
- Record per-step `model_name` and `Metrics` when provided. Prompt counts include cache hits. A missing charge is different from `Some(0.0)`. Set `llm_call_count = Some(0)` for deterministic dispatches and leave their metrics and reasoning absent. Supply `FinalMetrics` from the authoritative ledger when available.
- Embedded agents can share a session ID. Assign distinct `trajectory_id` values and link them from `ObservationResult.subagent_trajectory_ref`. Use `trajectory_path` for an external record.
- For a multi-agent run, [Harbor’s final metrics](https://github.com/harbor-framework/harbor/blob/main/src/harbor/models/trajectories/final_metrics.py) include delegated cost in the root amount. Count each billed request once. An embedded child’s subtotal is useful for attribution. Document the accounting scope in `notes` when the ledger includes activity outside the visible steps.
- `validate()` checks the typed records. `read` and `write` accept streams and perform those checks automatically. `pretty()` returns indented JSON. Keep application-specific values inside `extra`.

`bazelisk test //lib/atif:all` runs the example and [library tests](src/tests.rt). Generated records have also been checked independently with [Harbor 0.30.0](https://pypi.org/project/harbor/0.30.0/) using `python -m harbor.utils.trajectory_validator trajectory.json` in an environment with Harbor installed.

## Caveats / Unsupported

- Only ATIF-v1.8 is accepted. The reader requires a nonempty trajectory, distinct call IDs, resolvable embedded references and ISO timestamps with a time component. Unknown record fields belong in `extra`. Open function declarations retain additional provider fields.
- Media and external trajectory paths are references. No files or URLs are fetched. The validator checks the declared media type, linkage and field combinations. It does not verify actual file contents or recalculate charges.
- JSON uses [rattle_json’s document limits](../json/README.md#caveats--unsupported). The writer checks the document before emitting it. An I/O failure may leave a partial stream. Reading and writing preserves values, without retaining whitespace, member order or explicit nulls on optional fields.
