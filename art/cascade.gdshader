shader_type spatial;
render_mode cull_disabled;
uniform sampler2D flow : repeat_enable, filter_linear_mipmap;
void vertex() {
	VERTEX.z += .27*UV.y*UV.y + .025*sin(TIME*4.+UV.x*14.);
}
void fragment() {
	vec2 uv = UV * vec2(1.7,.32);
	vec3 stream = texture(flow,uv-vec2(0.,TIME*.64)).rgb;
	float foam = smoothstep(.46,.79,stream.r + .27*UV.y);
	ALBEDO = mix(vec3(.022,.14,.13),vec3(.55,.78,.76),foam);
	EMISSION = ALBEDO*.17;
	ALPHA = (.5+.49*foam)*smoothstep(0.,.09,min(UV.x,1.-UV.x));
	ROUGHNESS = .18;
}
