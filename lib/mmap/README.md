# rattle_mmap

Allocate a [zero-filled buffer](examples/buffer.rt), write some bytes and revoke write access without copying.

```rattle
#![dialect(Rust)]

use rattle_mmap::MmapMut;
use std::io;

fn main() -> io::Result<()> {
    let mut buffer = MmapMut::map_anon(4096)?;
    buffer[..4].copy_from_slice(b"data");
    let frozen = buffer.make_read_only()?;
    assert_eq!(&frozen[..4], b"data");
    Ok(())
}
```

Add `//lib/mmap:rattle_mmap` and `@rattle//library/std` to your Bazel target's `deps`. Set `cc_deps = []` and `proved = False` on the hosted executable.

## Read a file that may change

Pass a path as the first argument. For a file protected by
[fs-verity](https://docs.kernel.org/filesystems/fsverity.html#statx) or
a memfd with both [write and shrink seals](https://man7.org/linux/man-pages/man2/F_GET_SEALS.2const.html),
`Mmap::map_if_safe` can expose a read-only slice. If the kernel cannot
establish immutability, this example reads the same descriptor in bounded
chunks. An actual mapping failure is reported to the caller.

```rattle
#![dialect(Rust)]
use rattle_mmap::Mmap;
use std::fs::File;
use std::io::{self, Read};

fn newlines(bytes: &[u8]) -> usize {
    bytes.iter().filter(|&&b| b == b'\n').count()
}

fn count(mut file: File) -> io::Result<usize> {
    match Mmap::map_if_safe(&file) {
        Ok(mapped) => return Ok(newlines(&mapped)),
        Err(e) if e.not_safe() => {}
        Err(e) => return Err(e.into()),
    }
    let mut buffer = [0u8; 16384];
    let mut total = 0;
    loop {
        let n = file.read(&mut buffer)?;
        if n == 0 { return Ok(total); }
        total += newlines(&buffer[..n]);
    }
}

fn main() -> io::Result<()> {
    let path = std::env::args_os().nth(1).ok_or_else(|| {
        io::Error::new(io::ErrorKind::InvalidInput, "Pass a file path.")
    })?;
    println!("{} newline bytes", count(File::open(path)?)?);
    Ok(())
}
```

An ordinary read can observe concurrent writes. Arrange a stable snapshot
when the result needs to describe a single revision.

## Share a frozen lookup table

Build an anonymous region privately, change its permissions once, then
share the read-only owner with workers. A worker can outlive the creating
scope. The last owner releases the mapping.

```rattle
#![dialect(Rust)]
use rattle_mmap::MmapMut;
use std::io;
use std::sync::Arc;

fn main() -> io::Result<()> {
    let mut table = MmapMut::map_anon(256)?;
    for (i, value) in table.iter_mut().enumerate() {
        *value = (i as u8).to_ascii_uppercase();
    }
    let table = Arc::new(table.make_read_only()?);
    let reader = table.clone();
    let job = std::thread::spawn(move || {
        b"north".iter().map(|b| reader[*b as usize]).collect::<Vec<u8>>()
    });
    let label = job.join().map_err(|_| {
        io::Error::new(io::ErrorKind::Other, "Lookup worker failed.")
    })?;
    assert_eq!(label, b"NORTH");
    assert_eq!(table[b'a' as usize], b'A');
    Ok(())
}
```

## Map a stable file window

When the caller can keep an entire regular file stable, use
`unsafe { Mmap::map(&file) }` or a byte range through
`MmapOptions::new().offset(start).len(count)`. The
[newline counter](examples/newlines.rt) demonstrates an unaligned start
and sequential advice. Its caller must ensure stability.

**Keep the file stable for the entire lifetime of a file-backed `Mmap` or `MmapMut`.** Prevent external writes, including from other processes, even for private copies. Truncating a mapped file can cause [SIGBUS](https://man7.org/linux/man-pages/man2/mmap.2.html). Shared writes require exclusive access.

Pass a borrowed `File`, another `&impl AsRawFd`, or a live descriptor number. The mapping leaves the file cursor alone and can outlive the descriptor. Dropping the last owner releases the pages. Share a read-only view with `Arc<Mmap>`.

## Choose a mapping

| On `MmapOptions::new()` | Result |
| --- | --- |
| `.offset(start).len(count).map(&file)` | A shared read-only slice. Omit `len` to read through EOF. |
| `.map_mut(&file)` | A shared writer for a file opened for both reading and writing. |
| `.map_copy(&file)` or `.map_copy_read_only(&file)` | A private view. Writes stay private, even after changing permissions. |
| `.map_raw(&file)` or `.map_raw_read_only(&file)` | A pointer-only owner. Check permissions, lifetime, bounds and synchronization before dereferencing. |
| `.map_exec(&file)` | Read and execute permission. |
| `.len(n).map_anon()` | Private memory. `stack()` marks it for stack use. `huge(Some(21))` requests 2 MiB pages. |

- `make_read_only()`, `make_mut()` and `make_exec()` consume the old handle. Linux may deny a permission change. A raw pointer never grants additional permissions.
- `flush()` and `flush_range(offset, len)` wait for [write-back](https://man7.org/linux/man-pages/man2/msync.2.html) on shared files. `flush_async()` and `flush_async_range` return without waiting. Private mappings have no write-back target.
- `populate()` requests prefaulting. `no_reserve_swap()` can cause later writes to fault under memory pressure. `lock()` and `unlock()` control residency.
- `advise` and `advise_range` operate on whole pages. Check support with `Advice::is_supported`. Exclude all other access to affected pages when discarding data with unsafe `unchecked_advise` or `unchecked_advise_range`.
- Unsafe `remap(new_len, RemapOptions::new().may_move(true))` allows relocation. Discard old pointers first. Omitting `may_move(true)` requires an in-place resize.

## Run the tests and examples

```sh
bazelisk test //lib/mmap/... //lib/search/io/...
bazelisk run //lib/mmap:buffer
bazelisk run //lib/mmap:newlines -- "$PWD/lib/mmap/README.md" 32
```

## Caveats / Unsupported

This native Rattle port of [memmap2 0.9.12](https://docs.rs/memmap2/0.9.12/memmap2/) targets x86-64 Linux. The hosted build has no formal proofs. See the [MIT license](LICENSE-MIT).

- `MmapOptions` returns updated copies. Anonymous maps require a length and zero offset. Empty ranges yield empty slices.
- File mappings require a regular file and stay within its original size, even after `remap`. Range offsets start at the visible window. Use ordinary reads for virtual files with unreliable sizes.
- `map_if_safe` requires `F_SEAL_WRITE` and `F_SEAL_SHRINK` together, or `STATX_ATTR_VERITY`. Closing its temporary descriptor can release process-scoped POSIX record locks on the file.
- `UncheckedAdvice::Remove` erases file data and requires whole, aligned pages. `Free` may discard data later. Avoid borrowing those bytes until rewritten. Hardware fault injection (`Advice::HwPoison`) is disabled.
- Huge pages, locking and executable mappings depend on host policy. `huge(None)` reads `/proc/meminfo`. `no_probe_handle()` has no effect on Linux. The optional Rust `stable_deref_trait` integration is unavailable.
