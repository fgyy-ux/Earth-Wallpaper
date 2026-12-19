shader_type spatial;
// Thin chromosphere rim. The broad corona and rays are a separate texture layer.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform float bead_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec2 flare_direction = vec2(1.0, 0.0);
uniform float streamer_length : hint_range(0.0, 1.0) = 0.0;
uniform float horizon_softness : hint_range(0.02, 0.5) = 0.22;
uniform float shadow_softness : hint_range(0.02, 0.5) = 0.12;
uniform float radial_blur : hint_range(0.0, 0.03) = 0.006;
uniform float grain_strength : hint_range(0.0, 0.1) = 0.025;
uniform float grain_scale : hint_range(64.0, 2048.0) = 900.0;

float hash21(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
    vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y * 2.0);
    float radius = length(p);
    vec2 radial = p / max(radius, 0.001);
    float sun_dot = dot(radial, normalize(flare_direction));

    // Smooth, independent horizon and shadow-side attenuation for the rim.
    float horizon_mask = smoothstep(-horizon_softness, horizon_softness, sun_dot);
    float shadow_mask = smoothstep(-shadow_softness, shadow_softness, sun_dot);
    float inner_distance = abs(radius - 0.914);
    float outer_distance = abs(radius - 0.952);
    float inner_rim = 1.0 - smoothstep(0.006 - radial_blur,
        0.019 + radial_blur, inner_distance);
    float outer_rim = 1.0 - smoothstep(0.012 - radial_blur,
        0.042 + radial_blur, outer_distance);

    float bead_radius = 0.922 + streamer_length * 0.075;
    float bead_distance = abs(radius - bead_radius);
    float bead_facing = smoothstep(0.82, 0.98, max(sun_dot, 0.0));
    float contact_bead = bead_facing
        * (1.0 - smoothstep(0.008 - radial_blur, 0.04 + radial_blur, bead_distance));

    float quad_fade = smoothstep(0.875, 0.89, radius)
        * (1.0 - smoothstep(0.975, 0.995, radius));
    float rim = (inner_rim * 0.72 + outer_rim * 0.24)
        * mix(0.48, 1.0, horizon_mask)
        * mix(0.55, 1.0, shadow_mask);
    float alpha = (strength * rim + bead_strength * contact_bead * 0.62) * quad_fade;

    // Low-amplitude screen and angular grain helps prevent GLES2 banding.
    float angle = atan(radial.y, radial.x);
    vec2 screen_cell = floor(SCREEN_UV * grain_scale);
    vec2 ring_cell = floor(vec2(angle * 72.0, radius * 96.0));
    float screen_grain = hash21(screen_cell + floor(TIME * 3.0) * vec2(17.0, 31.0));
    float ring_grain = hash21(ring_cell + vec2(floor(TIME * 2.0), 19.0));
    float grain = mix(screen_grain, ring_grain, 0.45) - 0.5;
    alpha *= 1.0 + grain * grain_strength * 2.0
        * clamp(inner_rim + outer_rim, 0.0, 1.0);

    ALBEDO = mix(vec3(1.0, 0.48, 0.17), vec3(1.0, 0.96, 0.76),
        clamp(inner_rim * 0.72 + max(sun_dot, 0.0) * 0.28, 0.0, 1.0));
    ALPHA = clamp(alpha, 0.0, 0.88);
}
