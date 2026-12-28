shader_type spatial;
render_mode unshaded;
uniform sampler2D mineral : repeat_enable, filter_linear_mipmap;
uniform bool cistern;
void fragment() {
	vec2 p = UV * (cistern ? vec2(26.) : vec2(1.0,7.0));
	vec3 waves = texture(mineral,p - vec2(.01,.24)*TIME).rgb;
	vec3 swirl = texture(mineral,p*vec2(.55,1.8) + .11*waves.rb + vec2(.012,-.24)*TIME).rgb;
	float bank = smoothstep(.34,.52,abs(UV.x-.5));
	float fall = 1.0-smoothstep(.04,.18,UV.y);
	float froth = smoothstep(.62,.95,waves.r*.52+swirl.r*.48+bank*.21+fall*.18);
	vec3 jade = mix(vec3(.015,.096,.105),vec3(.09,.40,.36),waves.b*.52+swirl.r*.48);
	float glint = smoothstep(.66,.93,swirl.r+.12*waves.g);
	ALBEDO = (jade + vec3(.34,.5,.5)*(froth+glint))*(1.0-.52*bank);
	if (!OUTPUT_IS_SRGB) {
		ALBEDO = pow(ALBEDO,vec3(2.0));
	}
	if (cistern) {
		ALBEDO *= OUTPUT_IS_SRGB ? .26 : .055;
	}
}
