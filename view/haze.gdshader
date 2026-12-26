shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;
uniform vec3 tint : source_color;
uniform float opacity;
uniform float spread;

void fragment() {
	vec2 uv = UV * 2.0 - 1.0;
	float intensity = pow(max(1.0 - length(uv), 0.0), 2.8);
	if (spread < 1.0) {
		float side = abs(uv.x) / mix(spread, 1.0, UV.y);
		intensity = (1.0 - smoothstep(0.65, 1.0, side)) * (1.0 - smoothstep(0.0,1.0,UV.y));
	}
	ALBEDO = tint;
	ALPHA = opacity * intensity;
}
