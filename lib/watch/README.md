# rattle_watch

Notice an editor saving by rename, a directory gaining files, or a missing path returning. Poll from an existing event loop. Add `//lib/watch:rattle_watch` and `@rattle//library/std` to `deps`.

```rattle
#![dialect(Rust)]

use rattle_watch::Watcher;
use std::{io, time::Duration};

fn main() -> io::Result<()> {
    let mut files = Watcher::new().debounce(Duration::from_millis(120));
    files.watch("settings.toml")?;
    files.watch_tree("templates")?;

    // In an application, run this poll on each timer tick.
    for _ in 0..12 {
        std::thread::sleep(Duration::from_millis(40));
        for root in files.poll()? {
            println!("Reload {}", root.display());
        }
    }
    Ok(())
}
```

`watch` records a file or the direct children of a directory. `watch_tree` includes descendants. `watch_with(path, Depth::Entry)` tracks only the specified entry. Paths can be absent at registration. The first sample establishes a baseline. Registering the same path again resets that baseline. `unwatch` removes it.

`poll` returns changed root paths in order. `poll_changes` returns the changed entries grouped by root, including the old and new `Stamp`. Use one or the other per tick. The default quiet period is zero. With debouncing, each root must stay unchanged for the specified interval between polls before a notification is delivered. A failed scan advances no baselines.

For a one-off comparison, use `Stamp::read(path)?` or `Snapshot::read(dir, Depth::Recursive)?` followed by `previous.changes(&current)`. A stamp includes device, inode, size, permissions, modification time and change time. Access time is deliberately ignored. `change_time()` returns the inode change time. When another hard link is created or removed, `old.same_file_except_ctime(&new)` lets a caller recognize a candidate for content comparison. Recheck the bytes before reusing a revision.

## Inspect edits to a tree

Pass the path to a trusted folder. After the prompt, edit a file or save it
by renaming another file over it, then press Enter. This example returns
the changed entries, including removals. A rename across paths can appear
as a removal and a creation. Directory metadata can change as well.

```rattle
#![dialect(Rust)]
use rattle_watch::{Kind, Watcher};
use std::{env, io};

fn main() -> io::Result<()> {
    let folder = env::args().nth(1).ok_or_else(|| {
        io::Error::new(io::ErrorKind::InvalidInput, "Pass a folder to watch.")
    })?;
    let mut watcher = Watcher::new().max_entries(4096);
    watcher.watch_tree(&folder)?;
    println!("Make edits, then press Enter.");
    io::stdin().read_line(&mut String::new())?;
    for (root, changes) in watcher.poll_changes()? {
        println!("Changes under {}", root.display());
        for change in changes {
            let path = change.path.display();
            match change.kind {
                Kind::Created => println!("Added {path}"),
                Kind::Removed => println!("Removed {path}"),
                Kind::Modified => println!("Changed {path}"),
            }
        }
    }
    Ok(())
}
```

`change.before` and `change.after` are stamps. For a regular file,
`change.after.size()` gives its new length in bytes. A missing path has no
size. Permission errors propagate as I/O errors so the caller can retry
without treating an inaccessible file as deleted.

## Check a configuration read

Use two stamps for a cheap check before accepting a reload. This example
allows an optional file. A concurrent edit or a failed read returns an
error so a host can retain its last valid configuration and retry later.

```rattle
#![dialect(Rust)]
use rattle_watch::Stamp;
use std::{fs, io};

fn load(path: &str) -> io::Result<Option<String>> {
    let before = Stamp::read(path)?;
    if !before.exists() { return Ok(None); }
    let text = fs::read_to_string(path)?;
    if Stamp::read(path)? != before {
        return Err(io::Error::new(io::ErrorKind::Interrupted, "Settings changed while loading."));
    }
    Ok(Some(text))
}

fn main() -> io::Result<()> {
    match load("settings.toml")? {
        Some(text) => println!("Read {} bytes", text.len()),
        None => println!("Using defaults"),
    }
    Ok(())
}
```

Matching stamps cannot guarantee an atomic read. For a whole tree,
`Snapshot::bounded(path, Depth::Recursive, 4096)?` returns an owned sample
that you can keep and compare after loading the files.

## Caveats / Unsupported

- Unix metadata polling observes differences between samples. Transient changes can disappear between polls. A stamp is neither a content digest nor an authorization check.
- A tree scan examines all its entries and can overlap writes. Recheck a snapshot after loading if coherence matters. The default limit is 65,536 entries per root, adjustable with `max_entries`.
- An explicitly named symlink follows its target. A tree records symlinks below its root without descending through them. A directory tree can change during traversal. Watch trusted directories only.

Run `bazelisk test //lib/watch/...`.
