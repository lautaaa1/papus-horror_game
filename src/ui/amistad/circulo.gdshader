shader_type canvas_item;

uniform vec4 borde : source_color = vec4(1.0, 0.8, 0.35, 1.0);
uniform float grosor = 0.04;

void fragment() {
	float d = distance(UV, vec2(0.5));
	if (d > 0.5) {
		discard;
	}
	if (d > 0.5 - grosor) {
		COLOR = borde;
	}
}
