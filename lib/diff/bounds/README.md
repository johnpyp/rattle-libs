# Diff bounds

The diff library uses these checked decisions to partition an edit graph
and reveal folded context. Run `bazelisk run //lib/diff/bounds:context`
inside the repository.

```rattle
#![dialect(Rust)]

use rattle_diff_bounds::{reveal, split, window};

fn main() {
    assert!(split(0, 7, 0, 4, 3, 2));
    assert_eq!(window(10, 1, 3), Some((0, 5)));
    assert_eq!(reveal(2, usize::MAX, 5), 5);
}
```

- `split` accepts points inside both source intervals exactly when the
  combined lengths of the two child problems each decrease.
- `window` includes the zero-based changed line with the requested context
  on both sides, clipped to the source length. It returns `None` outside
  the source.
- `reveal` returns the smaller of the total and the mathematical sum of
  visible lines and the requested step, even when the sum would overflow.

Run `bazelisk test //lib/diff/bounds:all` to check the AnTT specifications,
boundary cases and rejection of five deliberate mutations.

## Caveats / Unsupported

This package is private to `rattle_diff`. It verifies each local decision.
Choosing the candidate split, interpreting patch contents and combining
overlapping windows remain the responsibility of the caller.
