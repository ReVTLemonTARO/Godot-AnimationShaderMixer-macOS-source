shader_type canvas_item;
render_mode blend_mix, unshaded;

uniform sampler2D distortion_texture : repeat_enable, filter_linear;
uniform vec2 distortion_direction = vec2(0.45, -1.0);
uniform float export_phase = 0.0;
uniform float distortion_cycles : hint_range(0.0, 8.0) = 1.0;
uniform float distortion_speed : hint_range(0.0, 4.0) = 0.85;
uniform float distortion_strength : hint_range(0.0, 0.2) = 0.035;
uniform float black_cutoff : hint_range(0.0, 0.5) = 0.055;
uniform float alpha_softness : hint_range(0.001, 0.5) = 0.18;
uniform float brightness : hint_range(0.0, 6.0) = 1.8;
uniform vec4 base_color : source_color = vec4(0.898, 0.337, 0.337, 1.0);
uniform vec4 hot_color : source_color = vec4(0.937, 0.847, 0.627, 1.0);
uniform float hot_threshold : hint_range(0.0, 1.0) = 0.72;

vec2 flow_offset(float phase) {
	vec2 dir = normalize(distortion_direction);
	return dir * phase * distortion_cycles * distortion_speed;
}

void fragment() {
	float local_phase = fract(export_phase);
	float seam_blend = smoothstep(0.90, 1.0, local_phase);
	vec2 flow = flow_offset(local_phase);
	vec2 noise_a = texture(distortion_texture, UV + flow).rg * 2.0 - 1.0;
	vec2 noise_b = texture(distortion_texture, UV).rg * 2.0 - 1.0;
	vec2 noise = mix(noise_a, noise_b, seam_blend);
	vec2 warped_uv = UV + noise * distortion_strength;

	vec4 fire = texture(TEXTURE, warped_uv);
	float luminance = max(max(fire.r, fire.g), fire.b);
	float alpha = smoothstep(black_cutoff, black_cutoff + alpha_softness, luminance) * fire.a;
	float hot = smoothstep(hot_threshold, 1.0, luminance);
	vec3 threshold_color = mix(base_color.rgb, hot_color.rgb, hot);
	vec3 color = threshold_color * max(luminance, 0.16) * brightness;

	COLOR = vec4(color, alpha * base_color.a);
}
