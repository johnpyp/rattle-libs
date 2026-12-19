#version 300 es
precision highp float;
precision highp int;

// Primitive tags in quad.rt.
const int RECT = 0;
const int BORDER = 1;
const int ELLIPSE = 2;
const int LINE = 3;
const int IMAGE = 4;
const int MASK_GLYPH = 5;
const int COLOR_GLYPH = 6;
const int SHADOW = 7;
const int PATH = 8;
const int LAYER = 9;
const int BACKDROP = 10;

// Coordinates in the command stream and uploaded textures start at top left.
uniform vec2 viewport;
uniform int clipCount;
uniform vec4 clips[32];
uniform int stopCount;
uniform vec4 colors[16];
uniform float positions[16];
uniform highp sampler2D image;
uniform highp sampler2D mask;
uniform vec4 maskBounds;
uniform highp sampler2D backdrop;
uniform vec4 matrix[5];

flat in vec4 box;
flat in vec4 radii;
flat in vec4 rx;
flat in vec4 ry;
flat in vec4 color;
flat in vec4 info;
flat in vec4 ramp;
flat in vec4 dest;
flat in vec4 source;
out vec4 pixel;

float quant(float v) { return floor(clamp(v, 0.0, 1.0) * 255.0 + 0.5) / 255.0; }
vec4 pack4(vec4 v) { return floor(clamp(v, 0.0, 1.0) * 255.0 + 0.5) / 255.0; }
vec2 local(vec2 p, vec4 x, vec4 y) {
    return vec2(dot(x.xy,p) + x.z, dot(y.xy,p) + y.z);
}

// Same axis coverage and per-corner distance as rune_paint's Round.
float rounded(vec2 p, vec4 rect, vec4 rr, float scale) {
    if (min(rect.z,rect.w) <= 0.0) return 0.0;
    vec2 d = p - rect.xy;
    vec2 edge = min(d,rect.zw-d);
    bool right = d.x > rect.z * 0.5;
    bool bottom = d.y > rect.w * 0.5;
    float r = bottom ? (right ? rr.z : rr.w) : (right ? rr.y : rr.x);
    vec2 q = vec2(r) - edge;
    if (r > 0.0 && min(q.x,q.y) > 0.0) return quant(0.5 + (r-length(q))*scale);
    vec2 v = clamp(min(edge*scale+0.5,rect.zw*scale),0.0,1.0);
    return quant(v.x*v.y);
}

vec4 brush(vec2 p) {
    if (info.y == 0.0) return color;
    if (stopCount == 0) return vec4(0.0);
    float t = info.y == 1.0 ? dot(p,ramp.xy) + ramp.z : length((p-ramp.xy)*ramp.zw);
    if (t <= positions[0]) return pack4(colors[0]);
    for (int n = 1; n < stopCount; ++n) {
        if (t <= positions[n]) {
            float span = positions[n] - positions[n-1];
            float u = span <= 0.000001 ? 1.0 : (t-positions[n-1])/span;
            return pack4(mix(colors[n-1],colors[n],u));
        }
    }
    return pack4(colors[stopCount-1]);
}

vec4 tap(ivec2 p, int mode) {
    if (mode == IMAGE) {
        p = clamp(p,ivec2(0),textureSize(image,0)-1);
    } else {
        if (any(lessThan(p,ivec2(0))) || any(greaterThanEqual(p,ivec2(source.zw)))) return vec4(0.0);
        p += ivec2(source.xy);
    }
    vec4 texel = texelFetch(image,p,0);
    if (mode == MASK_GLYPH) return pack4(texel.r * color);
    vec4 rgba = pack4(vec4(texel.rgb * texel.a,texel.a));
    return mode == IMAGE ? rgba : pack4(rgba*color.a);
}

// Round each linear interpolation step like the byte compositor. Color
// samples are premultiplied before filtering, never after interpolation.
vec4 sampleImage(vec2 p, int mode) {
    if (info.x == 0.0) return tap(ivec2(floor(p)),mode);
    p -= 0.5;
    ivec2 at = ivec2(floor(p));
    vec2 uv = fract(p);
    float u = quant(uv.x);
    vec4 a = pack4(mix(tap(at,mode),tap(at+ivec2(1,0),mode),u));
    vec4 b = pack4(mix(tap(at+ivec2(0,1),mode),tap(at+ivec2(1),mode),u));
    return pack4(mix(a,b,quant(uv.y)));
}

// The indices and premultiplied equations match rune_core::BlendMode.
// Coverage interpolates the fully blended pair with the original destination.
vec4 composite(int op, vec4 s, vec4 d) {
    float alpha = s.a + d.a*(1.0-s.a);
    if (op == 1) return s+d;
    if (op == 2) return vec4(s.rgb*d.rgb + d.rgb*(1.0-s.a),alpha);
    if (op == 3) return vec4(s.rgb+d.rgb*(1.0-s.rgb),alpha);
    if (op == 4) return vec4(min(s.rgb,d.rgb),alpha);
    if (op == 5) return vec4(max(s.rgb,d.rgb),alpha);
    if (op == 6) return s*(1.0-d.a)+d;
    if (op == 7) return vec4(s.rgb*d.a+d.rgb*(1.0-s.a),d.a);
    if (op == 8) return d*(1.0-s.a);
    if (op == 9) return s*(1.0-d.a)+d*(1.0-s.a);
    if (op == 10) return s*d.a;
    return d*s.a;
}

vec4 filtered(vec4 c) {
    if (info.z == 0.0) return c;
    vec4 rgba = c.a > 0.0 ? vec4(c.rgb/c.a,c.a) : vec4(0.0);
    mat4 transform = mat4(matrix[0],matrix[1],matrix[2],matrix[3]);
    vec4 result = clamp(transform*rgba+matrix[4],0.0,1.0);
    return pack4(vec4(result.rgb*result.a,result.a));
}

void main() {
    vec2 screen = vec2(gl_FragCoord.x, viewport.y - gl_FragCoord.y);
    float clip = 1.0;
    for (int i=0; i<=clipCount; ++i) {
        if (maskBounds.z > 0.0 && int(maskBounds.w)==i) {
            clip=quant(clip*texelFetch(mask,ivec2(screen-maskBounds.xy),0).r);
        }
        if (i == clipCount) break;
        int c=4*i;
        vec4 x=clips[c+2];
        vec2 cp=local(screen,x,clips[c+3]);
        clip=quant(clip*rounded(cp,clips[c],clips[c+1],x.w));
    }
    if (clip == 0.0) discard;
    vec2 p = local(screen,rx,ry);
    int mode = int(ry.w);
    float scale = rx.w;
    float a = 1.0;
    vec4 src;
    if (mode == RECT || mode == BORDER) {
        src = brush(p);
        a = rounded(p,box,radii,scale);
        if (mode == BORDER) {
            vec4 inner = box + info.x*vec4(1.0,1.0,-2.0,-2.0);
            a = max(0.0,a-rounded(p,inner,max(radii-info.x,vec4(0.0)),scale));
        }
    } else if (mode == ELLIPSE) {
        src = brush(p);
        vec2 k = 2.0 / box.zw;
        vec2 delta = (p-(box.xy + 0.5*box.zw))*k;
        float norm = length(delta);
        float slope = length(delta*k);
        float d = slope > 1e-8 ? (norm-1.0)*norm/slope : -0.5*min(box.z,box.w);
        a = quant(0.5-d*scale);
    } else if (mode == LINE) {
        src = color;
        vec2 v=p-box.xy;
        float t=clamp(dot(v,box.zw)/max(1e-14,dot(box.zw,box.zw)),0.0,1.0);
        a=quant(0.5+(info.x-length(v-t*box.zw))*scale);
    } else if (mode == IMAGE) {
        a=min(rounded(p,box,radii,scale),rounded(p,dest,vec4(0.0),scale));
        vec2 uv=clamp((p-dest.xy)*source.zw+source.xy,0.0,1.0);
        src=sampleImage(uv*vec2(textureSize(image,0)),mode);
    } else if (mode == MASK_GLYPH || mode == COLOR_GLYPH) {
        src=sampleImage(p-box.xy,mode);
    } else if (mode == SHADOW) {
        src=texelFetch(image,ivec2(screen-box.xy),0);
    } else if (mode == PATH) {
        a=texelFetch(image,ivec2(screen-dest.xy),0).r;
        src=brush(p);
    } else {
        // Framebuffer textures are already in OpenGL coordinates.
        ivec2 at=ivec2(gl_FragCoord.xy);
        src=texelFetch(image,at,0);
        if (mode == BACKDROP) {
            float coverage=quant(clip*rounded(p,box,radii,scale));
            pixel=pack4(mix(texelFetch(backdrop,at,0),src,coverage));
            return;
        }
        src=pack4(filtered(src)*info.x);
        if (info.y != 0.0) {
            vec4 dst=texelFetch(backdrop,at,0);
            pixel=pack4(mix(dst,pack4(composite(int(info.y),src,dst)),clip));
            return;
        }
    }
    pixel=pack4(pack4(src*a)*clip);
}
