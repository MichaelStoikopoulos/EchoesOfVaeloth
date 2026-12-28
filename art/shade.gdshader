shader_type spatial;
render_mode unshaded, shadows_disabled;
void fragment() {
	ALBEDO = vec3(0.02, 0.025, 0.035);
	ALPHA = 0.68 * (1.0 - smoothstep(0.1, 0.50, length(UV - vec2(0.5))));
}
