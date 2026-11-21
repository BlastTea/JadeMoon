shader_type canvas_item;

void fragment() {
	vec4 left_color = vec4(0.0, 0.0, 0.0, 0.75);
	vec4 middle_color = vec4(0.2, 0.2, 0.2, 0.5);
	vec4 right_color = vec4(0.4, 0.4, 0.4, 0.0);

	float x = UV.x;

	if (x < 0.8) {
		COLOR = mix(left_color, middle_color, x / 0.8);
	} else {
		COLOR = mix(middle_color, right_color, (x - 0.8) / 0.2);
	}
}