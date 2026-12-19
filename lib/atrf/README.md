# rattle_atrf

```rattle
#![dialect(Rust)]

use rattle_atif::Trajectory;
use rattle_atrf::View;

fn main() -> Result<(), String> {
    let mut run = Trajectory::new("Observatory", "1");
    run.user("How many samples?");
    run.agent("Two.");
    let page = View::Complete.render(&run)?;
    assert!(page.ends_with("Two.\n"));
    print!("{page}");
    Ok(())
}
```

Run the [example](examples/main.rt) with `bazelisk run //lib/atrf:example`. Add `//lib/atrf:rattle_atrf`, `//lib/atif:rattle_atif` and `@rattle//library/std` to your target.

Agent Transcript Readable Format turns an [ATIF trajectory](../atif/README.md) into Markdown. Tilde blocks label the source, role or tool. Text stays Markdown. An argument object gets a JSON fence, while a string containing JSON stays text. A tool can first appear by name and receive its full declaration on lookup.

| View | What appears |
| --- | --- |
| `markdown(&run)?` or `View::Input.render(&run)?` | Everything before the recorded cutoff or the last agent step |
| `View::Before(4).render(&run)?` | The input preceding agent step 4, excluding that step and its results |
| `View::Complete.render_json(text)?` | The complete trajectory, retaining member order in source JSON examples |

## Preserve tool timing and roles

The renderer accepts standard ATIF records. Optional `extra.atrf` fields add source information where the protocol needs more detail.

| Record | Supported extensions |
| --- | --- |
| Trajectory | `before_step_id`, `notes` and `dialect`. The dialect can be `responses`, `messages`, `gemini` or `codex`. `history` marks a settled transcript. |
| Agent | `custom_tools` keyed by function name for freeform declarations. |
| Step | `role`, `kind` and `kinds` label native parts. `declarations` contains names from the initial definitions or new objects. `removed` names retired tools. `structured_input` preserves a native item. |
| Step or result | `structured_parts` inserts data at zero-based positions in the original content. `wire_parts` retains provider spellings of standard image and audio references. |
| Call | `type` can select a custom tool body. `raw_arguments` retains the serialized form of an argument object after checking the two agree. |
| Result | `after_step_id` and `position` place delayed results in arrival order. `role` and `is_error` preserve result labels. |

Run the [example](examples/main.rt) with `bazelisk run //lib/atrf:example`. Use `bazelisk test //lib/atif:all //lib/atrf:all` to check both the trajectory codec and Markdown renderer.

## Caveats / Unsupported

- Markdown is a reading view. Retain the ATIF file for exact strings, metrics, media references, step boundaries and nested trajectories. The page shows child references without fetching or expanding them.
- A cutoff must name an agent step. Use `View::Complete` for a trajectory with no agent steps. A typed `Trajectory` uses sorted dynamic JSON keys. Use `render_json` on the original file to retain source order.
- The renderer protects code fences, frame labels and visible HTML-like tags. Treat rendered Markdown as untrusted, including links and examples. There is no secret scrubber, HTML sanitizer or remote media fetcher.
