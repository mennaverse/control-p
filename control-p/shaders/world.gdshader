shader_type spatial;
render_mode unshaded, cull_back, depth_draw_opaque;

uniform sampler2D albedo_texture : source_color;
uniform vec4 base_color : source_color = vec4(1.0);

uniform float posterize_steps = 6.0;
uniform float contrast = 1.4;
uniform float saturation = 1.3;
uniform float brightness = 0.05;

uniform float dither_strength = 0.04;

float rand(vec2 co){
    return fract(sin(dot(co.xy, vec2(12.9898,78.233))) * 43758.5453);
}

void fragment() {
    vec4 tex = texture(albedo_texture, UV);
    vec3 color = tex.rgb * base_color.rgb;

    // Saturation
    float gray = dot(color, vec3(0.299, 0.587, 0.114));
    color = mix(vec3(gray), color, saturation);

    // Contrast
    color = (color - 0.5) * contrast + 0.5;

    // Posterization
    color = floor(color * posterize_steps) / posterize_steps;

    // Dithering
    float noise = rand(FRAGCOORD.xy) * dither_strength;
    color += noise;

    // Brightness
    color += brightness;

    ALBEDO = clamp(color, 0.0, 1.0);
}
