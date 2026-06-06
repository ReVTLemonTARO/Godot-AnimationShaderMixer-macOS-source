shader_type canvas_item;
render_mode blend_add, unshaded;

uniform vec4 base_color : source_color = vec4(1.0, 0.22, 0.02, 1.0);
uniform vec4 hot_color : source_color = vec4(1.0, 0.92, 0.25, 1.0);
uniform float speed : hint_range(0.0, 6.0) = 1.5;
uniform float turbulence : hint_range(0.0, 2.0) = 0.8;
uniform float cutoff : hint_range(0.0, 1.0) = 0.35;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

void fragment() {
	vec2 uv = UV;
	float rise = 1.0 - uv.y;
	float n = noise(vec2(uv.x * 7.0, uv.y * 5.0 - TIME * speed));
	n += 0.5 * noise(vec2(uv.x * 14.0 + 4.0, uv.y * 10.0 - TIME * speed * 1.7));
	float flame = smoothstep(cutoff, 1.0, rise + n * turbulence - uv.y * 0.5);
	float alpha = flame * smoothstep(1.0, 0.2, uv.y) * smoothstep(0.0, 0.16, uv.y);
	COLOR = vec4(mix(base_color.rgb, hot_color.rgb, flame), alpha);
}
