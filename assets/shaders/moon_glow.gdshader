shader_type canvas_item;

uniform vec2 glow_center = vec2(0.68, 0.20);
uniform vec2 glow_radius = vec2(0.18, 0.31);

uniform vec4 glow_color : source_color = vec4(0.68, 0.95, 0.83, 0.38);

uniform float strength : hint_range(0.0, 2.0) = 1.0;

void fragment() {
	vec2 offset = (UV - glow_center) / glow_radius;

	float distance_to_center = length(offset);

	float glow = pow(
		clamp(1.0 - distance_to_center, 0.0, 1.0),
		2.0
	);

	COLOR = vec4(
		glow_color.rgb,
		glow_color.a * glow * strength
	);
}