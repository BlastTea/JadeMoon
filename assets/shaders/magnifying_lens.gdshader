shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;

uniform float zoom : hint_range(1.0, 5.0) = 2.5;

uniform vec2 lens_center_uv = vec2(0.5, 0.5);

void fragment() {
	// Circular lens with a soft edge.
	float distance_from_center = length(UV - vec2(0.5));

	float lens_mask = 1.0 - smoothstep(0.47, 0.50, distance_from_center);

	// Read the already-rendered scene.
	vec2 zoomed_uv = lens_center_uv + (SCREEN_UV - lens_center_uv) / zoom;

	zoomed_uv = clamp(zoomed_uv, vec2(0.0), vec2(1.0));

	vec4 scene_color = texture(screen_texture, zoomed_uv);

	COLOR = vec4(scene_color.rgb, scene_color.a * lens_mask);
}