shader_type canvas_item;

instance uniform float height_filled = 0.85;
instance uniform vec4 printer_color : source_color;

uniform sampler2D color_filled : source_color;
uniform sampler2D second_wave_color_filled : source_color;
uniform float wave_amplitude = 0.07;
uniform float speed = 2.0;
uniform float second_wave_offset = 0.2;

float get_wave(vec2 uv, float time) {
	return (1.0 - height_filled) + sin(uv.x + time * speed) * wave_amplitude;
}

void fragment() {
	vec2 uv = UV;
	float wave = get_wave(uv, TIME);
	vec4 color;
	
	if (uv.y > wave) {
		wave = get_wave(uv, TIME + second_wave_offset);
		if (uv.y > wave) {
			uv = uv.yx;
			color = texture(color_filled, uv) * printer_color;
		} else {
			uv = uv.yx;
			color = texture(second_wave_color_filled, uv) * (printer_color * 0.5);
		}
	} else {
		discard;
	}
	
	COLOR = color;
}
