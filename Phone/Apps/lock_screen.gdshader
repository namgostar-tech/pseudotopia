shader_type canvas_item;
render_mode blend_mix;

uniform sampler2D SCREEN_TEXTURE: hint_screen_texture, filter_linear_mipmap;
uniform float SCREEN_WIDTH;
uniform float SCREEN_HEIGHT;

vec4 invert(vec4 a, vec4 b){
	vec4 invertedColor = vec4(1.0 - b.r, 1.0 - b.g, 1.0 - b.b, b.a);
    float grayscale = (invertedColor.r + invertedColor.g + invertedColor.b) / 3.0;
    return vec4(grayscale, grayscale, grayscale, b.a);
}

vec4 boxBlur(sampler2D textureSampler, vec2 uv, vec2 textureSize, float blurRadius) {
    vec4 sum = vec4(0.0);
    int count = 0;
    for (int i = -2; i <= 2; i++) {
        for (int j = -2; j <= 2; j++) {
            vec2 offset = vec2(float(i), float(j) * blurRadius);
            vec4 sampleColor = texture(textureSampler, uv + offset / textureSize);
            sum += sampleColor;
            count++;
        }
    }
    return sum / float(count);
}

void fragment() {
    vec4 baseColor = texture(TEXTURE, UV);
    vec4 blendColor = texture(SCREEN_TEXTURE, SCREEN_UV);
    vec4 blurredColor = boxBlur(SCREEN_TEXTURE, SCREEN_UV, vec2(SCREEN_WIDTH, SCREEN_HEIGHT), 0.5);
	vec4 invertedGrayscale = invert(baseColor, blurredColor);
	COLOR = invertedGrayscale;
}