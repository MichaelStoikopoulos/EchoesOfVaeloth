shader_type spatial;

uniform float metal;
uniform float finish;

uniform sampler2D mineral : repeat_enable, filter_linear_mipmap;
uniform sampler2D scratches : repeat_enable, filter_linear_mipmap;
varying vec3 local;
void vertex() {
	local = VERTEX;
}

void fragment() {
	// glTF vertex colours are linear. Compatibility lights in sRGB space.
	vec3 tint = COLOR.rgb;
	if (OUTPUT_IS_SRGB) {
		tint = mix(12.92 * tint, 1.055 * pow(tint, vec3(1.0 / 2.4)) - 0.055,
			step(vec3(0.0031308), tint));
	}
	// Anchor tarnish to each rigid piece so it follows the animated joints.
	vec2 uv = (local.xy + local.z * vec2(.63,-.71)) * 1.8;
	vec3 wear = texture(mineral,uv).rgb;
	float polish = smoothstep(.34,.8,wear.r);
	float rim = pow(1.0-max(0.0,dot(NORMAL,VIEW)),3.);
	float forged = smoothstep(.1,.45,metal);
	float variation = mix(.91 + .14*wear.g,.64 + .32*polish + .19*wear.g,forged);
	float scars = texture(scratches,uv*.43).r;
	variation *= mix(1.0, .56 + .61*scars, forged);
	// Break up large cloth panels and soften glints along beaten plate.
	vec3 fibre = texture(mineral,uv*vec2(2.4,.74)).rgb;
	float warp = smoothstep(.06,.68,fibre.g + .22*fibre.r);
	variation *= mix(.64+.36*warp,.73+.38*wear.r,forged);
	ALBEDO = tint * variation;
	SPECULAR = mix(.29,.44,forged);
	EMISSION = vec3(.12,.17,.19) * rim * forged * polish;
	if (COLOR.r > .95 && COLOR.g < .06 && COLOR.b < .02) {
		EMISSION = vec3(3.2,.11,.016);
	}
	METALLIC = metal;
	ROUGHNESS = clamp(finish + forged * (.32 - .31*polish),.37,1.);
}
