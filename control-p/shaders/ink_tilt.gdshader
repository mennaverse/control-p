shader_type canvas_item;

instance uniform float height_filled = 0.85;

uniform sampler2D color_filled : source_color;
uniform sampler2D second_wave_color_filled : source_color;
uniform float wave_amplitude = 0.07;
uniform float speed = 2.0;
uniform float second_wave_offset = 0.2;

void fragment() {
	vec2 uv = UV;
	float wave = (1.0 - height_filled) + sin(uv.x + TIME * speed) * wave_amplitude;
	vec4 color;
	
	if (uv.y > wave) {
		wave = (1.0 - height_filled)
			+ sin(uv.x + (TIME + second_wave_offset) * speed)
			* (wave_amplitude * 0.5);
		if (uv.y > wave) {
			uv = uv.yx;
			color = texture(color_filled, uv);
		} else {
			uv = uv.yx;
			color = texture(second_wave_color_filled, uv);
		}
	} else {
		discard;
	}
	
	COLOR = color;
}
