shader_type canvas_item;

uniform float speed : hint_range(1.0, 10.0) = 4.0;
uniform float intensity : hint_range(0.0, 1.0) = 0.35;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float pulse = (sin(TIME * speed) + 1.0) * 0.5;
	COLOR = vec4(tex.rgb + vec3(pulse * intensity), tex.a);
}