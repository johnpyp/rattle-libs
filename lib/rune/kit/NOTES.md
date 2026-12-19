# Structured notes

Choose `Note` for Markdown containing a short status report. A regular
`Markdown` view leaves these custom fences as ordinary code.

```rattle
#![dialect(Rust)]

use rune_kit::{Kit, Note};
use rune_runtime::{Env, Runtime};

fn main() {
    let source = "~~~facts\nInterval: 60 seconds\n~~~\n";
    let mut ui = Runtime::new(source, |source, cx| {
        Note::new(source).key("brief").width(cx.size.w)
            .build(&Kit::new(cx.dark()))
    }, (360.0, 140.0), Env::default());

    ui.frame(0.0);
    assert!(ui.accessibility_tree().iter()
        .any(|item| item.label == "Interval: 60 seconds"));
}
```

The [field station example](examples/notes.rt) renders this report at two
widths. Both commands run without a desktop session.

```sh
bazelisk run //lib/rune/kit:notes -- /tmp/station.png
bazelisk run //lib/rune/kit:notes -- /tmp/narrow.png compact dark
```

```markdown
> [!tip] Adjust the sampling rate before the next field test.

~~~facts
Sensor: North ridge
Power: {verified} Solar
~~~

~~~compare
Before: Record one reading every five minutes.
After: Record one reading every minute.
~~~

~~~steps
{done} Sample at the new interval · Simulated input
{working} Check the battery estimate
{proposed} Install the updated logger
~~~

~~~size
app +14 −8 · tests +27 −0 · docs +5 −1 · 4 files
~~~

~~~rattle title="station.rt" {1}
fn sample_period() -> u32 {
-   300
+   60
}
~~~
```

- Fact and comparison labels end at the first colon. An indented
  continuation joins the previous value. Comparison cards stack when the
  supplied width is too narrow for all the columns.
- Steps default to `proposed`. The progress count includes `built`,
  `done`, `shipped` and `merged`. Status words, including `verified`, come
  directly from the note. They carry no authority.
- A size bar shows each group’s share of added and removed lines. Commas
  in counts are optional. The minus sign can also be an ASCII hyphen.
- Give code a quoted title, one-based line marks such as `{1,3-5}` or both.
  A leading plus or minus sign gets priority over a line mark. Copy emits a
  clipboard request for the displayed source, including signs and newlines.
  Unsafe control characters and bidirectional overrides become visible
  replacement characters.

## Existing documents and streams

For a single short source, `render_note(key, source, &kit)` uses the default
12-point gap. Pass any configured [Markdown](MARKDOWN.md) view to
`Note::from_markdown(view)` to retain the document’s reference definitions,
link and task callbacks, image resolver, caches and windowed rendering.
Set `.width(points)` to the content width after subtracting any padding.

Structured fences must be closed, top-level blocks. A partial fence stays
code while streaming. A special block may contain up to 4,096 lines, 256
KiB of body text and 4 KiB of metadata. Above those limits the renderer
shows ordinary code. The note viewer mounts all rows of each visible
block. Use `Markdown::windowed` to limit the number of blocks on screen.
