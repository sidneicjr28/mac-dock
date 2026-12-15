#version 440
// Liquid-glass lighting over the compositor's blur: lit rim, bevel, inner glow and sheen,
// all derived from a rounded-rect SDF in pixels. Output is premultiplied alpha.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    float radius;
    float strength;
    vec4 tint;          // premultiplied
    vec2 light;         // unit vector pointing towards the light (y down)
};

vec4 over(vec4 dst, vec3 rgb, float a) {
    return vec4(rgb * a, a) + dst * (1.0 - a);
}

void main() {
    vec2 pos = qt_TexCoord0 * size;
    vec2 half_ = size * 0.5;
    vec2 p = pos - half_;
    float r = min(radius, min(half_.x, half_.y));
    vec2 q = abs(p) - (half_ - r);
    vec2 m = max(q, 0.0);
    float d = length(m) + min(max(q.x, q.y), 0.0) - r;   // < 0 inside

    vec2 s = vec2(p.x < 0.0 ? -1.0 : 1.0, p.y < 0.0 ? -1.0 : 1.0);
    vec2 n = dot(m, m) > 0.0 ? normalize(m) * s
           : (q.x > q.y ? vec2(s.x, 0.0) : vec2(0.0, s.y));

    float depth = -d;
    float facing = max(dot(n, light), 0.0);
    float away = max(dot(n, -light), 0.0);
    float bevel = clamp(min(size.x, size.y) * 0.18, 3.0, 14.0);

    vec4 c = tint;

    // Bevel: light side catches light, far side falls into shade.
    float band = 1.0 - smoothstep(0.0, bevel, depth);
    c = over(c, vec3(0.0), band * band * 0.10 * away * strength);
    c = over(c, vec3(1.0), band * band * 0.14 * facing * strength);

    // Soft inner glow along the whole edge.
    float glow = 1.0 - smoothstep(0.0, bevel * 2.0, depth);
    c = over(c, vec3(1.0), glow * 0.035 * strength);

    // Sheen: brighter top fading down, with a faint diagonal streak.
    float top = 1.0 - smoothstep(0.0, 0.6, pos.y / size.y);
    float streak = smoothstep(0.25, 0.0, abs(dot(qt_TexCoord0 - vec2(0.3, 0.0), normalize(vec2(1.0, 0.6)))));
    c = over(c, vec3(1.0), (top * 0.05 + streak * top * 0.04) * strength);

    // Specular rim: hot on the lit side, a faint reflection opposite.
    float rim = 1.0 - smoothstep(0.0, 1.6, depth);
    float spec = 0.10 + 0.55 * pow(facing, 1.5) + 0.22 * pow(away, 2.0);
    c = over(c, vec3(1.0), clamp(rim * spec * strength, 0.0, 1.0));

    float coverage = clamp(0.5 - d, 0.0, 1.0);
    fragColor = c * coverage * qt_Opacity;
}
