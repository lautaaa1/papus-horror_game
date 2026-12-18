shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
uniform float pixel_size : hint_range(1.0, 8.0) = 2.0;
uniform float chroma_offset : hint_range(0.0, 0.01) = 0.002;
uniform float saturation : hint_range(0.0, 1.0) = 0.75;
uniform float scanline_count : hint_range(100.0, 1000.0) = 360.0;
uniform float scanline_intensity : hint_range(0.0, 1.0) = 0.15;
uniform float noise_intensity : hint_range(0.0, 0.5) = 0.06;
uniform float jitter_amount : hint_range(0.0, 0.01) = 0.0008;
uniform float jitter_rate : hint_range(1.0, 60.0) = 24.0;
uniform float tracking_speed : hint_range(0.0, 1.0) = 0.08;
uniform float tracking_height : hint_range(0.0, 0.2) = 0.04;
uniform float tracking_distortion : hint_range(0.0, 0.02) = 0.006;
uniform float vignette_intensity : hint_range(0.0, 1.0) = 0.4;

const vec3 LUMA = vec3(0.299, 0.587, 0.114);

float random(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 block = SCREEN_PIXEL_SIZE * pixel_size;
	vec2 uv = (floor(SCREEN_UV / block) + 0.5) * block;

	float frame = floor(TIME * jitter_rate);
	float line = floor(uv.y * scanline_count);
	float jitter = (random(vec2(line, frame)) - 0.5) * jitter_amount;

	float band_y = 1.0 - fract(TIME * tracking_speed);
	float band = 1.0 - smoothstep(0.0, tracking_height, abs(uv.y - band_y));
	uv.x += jitter + band * tracking_distortion;

	vec3 col = vec3(
		texture(screen_texture, uv + vec2(chroma_offset, 0.0)).r,
		texture(screen_texture, uv).g,
		texture(screen_texture, uv - vec2(chroma_offset, 0.0)).b
	);

	col = mix(vec3(dot(col, LUMA)), col, saturation);
	col *= 1.0 - scanline_intensity * step(0.5, fract(SCREEN_UV.y * scanline_count));

	float grain = random(SCREEN_UV + vec2(frame * 0.013, 0.0)) - 0.5;
	col += grain * noise_intensity * (1.0 + band * 3.0);

	vec2 to_center = SCREEN_UV - 0.5;
	col *= 1.0 - vignette_intensity * dot(to_center, to_center) * 2.0;

	COLOR = vec4(col, 1.0);
}
