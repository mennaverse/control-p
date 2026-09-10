shader_type canvas_item;

uniform float selected : hint_range(0.0, 4.0, 0.01);
uniform float percentage_start : hint_range(0.0, 1.0, 0.01);
uniform sampler2D tex : hint_screen_texture;

void fragment() {
	vec2 uv = UV;
	
	
	
	COLOR = texture(TEXTURE, uv);
}
