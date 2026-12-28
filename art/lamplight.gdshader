shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	VERTEX.xy *= length(MODEL_MATRIX[0].xyz);
	VERTEX.z += .19;
}
void fragment() {
	float r = length(UV-.5);
	ALBEDO = vec3(1.,.51,.13);
	ALPHA = (exp(-r*9.)*.72+exp(-r*30.)) * (1.-smoothstep(.34,.5,r)) * (.96+.04*sin(TIME*9.));
}
