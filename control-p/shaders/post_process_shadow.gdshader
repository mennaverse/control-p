shader_type canvas_item;

uniform float shadow_lift : hint_range(0.0, 0.5) = 0.15;
uniform float contrast : hint_range(0.5, 2.0) = 1.1;
uniform float light_steps : hint_range(1.0, 8.0) = 0.0;
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;

void fragment() {
    vec4 color = texture(SCREEN_TEXTURE, SCREEN_UV);

    color.rgb = max(color.rgb, vec3(shadow_lift));

    color.rgb = ((color.rgb - 0.5) * contrast) + 0.5;

    if (light_steps > 1.0) {
        color.rgb = floor(color.rgb * light_steps) / light_steps;
    }

    COLOR = color;
}
