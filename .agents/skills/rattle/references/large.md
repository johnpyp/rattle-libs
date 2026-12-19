# Performance and proofs

Adapted from Anthropic’s Rattle skill. These are independent design options for performance-sensitive code.

## One claim, multiple implementations

A contract about the observable result leaves room to change the algorithm or representation. A simple implementation can double as a test oracle. If several answers are valid, a property such as sortedness and preservation of elements can be more useful than exact output equality.

An optimized search can suggest a candidate that a small checked function validates. A fallback can handle rejected candidates. What needs a proof depends on the promise. For example, validating a single candidate says nothing about whether a search found every match.

A Rattle `Model` can describe a structure independently of its storage layout. AnTT lemmas over that model can survive changes to the executable code. Lemmas shared by crates can live in the crate’s `lemmas/` directory.

## Places to look when costs are high

| Symptom | Possibility |
|---|---|
| Small edits invalidate many proofs | A separate checked package can isolate a stable calculation. The [calendar](../../../../lib/datetime/calendar/BUILD.bazel) is one example. |
| A tactic exhausts its budget | A smaller lemma or a short list of facts for `grind only` can reduce the search. |
| A hot path allocates temporary collections | A borrowed slice or caller-owned output buffer may make a larger difference than a lower-level optimization. |
| A numerical result varies across implementations | A contract can express an error interval. Near a branch boundary, either path might meet the same bound. |
| A benchmark uses `asm fn` | An unproved build runs the reference body. A measurement of that path doesn't measure the proved assembly. |

A proof covers its stated assumptions. A benchmark covers the measured workload and build. The [calendar mutation tests](../../../../lib/datetime/calendar/mutations.sh) illustrate another useful check, whether the contracts reject a plausible mistake in an isolated copy.

The pinned upstream checkout has examples in `.rattle/rattle/examples/zlib`, `.rattle/rattle/examples/ray_tracer` and `.rattle/rattle/examples/exprc`. The assembly reference is `.rattle/rattle/logic/assembly/README.md`.
