#version 300 es
precision highp float;

layout(location=0) in vec4 bounds;
layout(location=1) in vec4 shape;
layout(location=2) in vec4 corners;
layout(location=3) in vec4 inverseX;
layout(location=4) in vec4 inverseY;
layout(location=5) in vec4 tint;
layout(location=6) in vec4 params;
layout(location=7) in vec4 gradient;
layout(location=8) in vec4 placement;
layout(location=9) in vec4 crop;
uniform vec2 viewport;

flat out vec4 box;
flat out vec4 radii;
flat out vec4 rx;
flat out vec4 ry;
flat out vec4 color;
flat out vec4 info;
flat out vec4 ramp;
flat out vec4 dest;
flat out vec4 source;

void main() {
    vec2 at = vec2((gl_VertexID & 1) == 0 ? bounds.x : bounds.z,
                   (gl_VertexID & 2) == 0 ? bounds.y : bounds.w);
    gl_Position = vec4(vec2(2.0, -2.0) * (at / viewport) + vec2(-1.0, 1.0), 0.0, 1.0);
    box = shape;
    radii = corners;
    rx = inverseX;
    ry = inverseY;
    color = tint;
    info = params;
    ramp = gradient;
    dest = placement;
    source = crop;
}
