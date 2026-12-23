// Ce que la glace reflète : ciel froid, lune et lampe chaude. Partagé par tous les shaders de glace.
global uniform float chaleur_lampe; // baisse avec l'énergie
const vec3 LAMPE = vec3(-2.8499999999999996, 1.25, 0.55);
const vec3 LUNE = vec3(0.62, 0.55, -0.56);
const vec3 COULEUR_LAMPE = vec3(1.0, 0.52, 0.2);
const vec3 COULEUR_LUNE = vec3(0.45, 0.68, 1.0);

vec3 ciel(vec3 r, vec3 depuis) {
	float h = r.y * 0.5 + 0.5;
	vec3 c = mix(vec3(0.02, 0.04, 0.09), vec3(0.05, 0.12, 0.3), smoothstep(0.35, 0.8, h));
	c += vec3(0.12, 0.32, 0.5) * exp(-abs(r.y - 0.12) * 7.0) * 0.5;
	float l = max(dot(r, normalize(LUNE)), 0.0);
	c += COULEUR_LUNE * (pow(l, 9.0) * 0.55 + pow(l, 180.0) * 5.0);
	vec3 vl = normalize(LAMPE - depuis);
	float k = max(dot(r, vl), 0.0);
	c += COULEUR_LAMPE * chaleur_lampe * (pow(k, 5.0) * 0.45 + pow(k, 70.0) * 5.0);
	return c;
}

// Un peu de lumière diffuse, pour les zones givrées.
vec3 givre(vec3 n, vec3 p) {
	vec3 vl = LAMPE - p;
	float d2 = dot(vl, vl);
	float lampe = max(dot(n, normalize(vl)) * 0.7 + 0.3, 0.0) * 3.0 * chaleur_lampe / (1.0 + d2 * 0.35);
	float lune = max(dot(n, normalize(LUNE)) * 0.6 + 0.4, 0.0);
	return vec3(1.0, 0.66, 0.4) * lampe * 0.8 + COULEUR_LUNE * lune * 0.42 + vec3(0.04, 0.08, 0.16);
}
