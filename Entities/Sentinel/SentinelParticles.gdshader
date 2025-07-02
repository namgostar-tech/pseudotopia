shader_type spatial;

render_mode unshaded, blend_mix, depth_draw_opaque;

uniform sampler2D albedo_texture : filter_nearest;
uniform float distance_fade = 1.0;

void fragment() {
    vec4 tex = texture(albedo_texture, UV);
    
    float fade_start = 1.0;
    float fade_end = 3.5;
    
    // Compute fade factor: 1.0 near, 0.0 far
    float fade = clamp(1.0 - ((distance_fade - fade_start) / (fade_end - fade_start)), 0.0, 1.0);

    ALBEDO = tex.rgb;
    ALPHA = tex.a * COLOR.a * fade;
}