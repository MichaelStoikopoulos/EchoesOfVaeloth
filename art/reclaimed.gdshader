shader_type spatial;
uniform sampler2D mineral : repeat_enable, filter_linear_mipmap;
uniform sampler2D strata : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color;
uniform bool timber;
varying vec3 world;
varying vec3 pos;
varying vec3 normal;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	normal = abs((MODEL_NORMAL_MATRIX*NORMAL));
	pos = VERTEX * vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
}

void fragment() {
	vec2 plane = normal.y>.7 ? world.xz : vec2(world.x+world.z,world.y);
	vec3 grain = texture(mineral,plane*.46).rgb;
	vec3 cut = texture(strata,plane*.84+grain.r*.02).rgb;
	if (timber) {
		vec2 uv = normal.y>.7 ? pos.xz : vec2(pos.y,pos.x+pos.z);
		float rings = texture(mineral,uv*vec2(.13,2.1)+grain.r*.03).r;
		ALBEDO = tint * (.19+.95*rings+.35*grain.g);
		ROUGHNESS = .81-.4*grain.b;
	} else {
		float algae = smoothstep(.44,.77,grain.r+.32*grain.b)*(1.-smoothstep(.0,1.4,world.y));
		ALBEDO = mix(tint,vec3(.039,.051,.021),algae) * (.13+cut.g*.68+grain.r*.54);
		ROUGHNESS = .42+.5*grain.b;
	}
	SPECULAR = .32;
}
