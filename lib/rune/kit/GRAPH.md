# Node graphs

Keep the graph in application state. This example connects two typed
image ports and adds a dashed arrow. The default validator prevents a
second connection between the same ports.

```rattle
#![dialect(Rust)]

use rune_kit::{
    EdgeMarkers, EdgeStroke, GraphNode, Kit, NodeGraph, NodeGraphState,
    PortEndpoint, PortShape, PortSpec,
};
use rune_runtime::{Env, Runtime};

fn main() {
    let mut graph = NodeGraphState::new()
        .with_default_edge_markers(EdgeMarkers::directed());
    graph.add_node(GraphNode::new("input", "Scan", [-210.0, -42.0])
        .size(128.0, 84.0)
        .port(PortSpec::output("image", "Image").data_type("image")));
    graph.add_node(GraphNode::new("output", "Proof", [82.0, -42.0])
        .size(128.0, 84.0)
        .port(PortSpec::input("image", "Image").data_type("image")));

    let a = PortEndpoint::new("input", "image");
    let b = PortEndpoint::new("output", "image");
    let edge = graph.connect(a.clone(), b.clone()).unwrap();
    graph.set_edge_stroke(edge.id, EdgeStroke::new().with_dash([6.0, 4.0]));
    graph.set_port_shape(b.clone(), PortShape::Diamond);
    assert!(graph.connect(a, b).is_err());

    let mut ui = Runtime::new(graph, |state, cx| {
        NodeGraph::new("proof", state, |s: &mut NodeGraphState| s)
            .viewport([cx.size.w, cx.size.h])
            .build(&Kit::new(cx.dark()))
    }, (520.0, 240.0), Env::default());
    ui.frame(0.0);
    assert!(ui.focus("proof:port:input:image"));
}
```

See the [studio](examples/studio.rt) for a docked graph. Run
`bazelisk run //lib/rune/kit:studio -- /tmp/studio.png dark` to render a
local preview.

## Interactions

- Drag a port to connect it or focus the first port, press Enter, then
  focus and activate the second. The graph validates both gestures.
  `connect` performs validation for application requests. `add_edge`
  inserts an already accepted edge directly.
- Use brackets to cycle nodes and the arrow keys to move a selection.
  Shift-drag selects a region. Supply `.read_only(true)` for a view where
  topology changes are disabled. The app decides which edits to persist.
- An explicit `.viewport([width, height])` lets the view skip distant
  cards and labels. Keep the dimensions in sync with the pane. A custom
  routing function returns a world-space path for painting, hit tests
  and label placement.

## Style and geometry

`.with_look(...)` edits a graph palette derived from the active Kit.
Use `.port_style_for(...)` for a deterministic rule based on the node
and port. Explicit state overrides win independently for shape, radius
and hit size. `.port_view(...)` replaces the decoration while retaining
the graph’s keyboard and pointer handlers.

Choose `EdgeMarkers::directed()`, `bidirectional()` or `none()` for
the graph default. A per-edge `none()` suppresses inherited markers.
Clear that override to inherit again. A filled triangle meets the stroke
at its base. A chevron meets it at the tip. Both use the port radius
unless an explicit inset is set. Short routes scale their markers
together. Selection and hit testing use the underlying route, including
gaps on dashed lines.

Only open, single-contour paths are trimmed. Decorated curves are sampled
as line segments. Patterns shorter than one screen point per period or
requiring more than 8,192 dash steps on one edge fall back to a solid
stroke. Removing a node clears overrides on its ports and incident edges.
Replacing a node or edge with the same ID preserves its decorations.
