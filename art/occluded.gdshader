shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;

void fragment() {
	float depth = texture(scene_depth, SCREEN_UV).r;
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
		depth = depth * 2.0 - 1.0;
	#endif
	vec4 surface = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	// Compare in view-space metres to ignore self-occlusion from armour and gear.
	if (surface.z / surface.w - VERTEX.z < 1.25) {
		discard;
	}
	ALBEDO = vec3(0.82, 0.59, 0.29);
	ALPHA = 0.32;
}
