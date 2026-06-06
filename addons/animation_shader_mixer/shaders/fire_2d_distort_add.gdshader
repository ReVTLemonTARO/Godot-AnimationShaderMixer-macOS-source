shader_type canvas_item;
render_mode blend_add, unshaded;

uniform sampler2D distortion_texture : repeat_enable, filter_linear;
uniform vec2 distortion_direction = vec2(0.45, -1.0);
uniform float export_phase = 0.0;
uniform float distortion_cycles : hint_range(0.0, 8.0) = 1.0;
uniform float distortion_speed : hint_range(0.0, 4.0) = 0.75;
uniform float distortion_strength : hint_range(0.0, 0.2) = 0.028;
uniform float black_cutoff : hint_range(0.0, 0.5) = 0.04;
uniform float alpha_softness : hint_range(0.001, 0.5) = 0.22;
uniform float brightness : hint_range(0.0, 8.0) = 2.4;
uniform vec4 base_color : source_color = vec4(0.898, 0.337, 0.337, 0.42);
uniform vec4 hot_color : source_color = vec4(0.937, 0.847, 0.627, 0.5);
uniform float hot_threshold : hint_range(0.0, 1.0) = 0.68;
uniform float glow_variation_amount : hint_range(0.0, 1.0) = 0.32;
uniform float glow_variation_speed : hint_range(0.0, 12.0) = 3.4;

vec2 flow_offset(float phase) {
	vec2 dir = normalize(distortion_direction);
	return dir * phase * distortion_cycles * distortion_speed;
}

float periodic_glow(float phase, float speed) {
	float local_phase = fract(phase);
	float angle = local_phase * 6.28318530718;
	float intensity = clamp(speed / 4.0, 0.25, 2.0);
	float wave_a = sin(angle);
	float wave_b = sin(angle * 2.0 + 1.7);
	return clamp(0.5 + 0.24 * intensity * wave_a + 0.12 * intensity * wave_b, 0.0, 1.0);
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
	float hot = smoothstep(hot_threshold, 1.0, luminance);
	vec4 threshold_color = mix(base_color, hot_color, hot);
	float alpha = smoothstep(black_cutoff, black_cutoff + alpha_softness, luminance) * fire.a * threshold_color.a;
	float dodge_like = luminance / max(1.0 - luminance * 0.72, 0.18);
	float glow_random = mix(1.0 - glow_variation_amount, 1.0 + glow_variation_amount, periodic_glow(export_phase, glow_variation_speed));
	vec3 color = threshold_color.rgb * dodge_like * brightness * glow_random * alpha;

	COLOR = vec4(color, alpha);
}
