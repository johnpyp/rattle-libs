# rattle_ignore

Check a set of Git-style rules in memory. The last matching rule restores
`release.log`. A directory rule excludes the entire `build` subtree.

```rattle
#![dialect(Rust)]
use rattle_ignore::{Error, GitignoreBuilder};

fn main() -> Result<(), Error> {
    let mut rules = GitignoreBuilder::new("repo");
    let source = "*.log\n!release.log\nbuild/\n";
    rules.add_str(Some("repo/.gitignore".into()), source)?;
    let git = rules.build()?;

    let decision = git.matched("repo/release.log", false);
    assert!(decision.is_whitelist());
    let winner = decision.inner().unwrap();
    assert_eq!((winner.line, winner.original()), (2, "!release.log"));
    assert!(git.matched_path_or_any_parents("repo/build/report", false).is_ignore());
    Ok(())
}
```

Add `//lib/ignore:rattle_ignore` and `@rattle//library/std` to your target.
The matcher uses [`rattle_glob`](../glob/README.md). `matched` checks the
supplied path. Use `matched_path_or_any_parents` for a path whose parent
directories have not already passed your filters.

## Walk a notes directory

Index Markdown and text files below the current directory in a predictable
order. Project owners can add exclusions in `.indexignore` alongside the
standard ignore files. Report faulty rules even when an entry remains usable.
Printing paths with `{:?}` keeps embedded newlines visible on one line.

```rattle
#![dialect(Rust)]
use rattle_ignore::{Error, WalkBuilder, types::TypesBuilder};

fn main() -> Result<(), Error> {
    let mut types = TypesBuilder::new();
    types.add("notes", "*.{md,txt}")?.select("notes");
    let mut tree = WalkBuilder::new(".");
    tree.types(types.build()?)
        .add_custom_ignore_filename(".indexignore")
        .sort_by_file_name(|a, b| a.cmp(b));

    for item in tree.build() {
        let entry = item?;
        if let Some(issue) = entry.error() {
            eprintln!("{issue}");
        }
        if entry.is_file() {
            println!("{:?}", entry.path());
        }
    }
    Ok(())
}
```

For a complete search over the same tree, [feed the selected files to a
decoder and JSON printer](../search/io/README.md#search-a-project-tree).

## Filter changes from a file watcher

Build one matcher per root. Normalize each event to a root-relative path
before applying the rules. In an override list, a positive pattern selects
files and a leading `!` rejects matches.

```rattle
#![dialect(Rust)]
use rattle_ignore::{Error, WalkBuilder, overrides::OverrideBuilder};

fn main() -> Result<(), Error> {
    let mut selection = OverrideBuilder::new(".");
    selection.add("*.rt")?.add("!generated/**")?;
    let mut tree = WalkBuilder::new(".");
    tree.overrides(selection.build()?).max_depth(Some(3));
    let mut view = tree.build_matchers().pop().unwrap();

    for path in ["./src/job.rt", "./generated/bindings.rt", "./notes.md"] {
        let Some(relative) = view.normalize(path) else { continue };
        let (decision, issue) = view.matched_with_errors(&relative, false);
        if let Some(error) = issue {
            return Err(error)
        }
        if !decision.is_ignore() && decision.is_within_depth() {
            println!("{}", relative.display());
        }
    }
    Ok(())
}
```

This prints `src/job.rt`. Call `view.clear_cache()` when an ignore file
changes. The [guide](guide.md) covers rule precedence, directory pruning,
cache invalidation and parallel visitors. Run `bazelisk test //lib/ignore:all`
to exercise the walker.

## Caveats / Unsupported

- Traversal uses Unix filesystem metadata. `skip_stdout(true)` relies on
  Linux `/proc/self/fd/1` and has no effect when that lookup fails.
- File names can contain non-UTF-8 bytes. Ignore files must use UTF-8.
  The file loader skips invalid lines and keeps valid rules.
  `GitignoreBuilder::add_str` stops at the first malformed rule.
- `Gitignore::new` suppresses standalone I/O errors, including a missing
  file. Use `GitignoreBuilder::add` for full diagnostics. During traversal,
  inspect `DirEntry::error()` for problems in otherwise usable ignore files.
  The file-oriented `Walker` reports traversal issues as text.
- Explicit file roots bypass the usual filters. A rejected directory
  prevents visiting its children, even if a later rule includes one.
- Global Git configuration supports direct `excludesFile` settings.
  Git configuration includes and conditional includes are unsupported.
- Incremental matchers normalize paths lexically without resolving symlinks.
  They cache directory rules. Call `clear_cache()` after ignore-file edits
  and rebuild to pick up global or explicit file changes.

Adapted from [ignore 0.4.35](https://github.com/BurntSushi/ripgrep/tree/16.0.0/crates/ignore),
including its default file types, under the [MIT license](LICENSE-MIT).
