shader_type canvas_item;

uniform float depth = 6.0;
uniform vec2 light_dir = vec2(-1.0, -1.0);
uniform vec4 color : source_color = vec4(1.0);

void fragment() {
	vec2 uv = UV;
	
	vec2 offset = normalize(light_dir) * depth * 0.002;
	
	float alpha = texture(TEXTURE, uv).a;
	float alpha_back = texture(TEXTURE, uv + offset).a;
	
	if (alpha < 0.1 && alpha_back > 0.1) {
		COLOR = color * 0.6;
		COLOR.a = alpha_back;
	} else {
		COLOR = color;
		COLOR.a = alpha;
	}
}