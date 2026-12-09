shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

uniform vec2 target_resolution = vec2(320.0, 240.0);
uniform float color_steps : hint_range(4.0, 64.0) = 32.0; // 32 = 15-bit PS1 RGB555

void fragment() {
	// 1. Pixelate / Downscale UV to target PS1 resolution
	vec2 pixel_uv = floor(SCREEN_UV * target_resolution) / target_resolution;
	
	// Sample the 3D viewport
	vec3 col = texture(screen_texture, pixel_uv).rgb;
	
	// 2. Quantize colors to 15-bit depth (creates clean retro color banding)
	col = floor(col * color_steps + 0.5) / color_steps;
	
	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}
