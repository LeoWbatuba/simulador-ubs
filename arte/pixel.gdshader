shader_type canvas_item;
// Reduz as cores com um pontilhado ordenado, para o 3D parecer desenhado.
uniform float niveis = 20.0;
const float M[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
void fragment() {
	vec2 t = 1.0 / TEXTURE_PIXEL_SIZE;
	ivec2 p = ivec2(UV * t) % 4;
	vec3 c = texture(TEXTURE, UV).rgb;
	float d = (M[p.y * 4 + p.x] + 0.5) / 16.0 - 0.5;
	COLOR = vec4(floor(c * niveis + 0.5 + d * 0.55) / niveis, 1.0);
}
