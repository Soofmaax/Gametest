shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

void fragment() {
	vec2 p = abs(UV * 2.0 - 1.0);
	float falloff = (1.0 - smoothstep(.83,1.,p.x)) * (1.0 - smoothstep(.61,1.,p.y));
	ALBEDO = vec3(.38,.72,.83);
	ALPHA = (.21 + .12 * (1.-p.x)) * falloff;
}
