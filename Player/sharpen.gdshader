shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest, repeat_disable;

// Blur Sharp
uniform float blur_sharp: hint_range(-10.0, 5.0, 0.1) = 0.0;
uniform float pixel: hint_range(1.0, 5.0, 1.0) = 1.0;

// Noise, Saturation, and Temperature Controls
uniform float noise: hint_range(0.0, 1.0, 0.01) = 0.0;
uniform float saturation: hint_range(0.0, 2.0, 0.1) = 1.0;
uniform float temperature: hint_range(0.0, 2.0, 0.1) = 1.0;

// Revised pseudo-random function using a 3D vector (screen UV + TIME) for reduced tiling.
float rand(vec3 co) {
	return fract(sin(dot(co, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
}

void fragment() {
	// Screen Coordinates
	vec2 coord = (1.0 / FRAGCOORD.xy) * SCREEN_UV;
	
	// Screen Sample
	vec3 screen = texture(screen_tex, SCREEN_UV).rgb;
	
	// Blur Sharp Samples
	vec3 N  = texture(screen_tex, SCREEN_UV + (coord * vec2(0.0, pixel))).rgb;
	vec3 S  = texture(screen_tex, SCREEN_UV + (coord * vec2(0.0, -pixel))).rgb;
	vec3 NE = texture(screen_tex, SCREEN_UV + (coord * vec2(pixel, pixel))).rgb;
	vec3 SE = texture(screen_tex, SCREEN_UV + (coord * vec2(pixel, -pixel))).rgb;
	vec3 NW = texture(screen_tex, SCREEN_UV + (coord * vec2(-pixel, pixel))).rgb;
	vec3 SW = texture(screen_tex, SCREEN_UV + (coord * vec2(-pixel, -pixel))).rgb;
	
	// Combined Samples for blur
	vec3 combine_sample = ((N + S + NE + SE + NW + SW) / 6.0) * 0.7;
	vec3 blur_screen = clamp((screen * 0.3) + combine_sample, 0.0, 1.0);
	
	// Mix between the original and blur based on the blur_sharp slider
	vec3 mix_blur_sharp = mix(screen, blur_screen, blur_sharp);
	
	// Generate noise that changes every frame by including TIME in the randomness
	float noise_val = rand(vec3(SCREEN_UV, TIME));
	// Adjust noise strength based on the slider (noise is centered around zero)
	vec3 color_with_noise = mix_blur_sharp + noise * (noise_val - 0.5);
	
	// Adjust saturation: compute grayscale and interpolate based on the saturation slider
	float grey = dot(color_with_noise, vec3(0.299, 0.587, 0.114));
	vec3 saturated_color = mix(vec3(grey), color_with_noise, saturation);
	
	// Apply cool-to-warm adjustment.
	// temperature ranges from 0.0 (cool) to 2.0 (warm), with 1.0 as neutral.
	// For red: lower temperature reduces intensity, higher temperature increases intensity.
	// For blue: lower temperature increases intensity, higher temperature decreases intensity.
	vec3 final_color = vec3(
	    saturated_color.r * mix(0.8, 1.2, temperature / 2.0),
	    saturated_color.g,
	    saturated_color.b * mix(1.2, 0.8, temperature / 2.0)
	);
	
	// Set the final fragment color
	COLOR.rgb = clamp(final_color, 0.0, 1.0);
}
