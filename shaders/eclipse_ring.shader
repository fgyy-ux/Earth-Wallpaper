shader_type spatial;
// Localized diamond bead at the Sun-facing limb; the continuous glow is in
// eclipse_corona.shader so this layer cannot form a second ring.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

uniform float bead_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec2 flare_direction = vec2(1.0, 0.0);
uniform float streamer_length : hint_range(0.0, 1.0) = 0.0;
uniform float limb_radius : hint_range(0.7, 0.95) = 0.888;

void fragment() {
    vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y * 2.0);
    float radius = length(p);
    vec2 radial = p / max(radius, 0.001);
    float sun_dot = dot(radial, normalize(flare_direction));

    float bead_radius = limb_radius + 0.014 + streamer_length * 0.035;
    float radial_profile = exp(-pow((radius - bead_radius) / 0.022, 2.0));
    float angular_profile = pow(smoothstep(0.72, 0.98, max(sun_dot, 0.0)), 10.0);
    float bead = radial_profile * angular_profile * clamp(bead_strength, 0.0, 1.0);

    ALBEDO = mix(vec3(1.0, 0.64, 0.34), vec3(1.0, 0.96, 0.78), angular_profile);
    ALPHA = clamp(bead * 0.72, 0.0, 0.72);
}
