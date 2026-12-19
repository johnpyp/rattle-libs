# rattle_psychoscript

Run JavaScript or erasable TypeScript in a Rattle interpreter. The program
can ask for work through host functions. Your application chooses where to
run it, what to authorize and which replies to record. The Rattle parser,
bytecode interpreter and built-ins run directly in your process. No external
JavaScript engine or Rust runtime is required.

## Pause two requests and resume from bytes

Give the script one operation, save its state before dispatch, then answer
the requests in reverse order. `Promise.all` preserves input order.

```rattle
#![dialect(Rust)]
use rattle_json::json;
use rattle_psychoscript::{Runtime, Step};

fn main() {
    let runtime = Runtime::new()
        .authority("catalog-v1")
        .function("tools.price");
    let mut run = runtime.start("
        const prices = ['tea', 'coffee'].map(item => tools.price(item));
        return await Promise.all(prices);
    ").unwrap();
    let Step::Waiting(calls) = run.advance(|| false).unwrap() else { panic!() };
    assert_eq!(calls.len(), 2);
    assert_eq!(calls[0].args, vec![json!("tea")]);

    let bytes = run.snapshot().unwrap();
    let mut restored = runtime.restore(&bytes).unwrap();
    assert_eq!(restored.pending(), calls);
    restored.resolve(calls[1].id, json!(5)).unwrap();
    restored.resolve(calls[0].id, json!(3)).unwrap();
    assert_eq!(restored.advance(|| false).unwrap(), Step::Done(json!([3, 5])));
}
```

Add `//lib/psychoscript:rattle_psychoscript`, `//lib/json:rattle_json` and
`@rattle//library/std` to your Bazel target's `deps`, with `cc_deps = []`.
The [flow helpers](flow/README.md) are an internal dependency.

## Drive a run

Call `advance` until completion. Its closure returns true to cancel. A quota
failure or cancellation stops execution even inside a JavaScript `try` block.

| Step | Host action |
| --- | --- |
| `Sync(call)` | Reply to that call before continuing. Use `sync("text")` for an immediate output callback. |
| `Waiting(calls)` | Answer any ready requests, then advance again. The list includes earlier requests still awaiting a reply. |
| `Done(value)` | Collect the JSON result. Top-level `undefined` becomes null. Discard any unawaited work for that run. |

Use `resolve` for a JSON reply, `resolve_undefined` for no value, `reject`
for a guest Error or `reject_value` for a thrown JSON value. For input,
`Call.undefined` lists argument positions represented by null that were
actually undefined. Functions and promises inside arguments fail by default.
`Translate` can explicitly drop functions, include their source, await promises,
or pass an owned byte copy of a typed view through `Call.binary`. Binary keys
are JSON Pointers into the arguments, such as `/0/photo`. Reply with
`resolve_binary` to create a fresh guest buffer.

Expose data through `global("ALL_TOOLS", descriptions)`. For dynamic paths,
`namespace("tools")` makes the registered names enumerable. Undeclared paths
cannot dispatch work. Authorize each actual request in the host and validate
its arguments there. The descriptions are data. Adding an entry to
`ALL_TOOLS` never grants permission to call it.

For example, register `function("tools.lookup")` and `sync("text")` alongside
`global("ALL_TOOLS", json!([{"name":"lookup"}]))`. The following program
yields one `Waiting` containing two lookups, then one `Sync` for output.

```javascript
const lookup = ALL_TOOLS[0].name
const books = await Promise.all([7, 12].map(id => tools[lookup]({ id })))
text(books.map(book => book.title))
return books.length
```

Answer each lookup with an object containing a `title`, then call
`resolve_undefined` on the output request. The final result is `2`.
Separate replies can arrive in either order. Repeating `advance` while
blocked returns the same outstanding IDs.

## Keep a session or start fresh

`Runtime::compile` returns immutable code. Each `program(&code)` or `start`
creates a fresh global object. To share closures and lexical bindings, call
`next_cell` after `Done`. Each new cell gets fresh step, log and host-call
counters. Its retained heap and source still consume the session budget.

Try `bazelisk run //lib/psychoscript/examples:session`. In the repository,
`examples/session.rt` restores a TypeScript closure, calls it in a
new cell, and checks that an independent run still sees the original state.

## Run a helper stored as JavaScript

A direct call to the built-in `eval` reads the caller's lexical bindings,
`this` and strict mode. Its result is the script's completion value, so an
arrow expression produces a callable closure. A non-string input passes
through unchanged. With `tools.price` registered, this helper can pause and
resume like an inline async function.

```javascript
const currency = "USD"
const source = "async item => [currency, await tools.price(item)]"
const price = eval(source)
return await price("tea")
```

`(0, eval)(source)`, `globalThis.eval(source)`, aliases and optional calls
use the guest global scope. `Function("n", "return n + 1")` and its async
and generator counterparts also use that scope. Cell locals stay private.
The guest global object exposes the same fixed intrinsics and host grants
as the cell. Its own added properties belong to this run. Dynamic code can
use those grants, so authorize every host request regardless of its source.

A fresh lexical scope holds each eval's `let`, `const` and class declarations.
Strict eval keeps `var` and function declarations there too. In non-strict
eval they bind in the caller's variable scope or, for an indirect call, on
the guest global object. Closures preserve these environments across
`next_cell` and checkpoint restore.

## Durable execution

- Pair each call ID with a durable identifier for the run. Journal the
  checkpoint and its pending requests together. Deduplicate effects by this
  pair and record replies before resuming. A restored checkpoint can request
  the same work again.
- Saving writes deterministic CBOR. Restore recompiles saved sources,
  reconstructs the built-ins and checks references, counters and outstanding
  requests. It resumes from the saved frames without replaying earlier calls.
- Store checkpoint bytes in private, integrity-protected storage. They include
  source, globals, arguments and guest state. Use a public policy revision for
  `authority`, never a source of credentials. A restore requires the same
  runtime settings, globals and grants. Rotate the revision when authority
  changes. Restore performs structural checks and does not authenticate bytes.
- The runtime reads no ambient clock or entropy. Set `now_ms` and update
  `set_now_ms` between slices for deterministic time. `seed` configures
  `Math.random`. With `timers(true)`, honor `delay_ms` and reply when due.
  With `web_crypto(true)`, supply exactly `random_bytes` bytes from a suitable
  host source through `resolve_random_bytes`. Preserve the replies for replay.
- Review `Limits` before running a program. Defaults include two million
  steps, 32 MiB of charged heap, 256 pending calls, 4 MiB per result and
  16 MiB per checkpoint. A running state can outgrow its checkpoint budget.
  Handle a failed save before dispatching work. `steps()`, `heap_bytes()`
  and `logs()` expose the counters and captured console output.

## Caveats / Unsupported

- This is a bounded language subset. Ambient I/O, processes and filesystem
  module loading are unavailable. `modules(true)`
  exposes explicit bindings and the in-memory `url`, `buffer` and `util`
  modules. TypeScript mode erases types without type checking.
- Dynamic source always uses the guest JavaScript grammar, including in
  TypeScript cells. Eval scripts reject top-level `return`, `await` and static
  imports. Put asynchronous work in an async function and await its result.
  Writing an undeclared identifier raises a reference error. Use
  `globalThis.name` to create a guest global explicitly.
- Dynamic compilation counts source bytes against the step budget, including
  rejected input. Each generated source, including a constructor's wrapper,
  must fit the source and compiler limits. Syntax errors are catchable.
  Budget failures stop the run. Retained code consumes heap and checkpoint
  space. Version 2 checkpoints record how to recompile each source and
  reject older images.
- Private class fields, static initialization blocks, `new.target` and
  user-created symbols are unsupported. The four well-known symbols for
  iteration, async iteration, primitive conversion and string tags work.
- Strings keep UTF-16 units across suspension. Guest `JSON.stringify` escapes
  isolated surrogates. Crossing into host Unicode text replaces each isolated
  surrogate with U+FFFD. Colliding object keys and malformed tool names fail
  before dispatch. Use guest JSON text to transport exact units if needed.
- Ordinary property writes and array mutators reject a data edge that would
  close a cycle. Sharing an existing child is allowed. The check skips
  accessors, prototypes and collection internals. A descriptor or a Map can
  still form a cycle. JSON transfer rejects cycles encountered while walking
  a value. Sparse arrays obey the configured logical length. Dense operations
  have an additional ten-million-element ceiling.
- Regular expressions and locale support cover a subset of browser behavior.
  The [comparison report](conformance.md) lists limits and one intentional
  arithmetic difference from the recorded results.
- The heap meter estimates retained interpreter data. Arenas can retain
  unreachable objects until the run ends. Cancellation is cooperative.
  Use process-level resource controls when you need a hard limit on memory
  or elapsed time. Rattle proofs cover the small stack and branch helpers.
  The rest of the compiler, interpreter and host interface are tested without
  a proof of whole-program correctness.
- Checkpoints are a versioned implementation format for the same runtime
  build. Plan migration or finish active runs before upgrading.

This Rattle port follows [Anomaly's PsychoScript at e51492a](https://github.com/anomalyco/psychoscript/tree/e51492a4010f5341ea0786803a53aeaa5a9eec96).
The upstream [MIT license](LICENSE-MIT) applies to the adapted work.
