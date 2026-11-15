shader_type canvas_item;

uniform vec4 dark_color : source_color;
uniform float height : hint_range(0.0, 1.0, 0.01);

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec2 uv = UV;
	if (uv.y < height) {
		vec4 color = COLOR;
		COLOR = mix(dark_color, color, 0.5);
	}
}
