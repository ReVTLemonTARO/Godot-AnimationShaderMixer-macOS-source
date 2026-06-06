shader_type canvas_item;
render_mode blend_add, unshaded;

uniform vec4 glow_color : source_color = vec4(1.0, 0.72, 0.22, 1.0);
uniform float intensity : hint_range(0.0, 4.0) = 1.5;

void fragment() {
	vec4 src = texture(TEXTURE, UV);
	COLOR = vec4(glow_color.rgb * src.a * intensity, src.a * glow_color.a);
}
