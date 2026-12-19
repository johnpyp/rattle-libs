# Frame-accurate timeline

```rust
#![dialect(Rust)]

use rune_kit::{Kit, Timeline, TimelineClip, TimelineState, TimelineTrack};
use rune_runtime::{Env, Runtime};

fn main() {
    let mut cut = TimelineState::new().with_fps(24.0);
    cut.add_track(TimelineTrack::new("v1", "Picture"));
    cut.add_clip(TimelineClip::new("intro", "v1", 0, 36).label("Opening"));
    let mut ui = Runtime::new(
        cut,
        |s, cx| Timeline::new(|s: &mut TimelineState| s)
            .key("cut")
            .build(s, [cx.size.w, cx.size.h], &Kit::new(true)),
        (680.0, 180.0),
        Env::default(),
    );
    ui.frame(0.0);
    let ruler = ui.rect("cut:ruler").unwrap();
    ui.pointer_down(ruler.x + 80.0, ruler.y + 8.0);
    ui.pointer_up(ruler.x + 80.0, ruler.y + 8.0);
    assert_eq!(ui.state.playhead(), 10);
}
```

Run `bazelisk run //lib/rune/kit:timeline_demo -- /tmp/cut.png` to draw the [six-track example](../../examples/timeline.rt). Add `light` as the second argument for the light theme.

The application owns `TimelineState`, including the camera, clips, selection, markers and active edit. Use `extend_clips` to import a batch with one index pass. Each stable clip ID names one slot. Frame positions and source ranges use whole frames.

Drag the ruler to scrub. Drag empty space to pan. Ctrl or Command plus wheel zooms around the pointer. Move a clip by its body and trim by its ends. Shift ripples the trim. Alt bypasses snapping during the drag. Left and Right move by one frame or ten with Shift. Home and End jump to the sequence boundaries. S toggles snapping. Escape cancels the current gesture.

Use `on_transaction` to observe Begin, Preview and one final Commit or Reject. Only a Commit writes the accepted diffs. Applications can record those diffs for undo. The control checks track locks, time and media bounds, overlap policy and your optional `validator` before applying changes. Use `on_playhead` for scrub updates, including the restored frame after cancellation.

## Caveats / Unsupported

- The timeline edits the clip model. Media decoding, playback, waveform generation and persistent undo history belong to the caller.
- The painter draws visible clips in three cached display-list layers and mounts only visible track headers. Visibility and snap queries can still scan the clip model.
- A host can pass pinch deltas to `handle_magnify`. The Linux event path exposes wheel zoom. The accessibility tree includes the ruler and mounted track headers. It has no per-clip focus tree or live speech announcements.
