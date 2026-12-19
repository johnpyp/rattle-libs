# Pollable Linux notifications

```rattle
#![dialect(Rust)]

use rattle_eventfd::EventFd;
use std::io;
use std::thread;

fn main() -> io::Result<()> {
    let wake = EventFd::new()?;
    let worker = wake.try_clone()?;
    let sender = thread::spawn(move || {
        worker.notify()?;
        worker.notify()
    });

    sender.join().unwrap()?;
    assert_eq!(wake.take()?, 2);
    assert_eq!(wake.take()?, 0);
    Ok(())
}
```

Add `//lib/eventfd:rattle_eventfd` to `deps`. The example joins the sender
so both writes are pending together. In a live event loop, monitor
`wake.as_fd()` for readability alongside the sockets or terminal. Import
`std::os::fd::AsFd` for a borrowed handle or `AsRawFd` for a raw descriptor.

## Pair a wakeup with a queue

1. The producer publishes work to a thread-safe queue, then calls `notify()`.
2. When the descriptor is readable, the consumer calls `take()` **before**
   draining the queue. A producer racing with that drain leaves the
   descriptor readable for the next iteration.
3. Drain available work until the queue is empty. If a work budget stops
   the drain early, schedule another iteration before blocking again.

The count and the queue can differ. One wakeup may cover a batch, and a
racing publication can leave a wakeup after its work is already handled.
A competing reader may also have reset the counter before `take()` runs.
Treat zero as an empty counter.

## Counts and permits

[Linux eventfd(2)](https://man7.org/linux/man-pages/man2/eventfd.2.html)
stores a single 64-bit counter in the kernel. These constructors take an
initial 32-bit value, and later additions accept 64-bit values.

| Constructor | Nonempty `take()` |
| --- | --- |
| `EventFd::new()` | Starts at zero. Returns the whole count and resets it. |
| `EventFd::counter(initial)` | Returns the whole count and resets it. |
| `EventFd::semaphore(permits)` | Returns one and consumes one permit. |

For exact accounting, `add(amount)` either adds all of `amount` or leaves
the count unchanged. A sum above `EventFd::MAX` returns `WouldBlock`.
Linux rejects `u64::MAX` as an argument. For wakeups, `notify()` adds one
and also succeeds if the counter is already full.

Share one descriptor with `Arc<EventFd>` or use `try_clone()` for independent
descriptor lifetimes on the same counter. Dropping an owner closes its
descriptor. `OwnedFd::from(event)` transfers ownership to standard I/O.

A task can use `std::task::Waker::from(arc.clone())` with an `Arc<EventFd>`.
Each wake calls `notify()` and the waker keeps the descriptor alive.
Use `notify()` directly when the caller needs to handle I/O errors.

## Caveats / Unsupported

- Linux only. Every descriptor starts nonblocking and close-on-exec.
  Keep nonblocking mode enabled, including on duplicated descriptors that
  share file status flags.
- Each descriptor reports shared readiness. For edge-triggered polling,
  take permits until empty or arrange to keep processing without waiting
  for another edge.
- The counter carries no payload or durable history. Transfer data through
  a separate synchronized queue or another appropriate channel.
