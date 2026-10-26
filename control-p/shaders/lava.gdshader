shader_type spatial;
render_mode shadows_disabled;
render_mode unshaded;

instance uniform float angle : hint_range(0.0, 360.0);
uniform sampler2D noise_tex : repeat_enable;
uniform vec4 dark_lava_color : source_color;
uniform vec4 light_lava_color : source_color;
uniform float speed : hint_range(0.0, 5.0);
uniform float scale : hint_range(0.1, 40.0) = 10;
uniform float sharpness : hint_range(1.0, 100.0); 
uniform float emission_intensity : hint_range(0.0, 10.0);

vec2 rotate(vec2 uv, float degs) {
	float rad = radians(degs);
	float cos_a = cos(rad);
	float sin_a = sin(rad);
	mat2 rot = mat2(vec2(cos_a, -sin_a), vec2(sin_a, cos_a));
	return rot * uv;
}

vec2 random2D(vec2 p) {
	return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453);
}

vec2 sample_noise(vec2 p) {
	vec2 uv = fract(p / 16.0); 
	return texture(noise_tex, uv).rg;
}

float voronoiIQ(vec2 _pos) {
	float _time = TIME * speed;

	vec2 dir = vec2(0.0, _time);
	_pos += rotate(dir, angle);

	vec2 p = floor(_pos);
	vec2 f = fract(_pos);
	float res = 0.0;
    
	// Clamp the sharpness to avoid extreme behavior.
	float sharp = clamp(sharpness, 1.0, 50.0);
    
	// Sum contributions from neighboring cells.
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 b = vec2(float(i), float(j));
			vec2 pnt = random2D(p + b);
			//vec2 pnt = sample_noise(p + b);
			pnt = 0.5 + 0.5 * sin(_time + TAU * pnt);
			vec2 r = vec2(b) - f + pnt;
			float d = dot(r, r);
			res += exp(-sharp * d);
		}
	}
    
	// Ensure we never take the log of zero.
	res = max(res, 1e-6);
    
	// Calculate the final value. Optionally, clamp the result.
	float result = -(1.0 / sharp) * log(res);
	return clamp(result, 0.0, 1.0);
}

void fragment() {
	vec2 uv = UV * scale;
	float voronoi_value = voronoiIQ(uv);

	vec4 final_color = mix(dark_lava_color, light_lava_color, voronoi_value);
	ALBEDO = final_color.rgb;
	EMISSION = final_color.rgb * emission_intensity;
}
