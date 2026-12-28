shader_type spatial;
uniform sampler2D stone : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D relief : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D cavity : repeat_enable, filter_linear_mipmap;
uniform sampler2D grit : repeat_enable, filter_linear_mipmap;
uniform sampler2D rock : repeat_enable, filter_linear_mipmap;
uniform bool wall;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}

void fragment() {
	vec2 p = wall ? vec2(world.x+world.z,-world.y)/vec2(4.,4.) : world.xz/vec2(3.2,2.1);
	vec3 grain = texture(grit, p*.46).rgb;
	vec3 blocks = texture(stone,p).rgb * (.46 + .74*texture(rock,p*.75).r);
	float ao = texture(cavity,p).r;
	float channel = abs(abs(world.x)-4.5);
	float damp = wall ? 1.-smoothstep(.2,2.2,world.y) : 1.-smoothstep(.9,2.,channel);
	float patina = smoothstep(.49,.74,grain.r*.52+grain.b*.48+damp*.17);
	vec3 slate = mix(blocks,vec3(dot(blocks,vec3(.3,.55,.15))),.66);
	ALBEDO = (wall ? .84 : .67) * slate * mix(vec3(.64,.73,.77),vec3(.25,.36,.19),patina) * (.41+.67*ao);
	ROUGHNESS = mix(.62,.16,smoothstep(.35,.68,grain.b+.27*damp));
	NORMAL_MAP = texture(relief,p).rgb;
	NORMAL_MAP_DEPTH = .92;
	AO = ao;
	SPECULAR = .54;
}
