shader_type spatial;

render_mode unshaded, blend_add, depth_draw_always;

void fragment() {
    vec4 tex = texture(TEXTURE, UV);
    ALBEDO = tex.rgb;
    ALPHA = tex.a;
}
