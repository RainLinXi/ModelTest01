shader_type canvas_item;

uniform float speed : hint_range(0.0, 10.0) = 1.0;

void fragment() {
	// 将 UV 原点移到中心
	vec2 centered_uv = UV - 0.5;
	
	// 顺时针旋转角度（随时间增加）
	float angle = TIME * speed;
	
	// 顺时针旋转矩阵
	vec2 rotated_uv;
	rotated_uv.x = centered_uv.x * cos(angle) + centered_uv.y * sin(angle);
	rotated_uv.y = -centered_uv.x * sin(angle) + centered_uv.y * cos(angle);
	
	// 移回原位置
	rotated_uv += 0.5;
	
	// 采样纹理
	COLOR = texture(TEXTURE, rotated_uv);
}