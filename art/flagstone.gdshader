shader_type spatial;
uniform sampler2D flags : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform sampler2D layers : repeat_enable, filter_linear_mipmap;
uniform sampler2D detail : repeat_enable, filter_linear_mipmap;
uniform float seal_radius = 3.15;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}

void fragment() {
	vec2 p = world.xz;
	vec3 f = texture(flags,p / 7.6).rgb;
	vec3 m = texture(grain,p / 6.).rgb;
	vec3 stone = texture(layers,p / 2.8).rgb;
	float edge = 8. - max(abs(p.x),abs(p.y));
	float radius = length(p);
	float angle = atan(p.y,p.x);
	float moss = (1.-smoothstep(.15,2.4,edge))*smoothstep(.32,.68,m.r+.15*stone.r);
	float wet = smoothstep(.44,.67,m.b+.22*(stone.r-.5)+.22*moss);
	vec3 slate = mix(vec3(.135,.146,.15), vec3(.083,.092,.068),moss);
	float grain_value = .38 + .79*stone.g + .3*m.r;
	float darken = .35+.65*smoothstep(0.,2.,edge);
	vec3 base = slate * grain_value * (f.b*1.47) * darken * (1.-.52*wet);
	// A broken inlaid seal follows the joints in the paving.
	float d = abs(radius-seal_radius);
	float segment = abs(fract(angle*3.81972+.5)-.5);
	float stamp = min(abs(d-.175)-.014,max(d-.066,.041-segment));
	float lozenge = d + abs(fract(angle*1.27324+.5)-.5)*2.65-.135;
	float brass = (1.-smoothstep(-.006,.008,min(stamp,lozenge)))*smoothstep(.18,.54,f.b);
	vec3 inlay = vec3(.42,.246,.075)*grain_value*smoothstep(.13,.78,m.g+.2);
	ALBEDO = mix(base,inlay,brass);
	if (OUTPUT_IS_SRGB) {ALBEDO = pow(ALBEDO,vec3(.47));}
	vec2 norm = f.rg*2.-1.+(texture(detail,p*.36).rg-.5)*.51;
	NORMAL_MAP = vec3(norm*.5+.5,1.);
	NORMAL_MAP_DEPTH = .73-.37*wet;
	ROUGHNESS = mix(.84,.24,wet) - brass*.1;
	METALLIC = brass*.61;
	SPECULAR = .54;
	AO = min(1.,f.b*2.15);
}
