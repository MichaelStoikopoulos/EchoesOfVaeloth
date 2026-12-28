shader_type canvas_item;
render_mode unshaded;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float corners = smoothstep(.5,1.94,dot(p,p));
	COLOR = vec4(.008,.015,.022,corners*.57);
}
