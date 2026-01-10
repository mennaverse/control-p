//shader_type canvas_item;
//
//uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;
//uniform float contrast : hint_range(0.5, 2.0) = 1.4;
//uniform float saturation : hint_range(0.0, 2.0) = 1.3;
//uniform float brightness : hint_range(-0.2, 0.2) = 0.05;
//
//uniform float posterize_steps : hint_range(2.0, 12.0) = 6.0;
//uniform float dither_strength : hint_range(0.0, 0.1) = 0.035;
//
//float rand(vec2 co) {
	//return fract(sin(dot(co, vec2(12.9898,78.233))) * 43758.5453);
//}
//
//void fragment() {
	//vec2 uv = SCREEN_UV;
	//vec3 color = texture(SCREEN_TEXTURE, uv).rgb;
//
	//// Saturation
	//float gray = dot(color, vec3(0.299, 0.587, 0.114));
	//color = mix(vec3(gray), color, saturation);
//
	//// Contrast
	//color = (color - 0.5) * contrast + 0.5;
//
	//// Posterization
	//color = floor(color * posterize_steps) / posterize_steps;
//
	//// Dithering
	//float noise = rand(FRAGCOORD.xy) * dither_strength;
	//color += noise;
//
	//// Brightness
	//color += brightness;
	//
	//// Lift
	//float lift = 0.06;
	//color += lift;
//
	//// Moderated contrast
	//color = (color - 0.5) * contrast + 0.5;
//
	//// Final clamp
	//color = clamp(color, 0.0, 1.0);
//
    //COLOR = vec4(clamp(color, 0.0, 1.0), 1.0);
//}

shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture;

uniform float chromatic_aberration = 0.003;
uniform float grain_strength = 0.05;
uniform float posterize_steps = 6.0;
uniform float time_speed = 1.5;

float random(vec2 uv) {
    return fract(sin(dot(uv, vec2(12.9898,78.233))) * 43758.5453);
}

void fragment() {
    vec2 uv = SCREEN_UV;

    float dist = distance(uv, vec2(0.5));
    vec2 shift = chromatic_aberration * dist * vec2(1.0, 0.5);

    float r = texture(screen_texture, uv + shift).r;
    float g = texture(screen_texture, uv).g;
    float b = texture(screen_texture, uv - shift).b;

    vec3 color = vec3(r, g, b);

    color = floor(color * posterize_steps) / posterize_steps;

    float noise = random(uv + TIME * time_speed);
    color += noise * grain_strength;

    COLOR = vec4(color, 1.0);
}

