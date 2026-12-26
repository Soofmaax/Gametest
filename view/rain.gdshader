shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;
uniform float clock;

void vertex() {
	vec3 v = MODEL_MATRIX[3].xyz;
	v.x = mod(v.x - clock * 3.8 - CAMERA_POSITION_WORLD.x,36.) - 18. + CAMERA_POSITION_WORLD.x;
	v.y = mod(v.y - clock * 17.,18.) - 4.;
	v.x += VERTEX.y * MODEL_MATRIX[1].y * .2235;
	VERTEX += inverse(mat3(MODEL_MATRIX)) * (v - MODEL_MATRIX[3].xyz);
	if (v.y < 0.0 || (v.x > 20.0 && v.x < 75.0 && v.z < 1.0 && v.y < 4.0)) {
		VERTEX.z -= 120.0;
	}
}

void fragment() {
	ALBEDO = vec3(.56,.82,.94);
	ALPHA = .14 * (1.-UV.y);
}
