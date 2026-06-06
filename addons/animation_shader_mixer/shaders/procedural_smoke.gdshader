shader_type canvas_item;
render_mode blend_mix, unshaded;

uniform vec4 smoke_color : source_color = vec4(0.45, 0.45, 0.42, 0.55);
uniform float speed : hint_range(0.0, 3.0) = 0.45;
uniform float density : hint_range(0.0, 2.0) = 0.8;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.0, 289.0))) * 12345.6789);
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
	float n = noise(vec2(uv.x * 5.0 + TIME * speed * 0.35, uv.y * 4.0 - TIME * speed));
	n += 0.5 * noise(vec2(uv.x * 11.0 - TIME * speed * 0.2, uv.y * 9.0 - TIME * speed * 1.4));
	float soft_edge = smoothstep(0.0, 0.18, uv.y) * smoothstep(1.0, 0.2, uv.y);
	float alpha = smoothstep(0.45, 1.05, n * density) * soft_edge * smoke_color.a;
	COLOR = vec4(smoke_color.rgb, alpha);
}
