shader_type canvas_item;

instance uniform float health : hint_range(0.0, 1.0) = 1.0;
instance uniform vec4 color : source_color = vec4(1.0, 0.1, 0.1, 1.0);
uniform float cut_angle : hint_range(-1.0, 1.0) = 0.3;

void fragment() {
	vec2 uv = UV;
	
	float diagonal_cut = health + (uv.y - 0.5) * cut_angle;
	
	if (uv.x > diagonal_cut) {
		discard;
	}
	
	if (uv.y < 0.0 || uv.y > 1.0) {
		discard;
	}
	
	float glow = smoothstep(health, health - 0.05, uv.x);
	
	COLOR = color + vec4(glow * 0.06); // * edge;
}
