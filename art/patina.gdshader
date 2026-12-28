shader_type spatial;

uniform float metal;
uniform float finish;

void fragment() {
	// glTF vertex colours are linear. Compatibility lights in sRGB space.
	vec3 tint = COLOR.rgb;
	if (OUTPUT_IS_SRGB) {
		tint = mix(12.92 * tint, 1.055 * pow(tint, vec3(1.0 / 2.4)) - 0.055,
			step(vec3(0.0031308), tint));
	}
	ALBEDO = tint;
	METALLIC = metal;
	ROUGHNESS = finish;
}
