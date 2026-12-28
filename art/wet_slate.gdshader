shader_type spatial;

uniform sampler2D flags : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D mineral : repeat_enable, filter_linear_mipmap;
const vec3 SLATE = vec3(.32,.365,.39);
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world.xz;
	vec3 rock = texture(flags, p / 6.4).rgb;
	vec3 mottling = texture(mineral, p / 9.0).rgb;
	vec3 grit = texture(mineral, p / 1.9).rgb;
	float wet = smoothstep(0.49,0.61,mottling.b + 0.21*(grit.r-0.5));
	vec2 gradient = rock.rg * 2.0 - 1.0;
	float rim = abs(abs(p.x)-4.5);
	float shadow = smoothstep(0.0,1.0,8.0-max(abs(p.x),abs(p.y)));
	shadow *= smoothstep(0.72,1.15,rim) * smoothstep(1.86,2.38,length(p));
	float moss = (1.0-smoothstep(0.75,1.5,rim)) * smoothstep(0.28,0.8,grit.r);
	vec3 base = mix(SLATE, vec3(.24,.31,.16),moss);
	float contact = length(abs(p) - vec2(3.48,3.6));
	shadow *= smoothstep(.19,.62,contact);
	float grime = 1.0 - smoothstep(.4,1.05,abs(rim-.98));
	base = mix(base,vec3(.11,.155,.09),grime*smoothstep(.43,.88,mottling.r+.26*grit.g));
	ALBEDO = base * rock.b * (0.44 + 0.6*shadow) * (1.13-0.34*wet) * (0.8+0.4*mottling.r);
	// Broken reflections from the high grate in shallow pools.
	float sky = exp(-pow(abs(p.x - p.y + gradient.x*1.6)*.33,2.0));
	EMISSION = vec3(.13,.22,.26)*wet*sky*rock.b;
	EMISSION += vec3(.31,.14,.026)*wet*exp(-contact*1.25)*rock.b;
	NORMAL_MAP = vec3(rock.rg, 0.5+0.5*sqrt(max(0.0,1.0-dot(gradient,gradient))));
	NORMAL_MAP_DEPTH = .69 - .47*wet;
	ROUGHNESS = mix(.9,.26,wet);
	SPECULAR = .4;
}
