shader_type spatial;
// Pre-rendered corona detail with a small directional stretch for the emerging Sun.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

uniform sampler2D corona_texture : hint_albedo;
uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform vec2 flare_direction = vec2(1.0, 0.0);
uniform float streamer_length : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y * 2.0);
    float radius = length(p);
    if (radius < 0.77 || radius > 1.08) {
        discard;
    }

    vec2 radial = p / max(radius, 0.001);
    float sunward = max(dot(radial, normalize(flare_direction)), 0.0);
    float stretch = 1.0 + streamer_length * 0.16 * pow(sunward, 5.0);
    vec2 sample_uv = vec2(0.5) + p / (2.0 * stretch);
    vec4 corona = texture(corona_texture, sample_uv);
    ALBEDO = corona.rgb;
    ALPHA = corona.a * clamp(strength, 0.0, 1.0) * (0.72 + sunward * 0.28);
}
