#version 300 es
precision highp float;
precision highp int;

// Box averages round in byte space at each axis, like the CPU sweep.
uniform highp sampler2D image;
uniform int radius;
uniform int vertical;
uniform int extendEdge;
out vec4 pixel;

void main() {
    ivec2 at = ivec2(gl_FragCoord.xy);
    ivec2 axis = vertical != 0 ? ivec2(0,1) : ivec2(1,0);
    int size = vertical != 0 ? textureSize(image,0).y : textureSize(image,0).x;
    int center = vertical != 0 ? at.y : at.x;
    int lo = max(-radius, -center);
    int hi = min(radius, size-1-center);
    ivec4 sum = ivec4(radius);
    for (int i=lo; i<=hi; ++i) {
        int weight = 1;
        if (extendEdge != 0) {
            if (i == lo) weight += radius+lo;
            if (i == hi) weight += radius-hi;
        }
        sum += weight * ivec4(texelFetch(image, at + axis*i, 0)*255.0 + 0.5);
    }
    pixel = vec4(sum/(2*radius+1))/255.0;
}
