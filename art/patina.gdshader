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
	ALBEDO = tint * variation;
	EMISSION = vec3(.12,.17,.19) * rim * forged * polish;
	METALLIC = metal;
	ROUGHNESS = clamp(finish + forged * (.25 - .38*polish),.2,1.);
}
