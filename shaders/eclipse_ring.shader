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
    if (radius < 0.82 || radius > 1.15) {
        discard;
    }
    vec2 radial = p / max(radius, 0.001);
    vec2 sunward = normalize(flare_direction);
    float facing = max(dot(radial, sunward), 0.0);
    float angle = atan(radial.y, radial.x);
    float pulse = 0.5 + 0.5 * sin(angle * 22.0 + TIME * 0.7 + sin(angle * 5.0) * 0.65);
    float spokes = pow(pulse, 9.0);

    float coronaRadius = 0.895;
    float rayLength = 0.035 + streamer_length * (0.055 + 0.105 * pow(facing, 5.0));
    float rayEnd = coronaRadius + rayLength * (0.45 + 0.55 * spokes);
    float rayBand = smoothstep(coronaRadius - 0.022, coronaRadius + 0.006, radius)
        * (1.0 - smoothstep(rayEnd - 0.012, rayEnd + 0.018, radius));
    float rays = rayBand * (0.12 + 0.88 * spokes) * (0.2 + 0.8 * pow(facing, 2.0));
    float innerRing = exp(-pow((radius - 0.914) / 0.009, 2.0));
    float outerRing = exp(-pow((radius - 0.952) / 0.025, 2.0));
    float halo = exp(-pow((radius - 0.914) / 0.062, 2.0));
    float beadRadius = 0.922 + streamer_length * 0.075;
    float bead = pow(facing, 42.0) * exp(-pow((radius - beadRadius) / 0.03, 2.0));
    float hotArc = pow(facing, 4.0);
    float alpha = clamp(strength, 0.0, 1.0) * (innerRing * 0.52 + outerRing * 0.3 + halo * 0.18 + rays * 0.56)
        + clamp(bead_strength, 0.0, 1.0) * bead * 0.62;
    vec3 amber = mix(vec3(1.0, 0.24, 0.055), vec3(1.0, 0.59, 0.2), 0.25 + hotArc * 0.75);
    vec3 hot = mix(amber, vec3(1.0, 0.95, 0.72), clamp(innerRing * 0.72 + hotArc * 0.28, 0.0, 1.0));
    ALBEDO = hot;
    ALPHA = clamp(alpha, 0.0, 0.9);
}
