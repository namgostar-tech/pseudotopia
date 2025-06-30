shader_type spatial;

render_mode unshaded, blend_mix, depth_draw_opaque;

uniform sampler2D albedo_texture : filter_nearest;

void fragment() {
    vec4 tex = texture(albedo_texture, UV);
    ALBEDO = tex.rgb;
    ALPHA = tex.a * COLOR.a;
}