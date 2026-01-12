shader_type canvas_item;

uniform float tilt_x = 0.2;
uniform float tilt_y = 0.1;
uniform float depth = 0.3;

void fragment() {
	vec2 uv = UV;
	
	vec2 centered = uv - 0.5;
	centered += vec2(
		centered.y * tilt_x,
		centered.x * tilt_y
	) * depth;
	
	uv = centered + 0.5;
	
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
		discard;
	}
	
	COLOR = texture(TEXTURE, uv);
}
