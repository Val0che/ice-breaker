shader_type sky;
// Nuit claire : dégradé bleu, étoiles, halo de lune et un voile d'aurore.

uniform vec3 lune = vec3(0.62, 0.55, -0.56);

float hasard(vec3 p) { return fract(sin(dot(p, vec3(12.99, 78.23, 37.72))) * 43758.55); }

void sky() {
	vec3 d = EYEDIR;
	float h = clamp(d.y, 0.0, 1.0);
	vec3 c = mix(vec3(0.05, 0.1, 0.17), vec3(0.008, 0.018, 0.05), pow(h, 0.45));
	float onde = sin(d.x * 5.0 + sin(d.x * 9.0 + 1.0) * 0.6) * 0.06;
	float voile = exp(-pow((d.y - 0.13 - onde * 0.6) * 11.0, 2.0)) * (0.5 + 0.5 * sin(d.x * 26.0 + sin(d.x * 11.0) * 3.0));
	c += vec3(0.02, 0.13, 0.12) * voile * 1.6;
	float l = max(dot(normalize(d), normalize(lune)), 0.0);
	c += vec3(0.35, 0.5, 0.8) * (pow(l, 14.0) * 0.16 + smoothstep(0.9988, 0.9993, l) * 2.0);
	if (!AT_CUBEMAP_PASS) {
		vec3 g = floor(d * 170.0);
		float s = hasard(g);
		float rond = smoothstep(0.45, 0.05, length(fract(d * 170.0) - 0.5));
		c += vec3(0.8, 0.9, 1.0) * step(0.995, s) * rond * smoothstep(0.0, 0.06, d.y) * (s - 0.995) * 200.0;
	}
	COLOR = c;
}
