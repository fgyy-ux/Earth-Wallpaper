shader_type spatial;
// GLES2-friendly atmospheric limb glow: one smooth shell, no radial sectors.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform vec2 flare_direction = vec2(1.0, 0.0);
uniform float streamer_length : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y * 2.0);
    float radius = length(p);
    vec2 radial = p / max(radius, 0.001);

    // The quad grows slightly during emergence. Keep the atmospheric shell
    // aligned to Earth's limb as its transform grows.
    float limb_radius = 1.0 / (1.22 + 0.14 * streamer_length);
    float dist_to_limb = radius - limb_radius;
    float limb_line = exp(-pow(dist_to_limb / 0.012, 2.0));
    float scattering = pow(max(1.0 - abs(dist_to_limb) * 26.0, 0.0), 4.0);
    float outer_haze = exp(-max(dist_to_limb, 0.0) * 22.0)
        * smoothstep(-0.012, 0.008, dist_to_limb);

    float sun_dot = dot(radial, normalize(flare_direction));
    float night_fade = smoothstep(-0.72, -0.08, sun_dot);
    float warm_gradient = smoothstep(-0.02, 0.92, sun_dot);
    float sun_hotspot = pow(max(sun_dot, 0.0), 8.0);
    vec3 azure = vec3(0.18, 0.52, 0.96);
    vec3 gold = vec3(1.0, 0.78, 0.46);
    vec3 limb_color = mix(azure, gold, warm_gradient);
    limb_color = mix(limb_color, vec3(1.0, 0.96, 0.82), sun_hotspot * 0.42);

    float alpha = clamp(strength, 0.0, 1.0)
        * (0.34 * limb_line + 0.24 * scattering + 0.08 * outer_haze)
        * night_fade;

    ALBEDO = limb_color;
    ALPHA = clamp(alpha, 0.0, 0.72);
}
