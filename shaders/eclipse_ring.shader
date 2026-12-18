shader_type spatial;
// Earth-centered eclipse corona with radial streamers. A single quad keeps
// the effect inexpensive while depth testing lets Earth cover the inner arc.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform float bead_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec2 flare_direction = vec2(1.0, 0.0);
uniform float streamer_length : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y * 2.0);
    float radius = length(p);
    // Skip the empty center and corners of the fullscreen-sized corona quad.
    if (radius < 0.82 || radius > 1.08) {
        discard;
    }
    vec2 radial = p / max(radius, 0.001);
    vec2 sunward = normalize(flare_direction);
    float facing = max(dot(radial, sunward), 0.0);
    float angle = atan(radial.y, radial.x);
    float pulse = 0.5 + 0.5 * sin(angle * 22.0 + TIME * 0.7 + sin(angle * 5.0) * 0.65);
    float spokes = pow(pulse, 9.0);

    float coronaRadius = 0.895;
    float rayLength = 0.025 + streamer_length * (0.045 + 0.075 * pow(facing, 5.0));
    float rayEnd = coronaRadius + rayLength * (0.45 + 0.55 * spokes);
    float rayBand = smoothstep(coronaRadius - 0.022, coronaRadius + 0.006, radius)
        * (1.0 - smoothstep(rayEnd - 0.012, rayEnd + 0.018, radius));
    float rays = rayBand * (0.16 + 0.84 * spokes) * (0.28 + 0.72 * pow(facing, 2.0));
    float ring = exp(-pow((radius - 0.902) / 0.014, 2.0));
    float halo = exp(-pow((radius - 0.895) / 0.052, 2.0));
    float beadRadius = 0.91 + streamer_length * 0.06;
    float bead = pow(facing, 42.0) * exp(-pow((radius - beadRadius) / 0.03, 2.0));
    float alpha = clamp(strength, 0.0, 1.0)
        * (ring * 0.36 + halo * 0.2 + rays * 0.48)
        + clamp(bead_strength, 0.0, 1.0) * bead * 0.55;
    ALBEDO = mix(vec3(1.0, 0.43, 0.15), vec3(1.0, 0.88, 0.62), clamp(0.35 + facing * 0.65, 0.0, 1.0));
    ALPHA = clamp(alpha, 0.0, 0.82);
}
