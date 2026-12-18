shader_type spatial;
// Persistent short diffraction rays with a stronger anamorphic contact flare.
// Earth depth-tests this camera-facing quad and naturally occludes its hidden half.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform float contact_strength : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    vec2 p = UV * 2.0 - 1.0;
    float taperX = 1.0 - smoothstep(0.12, 1.0, abs(p.x));
    float taperY = 1.0 - smoothstep(0.08, 1.0, abs(p.y));
    float radialGlow = exp(-dot(p, p) * 7.0);
    float horizontal = exp(-pow(p.y / (0.018 + abs(p.x) * 0.028), 2.0))
        * (1.0 - smoothstep(0.12, 1.0, abs(p.x)));
    float vertical = exp(-pow(p.x / (0.014 + abs(p.y) * 0.016), 2.0))
        * (1.0 - smoothstep(0.12, 0.94, abs(p.y)));
    float diagonalA = exp(-pow((p.y - p.x * 0.42) / 0.025, 2.0)) * taperX * taperY;
    float diagonalB = exp(-pow((p.y + p.x * 0.42) / 0.025, 2.0)) * taperX * taperY;
    float rays = horizontal * 0.44 + vertical * 0.32
        + (diagonalA + diagonalB) * 0.12 + radialGlow * 0.16;

    float contactStreak = exp(-pow(p.y / 0.025, 2.0)) * taperX * taperX;
    float contactGlow = exp(-pow(p.y / 0.12, 2.0)) * exp(-abs(p.x) * 3.2) * taperX;
    float contactCross = exp(-pow(p.x / 0.018, 2.0)) * pow(max(1.0 - abs(p.y), 0.0), 4.0);
    ALBEDO = mix(vec3(1.0, 0.55, 0.27), vec3(1.0, 0.9, 0.63), radialGlow);
    ALPHA = clamp(strength, 0.0, 1.0) * rays * 0.62
        + clamp(contact_strength, 0.0, 1.0)
            * min(0.72, contactStreak * 0.48 + contactGlow * 0.16 + contactCross * 0.16);
    ALPHA = clamp(ALPHA, 0.0, 0.86);
}
