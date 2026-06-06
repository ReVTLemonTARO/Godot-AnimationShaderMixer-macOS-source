shader_type canvas_item;
render_mode blend_mix, unshaded;

uniform float loop_phase : hint_range(0.0, 1.0) = 0.0;
uniform float grayscale_mix : hint_range(0.0, 1.0) = 1.0;
uniform float brightness : hint_range(0.0, 2.0) = 1.0;
uniform float contrast : hint_range(0.0, 2.0) = 1.05;
uniform float noise_amount : hint_range(0.0, 0.5) = 0.055;
uniform float grain_scale : hint_range(8.0, 800.0) = 260.0;
uniform float scanline_amount : hint_range(0.0, 0.5) = 0.025;
uniform float scanline_density : hint_range(1.0, 500.0) = 150.0;
uniform float horizontal_jitter : hint_range(0.0, 0.05) = 0.0025;
uniform float jitter_bands : hint_range(1.0, 300.0) = 90.0;
uniform float noise_cycles : hint_range(1.0, 30.0) = 6.0;
uniform float flicker_amount : hint_range(0.0, 1.0) = 0.12;
uniform float flicker_cycles : hint_range(1.0, 30.0) = 4.0;
uniform float noise_pulse_amount : hint_range(0.0, 1.0) = 0.22;
uniform float noise_pulse_cycles : hint_range(1.0, 30.0) = 3.0;

const float TWO_PI = 6.28318530718;

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float loop_noise(vec2 cell, float phase) {
	float seed = hash21(cell);
	float primary = sin(phase * TWO_PI + seed * TWO_PI);
	float secondary = sin(phase * TWO_PI * 2.0 + seed * 17.31);
	return primary * 0.72 + secondary * 0.28;
}

void fragment() {
	float phase = fract(loop_phase);
	float noise_phase = fract(phase * noise_cycles);
	float band = floor(UV.y * jitter_bands);
	float band_noise = loop_noise(vec2(band, band * 0.37), noise_phase);
	vec2 sample_uv = UV;
	sample_uv.x = clamp(sample_uv.x + band_noise * horizontal_jitter, 0.0, 1.0);

	vec4 source = texture(TEXTURE, sample_uv);
	float luminance = dot(source.rgb, vec3(0.299, 0.587, 0.114));
	vec3 grayscale = vec3(luminance);
	vec3 color = mix(source.rgb, grayscale, grayscale_mix);

	vec2 grain_cell = floor(UV * grain_scale);
	float grain = loop_noise(grain_cell, noise_phase);
	float pulse_wave = sin(phase * TWO_PI * noise_pulse_cycles);
	float pulse = mix(1.0, 0.5 + 0.5 * pulse_wave, noise_pulse_amount);
	float scanline = sin(UV.y * scanline_density * TWO_PI + noise_phase * TWO_PI) * scanline_amount;
	color += vec3(grain * noise_amount * pulse + scanline);
	color = (color - 0.5) * contrast + 0.5;

	float flicker_a = sin(phase * TWO_PI * flicker_cycles);
	float flicker_b = sin(phase * TWO_PI * flicker_cycles * 2.0 + 1.73);
	float flicker = 1.0 + (flicker_a * 0.7 + flicker_b * 0.3) * flicker_amount;
	color *= brightness * flicker;

	COLOR = vec4(clamp(color, vec3(0.0), vec3(1.0)), source.a);
}
