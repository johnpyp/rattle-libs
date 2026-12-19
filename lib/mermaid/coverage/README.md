# rattle_mermaid_coverage

A completed drawing records one mark per node and edge in its input graph. Check both ledgers before publishing a drawing.

```rattle
#![dialect(Rust)]
use rattle_mermaid_coverage::visible;

fn main() {
    // Two vertices and a pair of parallel edges.
    assert!(!visible(2, 2, &[true, true], &[true, false]));
    assert!(visible(2, 2, &[true, true], &[true, true]));
}
```

Add `//lib/mermaid/coverage:rattle_mermaid_coverage` and `@rattle//library/std` to your target. The [graph router](../src/graph/route.rt) checks each candidate, and the [compact layout](../src/graph/compact.rt) checks its own output independently. Invisible links must still be accounted for.

## Advance an open preview

A previous preview ended after five bytes. Seven bytes have arrived.
The next four-byte fragment has a complete statement at offset three.

```rattle
#![dialect(Rust)]
use rattle_mermaid_coverage::checkpoint;

fn main() {
    assert_eq!(checkpoint(5, 7, 4, 3, 11), Some(10));
    assert_eq!(checkpoint(5, 7, 4, 0, 11), Some(5));
    assert_eq!(checkpoint(5, 7, 4, 3, 10), None);
}
```

The incomplete byte counts against the input budget even though the
candidate ends before it. [Stream::push](../src/stream.rt) calls this
gate before retaining new input.

## What the verifier checks

[Selection.antt](proofs/Selection.antt) shows that an accepted ledger has exactly the expected number of entries, all true. A single missing item is enough to disqualify a candidate. For any number of trials obeying the first-complete rule, a complete final candidate prevents the search from ending without a result.

[The checkpoint contract](specs/Lib.antt) assumes that the old cut is in
the retained input and the new boundary is inside the fragment. It proves
exact acceptance of the whole fragment, monotonicity, bounds and the new
offset, including overflow at the machine limit. The parser chooses the
boundary and verifies the grammar separately.

Run `bazelisk test //lib/mermaid/coverage:all` to check the contracts, theorems, executable tests and [nine deliberate faults](mutations.txt).

## Caveats / Unsupported

The caller determines which graph elements are visible and when to set a mark. A falsely reported mark or incorrectly parsed graph can still hide data. The [public renderer tests](../interop/check.py) independently check source acceptance, node IDs, relationships and visible labels. Finite resource limits can prevent the construction of a complete candidate.
