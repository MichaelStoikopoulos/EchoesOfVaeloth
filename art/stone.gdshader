shader_type spatial;

uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform vec3 slate : source_color;
uniform bool block = true;
varying vec3 world;
varying vec3 object_normal;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	object_normal = abs(NORMAL);
}

void fragment() {
	vec2 plane = world.xz;
	if (object_normal.y < max(object_normal.x, object_normal.z)) {
		plane = vec2(world.x + world.z, world.y);
	}
	float pools = texture(grain, plane * 0.105).r;
	float chips = texture(grain, plane * 0.77).r;
	float grit = texture(grain, plane * 2.7).r;
	vec2 edge = min(UV, 1.0 - UV);
	float margin = min(edge.x, edge.y) + (chips - 0.5) * 0.038;
	float lip = 1.0 - smoothstep(0.0, 0.035, margin);
	float wear = block ? lip * (UV.x + UV.y < 1.0 ? 0.17 : -0.27) : 0.0;
	ALBEDO = slate * (0.51 + 0.21 * pools + 0.15 * chips + 0.12 * grit + wear);
	ROUGHNESS = 0.52 + 0.38 * chips;
	SPECULAR = 0.19;
}
