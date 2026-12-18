shader_type spatial;
// A small local glow, never a globe-sized additive flare. Earth occludes it.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

uniform float strength : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    vec2 p = UV * 2.0 - 1.0;
    float radius = length(p);
    float angle = atan(p.y, p.x);
    float glow = exp(-radius * radius * 4.2) * (1.0 - smoothstep(0.68, 1.0, radius));
    float rayPulse = 0.5 + 0.5 * sin(angle * 18.0 + TIME * 0.45);
    float rays = pow(rayPulse, 7.0) * exp(-pow((radius - 0.58) / 0.25, 2.0));
    float outerHalo = exp(-pow((radius - 0.72) / 0.17, 2.0));
    ALBEDO = mix(vec3(1.0, 0.55, 0.23), vec3(1.0, 0.84, 0.5), glow);
    ALPHA = clamp(strength, 0.0, 1.0) * (0.19 * glow + 0.075 * rays + 0.035 * outerHalo);
}
