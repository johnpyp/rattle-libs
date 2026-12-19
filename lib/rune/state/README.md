# Rune state

```rust
use rune_state::{Selector, Tracked, tracked_reads};
use std::cell::Cell;
use std::rc::Rc;

fn badge(unread: Rc<Tracked<Cell<u32>>>) -> Selector<bool> {
    Selector::computed(move || unread.get() != 0)
}

fn main() {
    let count = Rc::new(Tracked::new(Cell::new(1)));
    let visible = badge(count.clone());
    let (initial, reads) = tracked_reads(|| visible.read());
    println!("initial badge visibility = {initial}");
    for n in [2, 0] {
        count.set(n);
        Tracked::touch(&count);
        println!("{n} unread, badge changed = {}", reads.changed());
    }
}
```

Run [the complete example](examples/unread.rt) with `bazelisk run //lib/rune/state:unread`. Check it with `bazelisk test //lib/rune/state:unread_test`.

When the count changes from one to two, the selector still returns `true` and the outer read stays valid. At zero it returns `false` and the observed result changes. The example calls `Tracked::touch` after each interior write to a `Cell`. With a mutable `Tracked<T>`, use `Tracked::set(&mut value, next)` to handle equality and publication together.

Depend on `//lib/rune/state:rune_state`. [Runtime](../runtime/README.md) also exports these types and records view and lazy-row reads separately.

## Choose the update path

- Use `Tracked` for ordinary values and `Selector::computed` for derived values. Selectors track only the branches they read. A recomputation can change its dependencies even if its output stays equal.
- Publish the newest value from another thread with `Live::set`, `LiveText::set` or a revision signal. A view reads via `cx.watch` or `cx.watch_text`. For continuous updates, bind a property via `.live_opacity(&level)` or `.live_fill(&color)`. This keeps the rest of the view out of the frame loop.
- `.live_text(&status)` draws in an existing box. `.live_text_reflow(&status)` updates layout as the label changes size.
- For streamed content, `growth::GrowTrack` tracks a moving height. The [runtime integration](../runtime/README.md#streamed-rows) steps it on the frame clock, uses its height in layout and clips at the moving edge. Use `.growth(GrowthSpec::default())` on a column with keyed rows.

See [selector tests](src/selector/tests.rt), [live subscription tests](src/live/wake_tests.rt) and [growth tests](src/growth/tests.rt). Adapted from Anomaly Rune's `rune-core` at `95bb1eb0` under the [MIT license](../LICENSE).

## Caveats / Unsupported

- Use selectors on their owner thread. Cross-thread live publications coalesce. If every event matters, send discrete updates through a checked queue.
- Unsubscribing deactivates the wake immediately. A long-lived source retains subscription bookkeeping until the source is dropped.
- Rattle panics terminate execution. Avoid recursive selector dependencies. There is no recovery through panic unwinding.
