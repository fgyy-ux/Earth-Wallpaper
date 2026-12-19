shader_type spatial;
// Thin chromosphere rim. The broad corona and rays are a separate texture layer.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform float bead_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec2 flare_direction = vec2(1.0, 0.0);
uniform float streamer_length : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y * 2.0);
    float radius = length(p);
    if (radius < 0.88 || radius > 0.99) {
        discard;
    }

    vec2 radial = p / max(radius, 0.001);
    float sunward = max(dot(radial, normalize(flare_direction)), 0.0);
    float innerDistance = abs(radius - 0.914);
    float outerDistance = abs(radius - 0.952);
    float innerRim = 1.0 - smoothstep(0.006, 0.019, innerDistance);
    float outerRim = 1.0 - smoothstep(0.012, 0.042, outerDistance);
    float beadRadius = 0.922 + streamer_length * 0.075;
    float beadDistance = abs(radius - beadRadius);
    float contactBead = pow(sunward, 24.0)
        * (1.0 - smoothstep(0.008, 0.04, beadDistance));
    float alpha = strength * (innerRim * 0.72 + outerRim * 0.24)
        + bead_strength * contactBead * 0.62;
    ALBEDO = mix(vec3(1.0, 0.48, 0.17), vec3(1.0, 0.96, 0.76),
        clamp(innerRim * 0.72 + sunward * 0.28, 0.0, 1.0));
    ALPHA = clamp(alpha, 0.0, 0.88);
}
