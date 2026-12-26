shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
uniform sampler2D screen : hint_screen_texture, filter_linear_mipmap;
uniform float clock;
uniform vec2 walker;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world.y = smoothstep(20.,20.5,world.x)*(1.-smoothstep(74.5,75.,world.x))*.075;
	VERTEX.y = world.y;
}

float noise(vec2 p) {
	vec3 v = fract(p.xyx * vec3(0.1031,0.1030,0.0973));
	v += dot(v,v.yzx + 33.33);
	return fract((v.x + v.y) * v.z);
}

void fragment() {
	// Miroir de chaussée dans l'espace écran. Intersection du rayon réfléchi
	// avec un plan vertical au bord du trottoir.
	vec3 dir = reflect(world - CAMERA_POSITION_WORLD, vec3(0,1,0));
	vec3 hit = world + dir * max(0.0, (-2.4 - world.z) / dir.z);
	vec4 projected = PROJECTION_MATRIX * VIEW_MATRIX * vec4(hit,1.0);
	vec2 uv = projected.xy / projected.w * 0.5 + 0.5;
	#ifndef CURRENT_RENDERER
	uv.y = 1.0 - uv.y;
	#else
	#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	uv.y = 1.0 - uv.y;
	#endif
	#endif
	vec2 p = world.xz;
	float ripple = noise(floor(p * vec2(5.,30.)) + floor(clock * 10.));
	float rough = noise(floor(p * vec2(10.,70.))) - 0.5;
	float grit = noise(floor(180.0 * p));
	uv.y += rough * 0.047 + (ripple - 0.5) * 0.02;
	uv.x += rough * 0.018;
	vec3 reflection = textureLod(screen, uv, 1.75 + rough * 2.0).rgb;
	vec3 base = vec3(.033,.073,.093) + grit * .023;
	float spec = .55 + rough * .35;
	float pool = smoothstep(20.,20.5,p.x)*(1.-smoothstep(74.5,75.,p.x));
	if (pool > 0.) {
		float crest = sin(p.y*58.+clock*2.+4.*sin(4.*p.x+clock)+rough);
		base = mix(base,vec3(.03,.16,.19) + crest*.04,pool);
		spec += pool*.17;
	}
	if (p.y > 1.2) {
		vec2 paving = fract(p / vec2(2.5, 0.38));
		spec *= smoothstep(.015,.03, min(paving.x, paving.y));
		if (p.y < 1.38 && fract(p.x/4.5) > .3) {
			base += vec3(.22,.165,.075);
		}
	}
	float radius = length(p - vec2(walker.x,.1));
	float ring = fract(clock * 2. + rough * .03);
	float wave = (1.-smoothstep(.0,.04,abs(radius-ring))) * (1.-ring) * walker.y;
	float fade = 1.0 - 0.67 * smoothstep(2.,6.,p.y);
	ALBEDO = fade * base + fade * reflection * spec + step(.989,ripple) * .068 + wave * pool * .46;
}
