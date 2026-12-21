shader_type spatial;
// A small local glow, never a globe-sized additive flare. Earth occludes it.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform float flare_activity : hint_range(0.0, 1.0) = 0.0;
uniform float radial_blur : hint_range(0.0, 0.2) = 0.035;
uniform float grain_strength : hint_range(0.0, 0.1) = 0.025;
uniform float grain_scale : hint_range(64.0, 2048.0) = 900.0;

float hash21(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
    vec2 p = UV * 2.0 - 1.0;
    float radius = length(p);
    float angle = atan(p.y, p.x);
    float softEdge = 1.0 - smoothstep(0.68 - radial_blur, 1.0 + radial_blur, radius);
    float glow = exp(-radius * radius * 4.2) * softEdge;
    // Two overlapping starburst patterns fan out from just inside the solar disc.
    float rayPulse = 0.5 + 0.5 * sin(angle * 28.0 + TIME * 0.45);
    float fineRayPulse = 0.5 + 0.5 * sin(angle * 43.0 - TIME * 0.32 + 0.7);
    float rayOrigin = smoothstep(0.10, 0.29, radius);
    float rayReach = exp(-radius * 1.35) * softEdge;
    float rays = (pow(rayPulse, 7.0) * 0.72 + pow(fineRayPulse, 10.0) * 0.28)
        * rayOrigin * rayReach;
    float outerHalo = exp(-pow((radius - 0.72) / 0.17, 2.0));
    vec2 screen_cell = floor(SCREEN_UV * grain_scale);
    vec2 spherical_cell = floor(vec2(angle * 72.0, radius * 96.0));
    float screen_grain = hash21(screen_cell + floor(TIME * 3.0) * vec2(17.0, 31.0));
    float spherical_grain = hash21(spherical_cell + vec2(floor(TIME * 2.0), 19.0));
    float grain = mix(screen_grain, spherical_grain, 0.45) - 0.5;
    float baseGlow = 0.19 * glow + 0.035 * outerHalo;
    float flareShape = 0.085 * rays;
    float alpha = clamp(strength, 0.0, 1.0)
        * (baseGlow + clamp(flare_activity, 0.0, 1.0) * flareShape);
    alpha *= 1.0 + grain * grain_strength * 2.0
        * clamp(glow + rays + outerHalo, 0.0, 1.0);
    ALBEDO = mix(vec3(1.0, 0.55, 0.23), vec3(1.0, 0.84, 0.5), glow);
    ALPHA = clamp(alpha, 0.0, 1.0);
}
