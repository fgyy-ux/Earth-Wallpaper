shader_type spatial;
// Earth-centered eclipse corona with radial streamers. A single quad keeps
// the effect inexpensive while depth testing lets Earth cover the inner arc.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform float bead_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec2 flare_direction = vec2(1.0, 0.0);
uniform float streamer_length : hint_range(0.0, 1.0) = 0.0;
uniform float horizon_softness : hint_range(0.02, 0.5) = 0.22;
uniform float shadow_softness : hint_range(0.02, 0.5) = 0.12;
uniform float shadow_floor : hint_range(0.0, 1.0) = 0.12;
uniform float radial_blur : hint_range(0.0, 0.03) = 0.006;
uniform float grain_strength : hint_range(0.0, 0.1) = 0.035;
uniform float grain_scale : hint_range(64.0, 2048.0) = 900.0;

float hash21(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float ray_band(float r, float start_radius, float end_radius, float edge_width) {
    float start_fade = smoothstep(start_radius - edge_width,
        start_radius + edge_width, r);
    float end_fade = 1.0 - smoothstep(end_radius - edge_width,
        end_radius + edge_width, r);
    return start_fade * end_fade;
}

float blurred_ray_band(float r, float start_radius, float end_radius, float blur) {
    float width = max(blur, 0.001);
    // A three-tap radial alpha blur softens streamer ends without extra textures.
    return (ray_band(r - width, start_radius, end_radius, width)
        + 2.0 * ray_band(r, start_radius, end_radius, width)
        + ray_band(r + width, start_radius, end_radius, width)) * 0.25;
}

void fragment() {
    vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y * 2.0);
    float radius = length(p);
    vec2 radial = p / max(radius, 0.001);
    vec2 sunward = normalize(flare_direction);
    // On this Earth-centered quad the radial vector approximates the surface
    // normal at the limb. Both masks are smooth and intentionally independent.
    float horizon_dot = dot(radial, sunward);
    float horizon_mask = smoothstep(-horizon_softness, horizon_softness, horizon_dot);
    float shadow_mask = smoothstep(-shadow_softness, shadow_softness, horizon_dot);
    float facing = max(horizon_dot, 0.0);
    float angle = atan(radial.y, radial.x);
    float pulse = 0.5 + 0.5 * sin(angle * 22.0 + TIME * 0.7 + sin(angle * 5.0) * 0.65);
    float spokes = pow(pulse, 9.0);

    float coronaRadius = 0.895;
    float rayLength = 0.025 + streamer_length * (0.045 + 0.075 * pow(facing, 5.0));
    float rayEnd = coronaRadius + rayLength * (0.45 + 0.55 * spokes);
    float rayBand = blurred_ray_band(radius, coronaRadius - 0.022,
        rayEnd, radial_blur);
    float rays = rayBand * (0.16 + 0.84 * spokes)
        * (0.28 + 0.72 * pow(facing, 2.0))
        * mix(0.35, 1.0, horizon_mask)
        * mix(shadow_floor, 1.0, shadow_mask);
    float ring = exp(-pow((radius - 0.902) / 0.014, 2.0));
    float halo = exp(-pow((radius - 0.895) / 0.052, 2.0));
    float beadRadius = 0.91 + streamer_length * 0.06;
    float beadFacing = smoothstep(0.82, 0.98, facing);
    float bead = pow(beadFacing, 8.0)
        * exp(-pow((radius - beadRadius) / (0.03 + radial_blur), 2.0));

    // Softly fade the effect at the quad edge instead of clipping its circular
    // corners, and leave a transparent center for Earth to occlude naturally.
    float quadFade = 1.0 - smoothstep(1.02, 1.22, radius);
    float innerFade = smoothstep(0.79, 0.84, radius);
    float coronaAlpha = ring * 0.36 + halo * 0.2 * mix(0.62, 1.0, horizon_mask);
    float alpha = (clamp(strength, 0.0, 1.0) * (coronaAlpha + rays * 0.48)
        + clamp(bead_strength, 0.0, 1.0) * bead * 0.55)
        * quadFade * innerFade;

    // Tiny screen-space grain plus angular/radial grain masks residual GLES2
    // gradient steps. Its amplitude stays low so the corona remains smooth.
    vec2 screen_cell = floor(SCREEN_UV * grain_scale);
    vec2 spherical_cell = floor(vec2(angle * 72.0, radius * 96.0));
    float screen_grain = hash21(screen_cell + floor(TIME * 3.0) * vec2(17.0, 31.0));
    float spherical_grain = hash21(spherical_cell + vec2(floor(TIME * 2.0), 19.0));
    float grain = mix(screen_grain, spherical_grain, 0.45) - 0.5;
    alpha *= 1.0 + grain * grain_strength * 2.0 * clamp(coronaAlpha + rays, 0.0, 1.0);

    ALBEDO = mix(vec3(1.0, 0.43, 0.15), vec3(1.0, 0.88, 0.62), clamp(0.35 + facing * 0.65, 0.0, 1.0));
    ALPHA = clamp(alpha, 0.0, 0.82);
}
