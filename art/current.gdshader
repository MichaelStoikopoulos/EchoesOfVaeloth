shader_type spatial;
render_mode unshaded;

void fragment() {
	vec2 p = UV * vec2(5.0, 40.0);
	float flow = p.y + TIME * 3.2;
	float wave = sin(flow + 2.0 * sin(p.x + flow * 0.21)) + sin(flow * 1.5 - p.x);
	float edge = smoothstep(0.35, 0.5, abs(UV.x - 0.5));
	vec3 deep = vec3(0.008, 0.075, 0.098);
	vec3 shallow = vec3(0.034, 0.25, 0.25);
	ALBEDO = mix(deep, shallow, 0.45 + wave * 0.22) + vec3(0.22, 0.43, 0.48) * smoothstep(1.65, 2.0, wave + edge * 0.45);
}
