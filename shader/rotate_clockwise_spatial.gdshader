shader_type spatial;
render_mode blend_mix, unshaded, cull_disabled;

uniform float speed : hint_range(0.0, 10.0) = 1.0;
uniform sampler2D sprite_texture;

void fragment() {
	vec2 centered_uv = UV - 0.5;
	float angle = TIME * speed;
	vec2 rotated_uv;
	rotated_uv.x = centered_uv.x * cos(angle) + centered_uv.y * sin(angle);
	rotated_uv.y = -centered_uv.x * sin(angle) + centered_uv.y * cos(angle);
	rotated_uv += 0.5;

	vec4 tex = texture(sprite_texture, rotated_uv);
	ALBEDO = tex.rgb;
	ALPHA = tex.a;
}
