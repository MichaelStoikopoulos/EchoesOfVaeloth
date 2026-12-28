shader_type spatial;
uniform sampler2D mineral : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color;
varying vec3 p;
void vertex() {
	p = VERTEX * vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
}
void fragment() {
	vec3 wear = texture(mineral,p.xy*.57+p.z*vec2(.32,.43)).rgb;
	float oxide = smoothstep(.58,.88,wear.b*.65+wear.r*.35);
	ALBEDO = mix(tint,vec3(.09,.24,.21),oxide*.85) * (.44+.55*wear.r+.29*wear.g);
	ROUGHNESS = .32+.41*wear.r;
	METALLIC = .32;
	SPECULAR = .65;
}
