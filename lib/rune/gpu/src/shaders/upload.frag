#version 300 es
precision highp float;
uniform highp sampler2D image;
out vec4 pixel;
void main() {
    ivec2 at = ivec2(gl_FragCoord.xy);
    at.y = textureSize(image, 0).y - 1 - at.y;
    vec4 src = texelFetch(image, at, 0);
    pixel = vec4(src.rgb * src.a, src.a);
}
