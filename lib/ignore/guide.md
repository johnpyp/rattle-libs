# Choosing a traversal API

| Use case | Entry point |
| --- | --- |
| Lazy depth-first traversal | `Walk::new(path)` or `WalkBuilder::from_iter(roots).build()` |
| Multiple workers sharing a queue | `WalkBuilder::build_parallel` |
| A watcher receives changed paths | `WalkBuilder::build_matchers` |
| A file-oriented search command | `Walker::new(Options)` and `walk` or `walk_parallel` |
| One ignore file or a string | `Gitignore::new` or `GitignoreBuilder` |
| Explicit include/exclude globs | `overrides::OverrideBuilder` |
| File-type catalogs and selections | `types::TypesBuilder` |

## Rules and precedence

Explicit roots always enter a walk. A root of `-` produces an entry for
standard input in `WalkBuilder`. `Walker` treats it as a literal file name,
so a command can interleave standard input with searches itself.

1. Overrides run first. Here `*.rs` includes matches, `!vendor/**` rejects
   matches, and a positive override excludes other **files** implicitly.
   Unmatched directories remain traversable.
2. Look for a matching ignore rule by source, in priority order. Later
   custom file names win, followed by `.ignore`, `.gitignore`, Git's
   `info/exclude`, the global Git excludes file and explicit `add_ignore`
   files. Within one source the nearest directory wins, then the last
   matching line. Git-specific rules stop at a repository boundary.
   Set `require_git(false)` to read them outside repositories.
3. A rejection stops evaluation. File-type selections run next. Both an
   include rule and a positive type match can make a hidden file visible.
   Unmatched hidden names are skipped by default.
4. Size and entry filters can further prune the result. A rejected
   directory prevents visits to its children. Explicit file roots bypass
   these filters.

`WalkBuilder::hidden(true)` enables hidden-name filtering.
`Options { hidden: true, ..Options::default() }` includes hidden names for
the file-oriented adapter. To disable the standard policy as a group use
`standard_filters(false)` or `Options::unfiltered()` respectively.

Use `TypesBuilder::new()` for an empty catalog or `with_defaults()` for
the built-ins. `add_def("text:include:md,txt")` uses existing type definitions.
`select` and `negate` apply in order. A positive selection restricts unmatched
files. `matched` carries the winning definition when there is one.

## Parallel visitors

```rattle
use rattle_ignore::{WalkBuilder, WalkState};
use std::sync::atomic::{AtomicUsize, Ordering};

let count = AtomicUsize::new(0);
let mut builder = WalkBuilder::new(".");
builder.threads(4).build_parallel().run(|| Box::new(|item| {
    let entry = item.unwrap();
    if entry.is_file() {
        count.fetch_add(1, Ordering::Relaxed);
    }
    WalkState::Continue
}));
println!("{} files", count.load(Ordering::Relaxed));
```

The factory creates a setup visitor for root errors and a visitor per
worker. Worker callbacks may borrow caller state and keep local mutable
buffers. For named visitor types implement `ParallelVisitorBuilder` and
`ParallelVisitor` and use `visit`. Return `Skip` to prune a subtree and
`Quit` to cancel queued tasks. In-flight callbacks can still complete.
Ordering across workers is unspecified. Use serial traversal for deterministic
output. `threads(0)` uses available parallelism capped at 12 workers.

## Watchers and source locations

```rattle
use rattle_ignore::WalkBuilder;

let mut tree = WalkBuilder::new(".");
tree.max_depth(Some(4));
let mut view = tree.build_matchers().pop().unwrap();
let path = view.normalize("./src/change.rt").unwrap();
let (decision, issue) = view.matched_with_errors(&path, false);
if let Some(error) = issue {
    eprintln!("{error}");
}
if !decision.is_ignore() && decision.is_within_depth() {
    println!("{}", path.display());
}
view.clear_cache();
```

Pass a **root-relative** path to `matched`. Use `normalize` to convert
absolute or working-directory-relative paths and reject locations outside
the root. It cleans components lexically, so it is unsuitable as a security
boundary. A directory below the minimum depth can still return
`should_descend()`. Cached per-directory rules stay stable until
`clear_cache()`. Rebuild a builder and matcher to refresh explicitly
registered or global ignore files. Entry callbacks need real directory
entries and do not run for these lexical queries.

A traversal error is an `Err` item. Malformed ignore rules can coexist with
valid matches. Check `DirEntry::error()`, `Gitignore::new`'s second result or
`GitignoreBuilder::add` for partial diagnostics. The convenience loader `Gitignore::new` ignores
missing files. Use `GitignoreBuilder::add` for I/O diagnostics.
`GitignoreBuilder::add_str`
stops at its first invalid line. `matched` returns a typed `Match` containing
the source rule, including its original text, optional source file and line.
`RuleSet` is the mutable variant. `RuleSet::add_line`, `Overrides::compile`
and `Walker::new` return [`Error`](src/error.rt) on failure. For example,
`Error::Glob` retains the pattern and `Error::UnrecognizedFileType` carries
the requested type name. To trace skipped entries install `on_skip`
before walking. The default path avoids formatting skip messages.

## Platform and tests

The implementation targets Unix paths and preserves non-UTF-8 file names.
Directory streams close before descent. Symlinks are followed for explicit
roots. For children, opt in with `follow_links(true)`. Directory cycles
produce a typed loop error, and `same_file_system(true)` blocks cross-device
descent. `skip_stdout(true)` uses Linux `/proc/self/fd/1` when available.

```sh
bazelisk test //lib/ignore:rattle_ignore_test
python3 lib/ignore/tests/upstream.py /path/to/ripgrep-16.0.0
```

The second command validates source checksums, translates the public
Unix behavior tests from an unmodified checkout in a temporary directory,
and runs 175 cases against this Rattle library. Private cache inspection,
Git configuration helpers and a pipe helper are excluded. The native suite
also exercises invalid UTF-8, partial errors, Git worktrees, cache refresh,
parallel pruning, file provenance and skip diagnostics.
