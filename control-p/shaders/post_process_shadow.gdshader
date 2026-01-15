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
