shader_type spatial;
render_mode blend_mix, depth_prepass_alpha, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_texture : source_color;
uniform vec4 albedo_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float transparency : hint_range(0.0, 1.0) = 0.35;
uniform float alpha_cutoff : hint_range(0.0, 1.0) = 0.0;

uniform bool use_fresnel = false;
uniform float fresnel_power : hint_range(0.1, 8.0) = 2.0;
uniform float fresnel_alpha_boost : hint_range(0.0, 1.0) = 0.25;

uniform float roughness : hint_range(0.0, 1.0) = 0.8;
uniform float metallic : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 tex_color = texture(albedo_texture, UV);
	ALBEDO = mix(tex_color.rgb, albedo_color.rgb, 0.0);
	ROUGHNESS = roughness;
	METALLIC = metallic;

	float alpha = tex_color.a * albedo_color.a * (1.0 - transparency);

	if (use_fresnel) {
		float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
		float fresnel = pow(1.0 - ndotv, fresnel_power);
		alpha = clamp(alpha + fresnel * fresnel_alpha_boost, 0.0, 1.0);
	}

	ALPHA = alpha;

	if (alpha_cutoff > 0.0) {
		ALPHA_SCISSOR_THRESHOLD = alpha_cutoff;
	}
}
