---
name: antt
description: AnTT syntax, tactics and examples for reading or writing .antt files, Rattle contracts, invariants and proof diagnostics.
license: Apache-2.0
---

# AnTT in Rattle libraries

Adapted from Anthropic’s AnTT skill. AnTT is the language inside Rattle contracts and the companion proof files. A proof is a term. Calls like `omega`, `rw` and `grind` produce terms.

## From an executable check to a theorem

[The layout helper](../../../lib/latex/geometry/src/lib.rt) specifies a mathematical sum without computing a possibly overflowing sum at runtime.

```rattle
#[total]
pub fn fits(start: usize, span: usize, extent: usize) -> bool
    ensures { (result ≡ true) ↔ start + span ≤ extent }
{
    start <= extent && span <= extent - start
}
```

Here the clause sees natural numbers. The first comparison guards the subtraction in the executable code. [A default tactic](../../../lib/latex/geometry/proofs/Lib.antt) suffices for this package.

For a larger example, the [calendar functions](../../../lib/datetime/calendar/src/lib.rt)
link valid civil dates to day numbers through [Encodes and Decodes](../../../lib/datetime/calendar/specs/Lib.antt).
The proofs first establish the [calendar arithmetic](../../../lib/datetime/calendar/proofs/Calendar.antt),
then use it to show that [the conversions are inverses](../../../lib/datetime/calendar/proofs/RoundTrip.antt).

## What the directories mean

Checked calculations can live in small packages alongside other libraries.
See [calendar](../../../lib/datetime/calendar/BUILD.bazel) and
[field selection](../../../lib/serde/selection/BUILD.bazel).

| Inside a crate | Contents |
|---|---|
| `src/*.rt` | Executable decisions and their `requires`, `ensures` and other clauses |
| `specs/Lib.antt` | Named definitions shared by contracts, when needed |
| `proofs/Lib.antt` | Default tactic and declarations such as `pub mod RoundTrip` for additional proofs |
| `proofs/Invariants.antt` | Loop invariants and measures where needed |

The compiler supplies modules such as `Rattle.rattle_datetime_calendar.types` and `RattleGenerated.Prelude`. The crate name comes from its Bazel target, which can differ from its directory. The proofs run through Rattle under Bazel. They need neither a standalone `antt-project.json` nor a separate Cargo build.

## Useful syntax

- `result ≡ true` turns a Boolean result into a proposition. `↔` states both directions, so an implementation that always rejects can't satisfy a rule that also requires accepting valid inputs.
- `x.now` describes a shared reference. `x.old` and `x.new` compare the two states of a mutable reference.
- `abbrev` exposes a definition to reduction. `unfolding f` can open a definition locally in a proof. A bare name in a pattern can bind a fresh variable, so a misspelled constructor can accidentally match everything.
- `omega` is useful for arithmetic. `grind` combines equations, arithmetic and cases. A recursive lemma can supply the induction hypothesis. The [language reference](references/language.md) has worked examples, error messages and tactic tables.

## Bazel examples

These are independent examples from the repository root. The relevant package’s `BUILD.bazel` gives its actual target names and proof settings.

| Goal | Example |
|---|---|
| Inspect open goals | `bazelisk run //lib/datetime/calendar:rattle_datetime_calendar.dev` |
| Narrow the diagnostics | `bazelisk run //lib/datetime/calendar:rattle_datetime_calendar.dev -- --only epoch_day` |
| Inspect test-only goals | `bazelisk run //lib/datetime/calendar:rattle_datetime_calendar.tests.dev` |
| Check the proof-enabled target | `bazelisk build //lib/datetime/calendar:rattle_datetime_calendar` |
| Run executable tests | `bazelisk test //lib/datetime/calendar:calendar_test` |
| Check that broken variants fail in a private copy | `bazelisk test //lib/datetime/calendar:mutations_test` |

The generated `.dev` targets give diagnostics. A normal build of the proof-enabled target establishes the verdict for its stated contracts. The [development session](../../../tools/dev/README.md) skips proofs.

[Contract examples](../rattle/references/contracts.md) explain generated names and invariants. [The lemma index](../rattle/references/lemmas.md) covers lists, numbers and bits. Upstream’s AnTT primer lives at `.rattle/antt/docs/primer.md` after bootstrap.
