shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

// Pas de copie du tampon écran ni de pyramide de reflets. L'eau du quai,
// les pavés et le marquage restent visibles, même pendant la nuit sèche.
uniform float clock;
uniform bool rainy = true;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y = smoothstep(20.,20.5,world.x)*(1.-smoothstep(74.5,75.,world.x))*.075;
}

void fragment() {
	vec2 p = world.xz;
	vec3 ground = rainy ? vec3(.068,.115,.145) : vec3(.119,.138,.158);
	if (p.x > 20. && p.x < 75.) {
		float crest = sin(p.y*44.+clock*2.+3.*sin(4.*p.x+clock));
		ground = vec3(.03,.16,.19) + crest*.04;
	} else if ((p.x > 79. && p.x < 94.) || (p.x > 109. && p.x < 137.) ||
		(p.x > 214. && p.x < 242.)) {
		vec2 stones = p * vec2(2.56, 4.12);
		stones.x += .5 * mod(floor(stones.y),2.);
		vec2 edge = abs(fract(stones)-.5);
		ground = ground*1.6*(1.-.65*smoothstep(.417,.495,max(edge.x,edge.y)));
	} else if (p.y > 1.2 && p.y < 1.38 && fract(p.x/4.5) > .3) {
		ground += vec3(.22,.165,.075);
	}
	ALBEDO = ground * (1.-.48*smoothstep(2.,6.,p.y));
}
