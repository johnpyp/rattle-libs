# Trees and sortable lists

[The review queue](examples/navigation.rt) pairs a project tree with a sortable list. Run the example headlessly to write a PNG of a drag in progress.

```sh
bazelisk run //lib/rune/kit:navigation -- /tmp/review.png dark 2x lift
```

Both controls keep state in your application. The tree owns a hierarchy of stable IDs and your payloads. The list proposes a move and leaves the collection to you. This small program moves a file down one place using the keyboard.

```rattle
#![dialect(Rust)]

use rune_kit::{FileNode, FileTree, Kit, SortableItem, SortableList, SortableState, Tree, TreeModel};
use rune_runtime::{Env, KeyEvent, Mods, Runtime, row, text};

struct Review {
    files: TreeModel<FileNode<()>>,
    paths: Vec<String>,
    order: SortableState,
}

fn main() {
    let paths = vec!["src/a.rt".to_owned(), "src/b.rt".to_owned()];
    let mut files = FileTree::new().build(paths.iter().map(|path| (path, ())));
    files.expand_all();
    let state = Review { files, paths, order: SortableState::new() };
    let mut app = Runtime::new(state, |s, _| {
        let k = Kit::new(false);
        let tree = Tree::new(|s: &Review| &s.files, |s| &mut s.files, FileNode::label)
            .name("Changed files")
            .build(s, &k);
        let queue = SortableList::new("queue")
            .state(&s.order, |s: &mut Review| &mut s.order)
            .items(s.paths.iter().map(|id| SortableItem::new(id, id, text(id))))
            .on_move(|s, change| {
                change.apply(&mut s.paths, String::as_str);
            })
            .build(&k);
        row().child(tree.w(240.)).child(queue.w(240.))
    }, (480., 180.), Env::default());
    app.frame(0.);
    assert!(app.focus("queue"));
    app.frame(0.);
    assert!(app.key_down(KeyEvent::new("ArrowDown", Mods::ALT)));
    assert_eq!(app.state.paths[0], "src/b.rt");
}
```

## Tree

Use `insert_branch` for a folder whose children arrive on expansion. A filter shows matching nodes and their ancestors. Ordinary selection and cursor updates reuse the visible order. Give each tree a distinct `.key(...)` when rendering several together. `FileTree` accepts slash-separated strings, uses numeric Unicode collation, and compacts single-folder chains by default. Pass `.compact_folders(false)` to retain every intermediate key.

- Arrow keys traverse the tree. Left and Right close and open branches, mirrored in right-to-left layouts. Home, End, Page Up, Page Down and type-ahead move the cursor. Enable `.multi_select(true)` on the model for ranges and modifier clicks.
- `.on_rename(...)` enables F2. Enter or blur commits the draft and Escape cancels it. To edit an offscreen item programmatically, call `model.reveal(id, tx)` before `model.begin_edit_stem(id, name)`.
- `.on_move(...)` enables pointer reordering and Alt with arrows for sibling moves, indent and outdent. Inspect `rune_kit::tree::TreeDropTarget`, decide policy in `.can_move(...)`, and call `model.reparent(id, &target)` to accept. This changes only the hierarchy. IDs and file paths stay intact. Applications own any filesystem operation.

## Sortable list

Press Space or Enter to pick up a row, use arrows to preview, then press Space or Enter to commit. Escape cancels. Alt with Up or Down moves immediately. Use `.handle(width, grip)` for a dedicated drag area, `.on_press(...)` for ordinary clicks and `.on_drop_onto(...)` with `.can_drop_onto(...)` for nesting. A move index counts positions **after removing the moving items**. `on_move_multi` handles all reorders when supplied, including single rows. Multi-row moves never fall back to a single-row callback. For multi-row or cross-group moves the callback applies the change in the supplied ID order.

For long lists, use `.virtual_rows(count, estimated_height, key, build)` instead of `.items(...)`. Return the same unique ID from both callbacks. Change `.virtual_rows_version(...)` whenever the sequence changes, including a same-length reorder. Supply `.virtual_selected(...)` and `.virtual_draggable(...)` so offscreen multi-drag membership can be resolved without building those rows. Use `.virtual_row_heights(...)` for mixed sizes. The viewport keeps pointer capture during autoscroll even when the source row is recycled.

## Caveats / Unsupported

- Reordering stays inside one control. There is no native drag-out or detached drag window. Named groups use eager rows. Virtual rows form one list. Eager heights are explicit and default to 36 logical pixels. Virtual sizes start as estimates and refine as rows appear.
- Accessibility exposes mounted rows, role, selection, disclosure, actions and descriptions. The list uses its value for move feedback. Dedicated live-region announcements and platform-specific move actions are unavailable.
- The tree uses Kit icons and clips long labels without a gradient fade. Lift previews stay within the list. Virtual rows use the item label for the preview. Eager rows can lift the actual content or provide a custom preview.
