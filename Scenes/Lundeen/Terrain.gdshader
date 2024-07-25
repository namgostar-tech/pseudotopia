shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Common uniforms
uniform float point_size : hint_range(0.1, 128.0, 0.1);
uniform float specular : hint_range(0.0, 1.0, 0.01);
uniform float metallic : hint_range(0.0, 1.0, 0.01);
uniform float normal_scale : hint_range(-16.0, 16.0);

// Red material uniforms
uniform sampler2D texture_albedo_r : source_color, filter_nearest, repeat_enable;
uniform sampler2D texture_roughness_r : hint_roughness_r, filter_nearest, repeat_enable;
uniform sampler2D texture_normal_r : hint_roughness_normal, filter_nearest, repeat_enable;
uniform sampler2D texture_detail_albedo_r : source_color, filter_nearest, repeat_enable;

// Green material uniforms
uniform sampler2D texture_albedo_g : source_color, filter_nearest, repeat_enable;
uniform sampler2D texture_roughness_g : hint_roughness_r, filter_nearest, repeat_enable;
uniform sampler2D texture_normal_g : hint_roughness_normal, filter_nearest, repeat_enable;
uniform sampler2D texture_detail_albedo_g : source_color, filter_nearest, repeat_enable;

// Blue material uniforms
uniform sampler2D texture_albedo_b : source_color, filter_nearest, repeat_enable;
uniform sampler2D texture_roughness_b : hint_roughness_r, filter_nearest, repeat_enable;
uniform sampler2D texture_normal_b : hint_roughness_normal, filter_nearest, repeat_enable;
uniform sampler2D texture_detail_albedo_b : source_color, filter_nearest, repeat_enable;

uniform sampler2D texture_detail_normal : hint_normal, filter_nearest, repeat_enable;
uniform float detail_blend_start : hint_range(0.0, 1.0, 0.01) = 0.8;
uniform float detail_blend_end : hint_range(0.0, 1.0, 0.01) = 0.95;

varying vec3 uv1_triplanar_pos;
varying vec3 uv2_triplanar_pos;
uniform float uv1_blend_sharpness : hint_range(0.0, 150.0, 0.001);
varying vec3 uv1_power_normal;
uniform float uv2_blend_sharpness : hint_range(0.0, 150.0, 0.001);
varying vec3 uv2_power_normal;
uniform vec3 uv1_scale;
uniform vec3 uv1_offset;
uniform vec3 uv2_scale;
uniform vec3 uv2_offset;

varying vec3 vertex_color;

void vertex() {
    vertex_color = COLOR.rgb;

    vec3 normal = NORMAL;

    TANGENT = vec3(0.0, 0.0, -1.0) * abs(normal.x);
    TANGENT += vec3(1.0, 0.0, 0.0) * abs(normal.y);
    TANGENT += vec3(1.0, 0.0, 0.0) * abs(normal.z);
    TANGENT = normalize(TANGENT);

    BINORMAL = vec3(0.0, 1.0, 0.0) * abs(normal.x);
    BINORMAL += vec3(0.0, 0.0, -1.0) * abs(normal.y);
    BINORMAL += vec3(0.0, 1.0, 0.0) * abs(normal.z);
    BINORMAL = normalize(BINORMAL);

    uv1_power_normal = pow(abs(NORMAL), vec3(uv1_blend_sharpness));
    uv1_triplanar_pos = VERTEX * uv1_scale + uv1_offset;
    uv1_power_normal /= dot(uv1_power_normal, vec3(1.0));
    uv1_triplanar_pos *= vec3(1.0, -1.0, 1.0);

    uv2_power_normal = pow(abs(NORMAL), vec3(uv2_blend_sharpness));
    uv2_triplanar_pos = VERTEX * uv2_scale + uv2_offset;
    uv2_power_normal /= dot(uv2_power_normal, vec3(1.0));
    uv2_triplanar_pos *= vec3(1.0, -1.0, 1.0);
}

vec4 triplanar_texture(sampler2D p_sampler, vec3 p_weights, vec3 p_triplanar_pos) {
    vec4 samp = vec4(0.0);
    samp += texture(p_sampler, p_triplanar_pos.xy) * p_weights.z;
    samp += texture(p_sampler, p_triplanar_pos.xz) * p_weights.y;
    samp += texture(p_sampler, p_triplanar_pos.zy * vec2(-1.0, 1.0)) * p_weights.x;
    return samp;
}

void fragment() {
    // Sample textures for each material
    vec4 albedo_tex_r = triplanar_texture(texture_albedo_r, uv1_power_normal, uv1_triplanar_pos);
    vec4 albedo_tex_g = triplanar_texture(texture_albedo_g, uv1_power_normal, uv1_triplanar_pos);
    vec4 albedo_tex_b = triplanar_texture(texture_albedo_b, uv1_power_normal, uv1_triplanar_pos);

    vec4 roughness_tex_r = triplanar_texture(texture_roughness_r, uv1_power_normal, uv1_triplanar_pos);
    vec4 roughness_tex_g = triplanar_texture(texture_roughness_g, uv1_power_normal, uv1_triplanar_pos);
    vec4 roughness_tex_b = triplanar_texture(texture_roughness_b, uv1_power_normal, uv1_triplanar_pos);

    vec4 normal_tex_r = triplanar_texture(texture_normal_r, uv1_power_normal, uv1_triplanar_pos);
    vec4 normal_tex_g = triplanar_texture(texture_normal_g, uv1_power_normal, uv1_triplanar_pos);
    vec4 normal_tex_b = triplanar_texture(texture_normal_b, uv1_power_normal, uv1_triplanar_pos);

    vec4 detail_tex_r = triplanar_texture(texture_detail_albedo_r, uv2_power_normal, uv2_triplanar_pos);
    vec4 detail_tex_g = triplanar_texture(texture_detail_albedo_g, uv2_power_normal, uv2_triplanar_pos);
    vec4 detail_tex_b = triplanar_texture(texture_detail_albedo_b, uv2_power_normal, uv2_triplanar_pos);

    // Normalize vertex colors to ensure they sum to 1
    vec3 blend_weights = vertex_color / (vertex_color.r + vertex_color.g + vertex_color.b);

    // Blend textures based on normalized vertex colors
    vec4 albedo_tex = albedo_tex_r * blend_weights.r + albedo_tex_g * blend_weights.g + albedo_tex_b * blend_weights.b;
    vec4 roughness_tex = roughness_tex_r * blend_weights.r + roughness_tex_g * blend_weights.g + roughness_tex_b * blend_weights.b;
    vec4 normal_tex = normal_tex_r * blend_weights.r + normal_tex_g * blend_weights.g + normal_tex_b * blend_weights.b;

    // Apply blended textures
    ALBEDO = albedo_tex.rgb;
    ROUGHNESS = roughness_tex.r;
    METALLIC = metallic;
    SPECULAR = specular;

    NORMAL_MAP = normal_tex.rgb;
    NORMAL_MAP_DEPTH = normal_scale;

    // Detail textures
    vec4 detail_norm_tex = triplanar_texture(texture_detail_normal, uv2_power_normal, uv2_triplanar_pos);

    // Smooth step function for detail texture blending
    float detail_blend_r = smoothstep(detail_blend_start, detail_blend_end, vertex_color.r);
    float detail_blend_g = smoothstep(detail_blend_start, detail_blend_end, vertex_color.g);
    float detail_blend_b = smoothstep(detail_blend_start, detail_blend_end, vertex_color.b);

    // Combine detail textures with smooth blending
    vec3 detail_albedo = mix(vec3(1.0), detail_tex_r.rgb, detail_blend_r) * blend_weights.r +
                         mix(vec3(1.0), detail_tex_g.rgb, detail_blend_g) * blend_weights.g +
                         mix(vec3(1.0), detail_tex_b.rgb, detail_blend_b) * blend_weights.b;

    // Apply detail albedo
    ALBEDO *= detail_albedo;

    // Blend normal maps
    vec3 detail_normal = mix(vec3(0.5, 0.5, 1.0), detail_norm_tex.rgb, max(max(detail_blend_r, detail_blend_g), detail_blend_b));
    NORMAL_MAP = mix(NORMAL_MAP, detail_normal, max(max(detail_blend_r, detail_blend_g), detail_blend_b));
}