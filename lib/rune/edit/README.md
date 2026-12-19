# rune_edit

Keep one `TextEdit` in application state. Use `text()` to save a document and `display_text()` to shape it for the screen.

```rattle
#![dialect(Rust)]

use rune_edit::{Caret, Event, InputBudget, TextEdit};
use rune_core::TextStyle;
use rune_text::Layout;

fn main() {
    let mut note = TextEdit::from("Dawn\nDusk")
        .multiline(true)
        .with_input_budget(InputBudget::utf16_user(256));
    note.set_carets(Caret::caret(4), [Caret::caret(9)]);

    let layout = Layout::new(&note.display_text(), TextStyle::new(15.0, 400.0), None);
    let effect = note.handle(&Event::Paste(" at 6\n at 8".into()), &layout);
    assert!(effect.handled);
    assert_eq!(note.text(), "Dawn at 6\nDusk at 8");
    assert!(note.undo());
    assert_eq!(note.text(), "Dawn\nDusk");
}
```

Add `//lib/rune/edit:rune_edit` to your target. Direct layout users also depend on `//lib/rune/core:rune_core` and `//lib/rune/text:rune_text`. The [note example](examples/note.rt) exercises a heading, a simultaneous edit, composition and a save/restore cycle. Run it without a window.

```sh
bazelisk run //lib/rune/edit:note
bazelisk test //lib/rune/edit:all
```

## Input and display

- `TextEdit::new()` creates an empty single-line field. `TextEdit::from(text)` recognises line breaks. Use `.multiline(true)` for a composer or `.rich().with_return_inserts_newline(true)` for a document. A composer submits on Enter and inserts a newline on Shift+Enter. A document reserves primary+Enter for submission.
- Give `handle` the layout of the current display. Rebuild it after a change. A key-down event carries navigation or a shortcut. `Event::Text` commits text and `Event::Paste` inserts clipboard content. Only the host receives `EditResult::copy` and `submitted`. The editor never opens a clipboard, sends a message or executes a command.
- `set_selection(anchor, focus)` and `set_carets` take UTF-8 byte offsets into committed text. The first caret is primary. Overlapping selections merge. Clipboard order follows the document. One pasted line per caret distributes those lines, otherwise each caret receives the entire paste. A shared length budget counts either scalar values or UTF-16 units and truncates at grapheme boundaries.
- `display_caret`, `display_selection`, `display_secondary` and `display_preedit` address the visible string. Pass layout hit-test results to `select_at`. `DisplayMap` maps offsets through hidden ranges, labels and IME composition. Concealment changes presentation only. It provides no confidentiality.
- `Ime::Preedit` accepts optional composition clauses. Surrounding text for the input method is available through `ime_text_window`. `accessibility` exposes directed UTF-16 positions in its own display text. `select_accessible` translates those positions back. The host owns platform accessibility registration.
- `key_in_on` accepts an explicit `KeyPlatform` for desktop conventions. `apply_commands` accepts native selector commands and an application-owned kill buffer. An app can supply its own locale-specific quotes and replacements with `TextSubstitutions`. Smart periods require the host to arm and confirm the second space.

## Rich documents

`TextEdit::from_parts` combines text, `MarkRange` values and per-paragraph `Block` values. Mark ranges exclude their final byte. `allow_marks` and `allow_blocks` constrain formatting. `set_mark` with no selection changes the next typed text. Headings imply bold and code blocks suppress inline formatting. `insert_pill` associates an application id with one atomic label. `selected_with_pills` can project that id to another string during export.

`rich_snapshot` captures projected ranges without cloning the document or history. Resolve spans later with `snapshot.display_spans(&theme, ink, size)`. The host can draw strike lines, list markers, rules, gutters and quote bars using `marks()` and `paragraphs()`.

`from_html` and `to_html` read and write saved fragments. `from_html_with_color` also accepts hard-coded ink colours. Clipboard `paste_html(html, plain)` drops application token ids by default. `paste_html_with_pills` opts in to trusted tokens. `HtmlOptions` lets the host map images to and from pills explicitly. No URL is fetched. Treat callback inputs as untrusted. Validate allowed origins and ids before loading an asset.

## History and rendering

A source command can replace several UTF-8 ranges at once with `edit.replace_ranges(&[(0..0, "  "), (4..6, "")], Caret::caret(2), vec![])`. The ranges must be in document order, disjoint, and valid for the original text. Replacements preserve CRLF verbatim. Carets refer to the result. An accepted change records a single undo step with the original selections. Invalid or over-budget commands return `false` without partial insertion. This programmatic operation observes `BudgetScope::AllEdits` and declines on password, read-only and composing fields.

`undo_group` groups document edits. `edit_burst` groups layout invalidations separately. `content_revision` changes when committed bytes change. Formatting can change with a stable text revision, so also redraw handled events. `view_snapshot` retains the current model identity and omits undo entries. `certify_text_hash` opts a large document into tracking XXH64 splice hints. These non-cryptographic hashes are for local rendering caches.

Save `history_json(max_steps, max_bytes)` alongside the document if undo needs to survive a restart. It includes document contents and deleted text. Apply the same storage and access policy as for the source. `restore_history_json` validates the change chains before replacing active history. If the saved text differs, the current document becomes a new undo step. The newest undo entry is kept even if it exceeds the requested history budget. Limits count history data separately from JSON framing and current document bytes.

## Password fields

`SecretInput` and `SecretString` are non-cloning owners with redacted debug output. `take_secret` moves a value out of the field and resets visibility. Use `expose_secret` for explicit access. Hidden multiline fields use a fixed-width mask. Even revealed passwords cannot be copied through an editor command, extracted for drag-and-drop, serialized as HTML or history, or exposed to IME or accessibility consumers.

The optional `//lib/rune/edit:rune_edit_comparison` target provides `SecretEq` via [rattle_crypto_core](../../cryptography). The comparison treats lengths as public and shares that library's Linux x86-64 assumptions. The editor itself has no assembly dependency.

```rattle
#![dialect(Rust)]

use rune_edit_comparison::{SecretEq, SecretInput, SecretString};

fn main() {
    let field = SecretInput::new("sample");
    let expected = SecretString::new("sample");
    assert!(field.ct_eq_secret(&expected));
    assert!(!field.is_revealed());
}
```

## Verification

The [plain](src/parity.tsv), [rich](src/document.tsv), [HTML](src/html.tsv) and [editing](src/editing.tsv) traces are outputs recorded from [Rune](https://github.com/anomalyco/rune/tree/95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415/crates/rune-edit). The first column gives each operation. [Native replay](src/parity.rt) checks 383 actions for committed text, directed selection, undo/redo counts, display, composition and clipboard or submit effects after each action. Rich traces also check secondary carets, marks, blocks, soft breaks and serialized HTML. A separate test round-trips an upstream version 2 history document. Rune's [MIT notice](../LICENSE) also covers the CSS colour table. Tests and production code require no Rust runtime.

## Caveats / Unsupported

- This is a fragment reader for editor markup. Unknown tags lose their formatting. Stylesheets, script execution, browser layout and general HTML sanitization are outside its scope. Inline formatting depth is limited to 128 levels. Plain input budgets use the clipboard's plain fallback for rich paste.
- History persistence supports Rune's version 2 format. Restore limits are 16 MiB, 16 JSON levels, 1,048,576 values, 64 MiB of expanded paragraph metadata and 128 history steps. Live history keeps the latest large step and trims older entries.
- UTF-8 model positions cannot represent half a surrogate pair. Visual movement and wrapping follow the supplied Rune text layout. The default key path uses Linux conventions. Native IME windows, clipboard permissions, font discovery, painting and assistive technology remain host responsibilities.
- Password masking applies to the editing interface. Explicit model access, a revealed display and host-created copies can contain plaintext. Owned buffers are overwritten on release as a best effort. There is no guarantee about allocator copies, operating-system memory or compiler-level erasure. The editor is unproved. The optional comparison library's assurances do not cover editor allocations or event handling.
