shader_type canvas_item;

void fragment() {
	float radius = length(UV - vec2(.5));
	vec4 brass = vec4(0.94, 0.73, 0.37, 1.0);
	COLOR = mix(COLOR, brass, smoothstep(.44, .455, radius));
	COLOR.a *= 1.0 - smoothstep(.472, .49, radius);
}
