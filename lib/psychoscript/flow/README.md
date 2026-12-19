# PsychoScript control flow

Run the [branch example](examples/branch.rt) from the repository root.

```sh
bazelisk run //lib/psychoscript/flow:branch
```

It follows both paths of `flag ? left : right` and prints `Both paths reach return with 1 operand.` The example also checks that skipping a load, jumping past the last instruction or entering a deeper scope fails.

## Check a branch

The condition leaves one operand. A conditional jump consumes it. Each arm then pushes its result and transfers control to instruction 5, the return. To record that join, pass the depth established by the first arm to the second.

```rattle
#![dialect(Rust)]

use rattle_psychoscript_flow::{depth, edge};

fn main() {
    let first = edge(6, 5, 1, 0, 0, None);
    assert_eq!(first, Some(1));
    assert_eq!(edge(6, 5, 0, 0, 1, first), Some(1));
    assert_eq!(edge(6, 5, 0, 0, 0, first), None);
    assert_eq!(depth(1, 1, 0, 8), Some(0));
}
```

The [compiler](../src/compiler/flow.rt) keeps the recorded depths in a table. Only a first visit adds work. A second visit checks agreement, including on a loop back to an instruction already visited.

- `depth(before, pop, push, limit)` checks the incoming depth, the operands to consume and the remaining capacity. The [VM](../src/vm/stack.rt) uses the configured stack budget for this check.
- `edge(length, target, before, pop, push, prior)` checks the instruction index, the depth change and any previously recorded depth. Here `None` as an input means no path has reached the instruction yet. As a result it means the transition failed.
- `unwind(scopes, handlers, keep_scopes, keep_handlers)` calculates how many lexical scopes and exception handlers a jump must leave. For example, `unwind(3, 1, 1, 0)` returns `Some((2, 1))`.

## Proofs and tests

The [Rattle functions](src/lib.rt) carry contracts checked against [AnTT specifications](specs/Lib.antt). The private arithmetic step requires the bounds checked by `depth`. Its postcondition establishes the result fits and `after + pop = before + push` over natural numbers. The edge check uses that result and requires a valid destination with matching depth. A successful unwind accounts for every removed scope and handler.

```sh
bazelisk test //lib/psychoscript/flow:all --nocache_test_results
```

The test targets run the consumer program, check boundary values and require the proof checker to reject [seven broken implementations](mutations.txt).

## Caveats / Unsupported

This is an internal dependency of PsychoScript. The edge specification uses the supported 64-bit target's `usize` bound. Apply `depth` with a smaller limit to enforce a runtime budget.

The proofs cover individual transitions. The compiler still supplies the instruction effects, discovers the reachable edges and records the first depth at each target. The proofs do not cover that traversal, JavaScript semantics, snapshot validity or execution of the VM.
