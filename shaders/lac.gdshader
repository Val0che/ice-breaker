shader_type spatial;
// Le lac gelé : glace sombre, veines claires, neige soufflée et lueur sous les blocs.

uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
uniform sampler2D fissures : repeat_enable, filter_linear_mipmap;
uniform vec4 blocs[12]; // x, z, rayon, présence
uniform vec4 marques[12]; // coups par terre : x, z, force, hasard
varying vec3 monde; // la place sur la banquise : le dessin bouge avec elle

void vertex() { monde = VERTEX; }

// Une fissure est la frontière entre deux plaques de glace.
float veine(vec2 p) {
	return smoothstep(0.035, 0.0, texture(fissures, p).r);
}

// L'éclat laissé par le piolet : un point blanc et des fentes en étoile.
float etoile(vec2 q, float hasard) {
	float d = length(q);
	float a = atan(q.y, q.x) / 6.2832 + hasard;
	float branche = mod(floor(a * 9.0), 9.0);
	float alea = fract(sin((branche + hasard * 40.0) * 12.99) * 437.5);
	float cote = abs(fract(a * 9.0) - 0.3 - 0.4 * alea) * d * 0.9;
	cote += (sin(d * 45.0 + alea * 30.0) * 0.004);
	float portee = 0.1 + 0.36 * alea * alea;
	return max(smoothstep(0.1, 0.03, d) * 0.8, smoothstep(0.014, 0.003, cote) * smoothstep(portee, portee * 0.4, d));
}

void fragment() {
	vec2 p = monde.xz;
	float grand = texture(bruit, p * 0.05).r;
	float moyen = texture(bruit, p * 0.13 + 0.3).r;
	// Glace sombre et lisse, avec de grandes fissures claires et des bulles d'air voilées.
	vec2 tordu = p + (vec2(grand, moyen) - 0.5) * 0.9;
	float v = (veine(tordu * 0.05 + 0.2) * 0.8 + veine(tordu * 0.11 + 0.6) * 0.3) * smoothstep(0.3, 0.65, moyen);
	vec3 glace = mix(vec3(0.03, 0.085, 0.15), vec3(0.07, 0.19, 0.29), smoothstep(0.3, 0.7, grand));
	glace += smoothstep(0.5, 0.8, moyen) * vec3(0.02, 0.05, 0.07) + v * vec3(0.12, 0.24, 0.32);
	float marque = 0.0;
	for (int i = 0; i < 12; i++) {
		if (marques[i].z <= 0.0) { continue; }
		vec2 q = p - marques[i].xy;
		if (dot(q, q) < 0.3) { marque = max(marque, etoile(q, marques[i].w) * smoothstep(0.0, 0.4, marques[i].z)); }
	}
	glace = mix(glace, vec3(0.36, 0.54, 0.66), marque * 0.8);
	// Un voile de neige soufflée, surtout vers les bords du lac.
	float bord = length(p / vec2(5.9, 3.9));
	float fin = texture(bruit, p * 0.5).r;
	float neige = smoothstep(0.98, 1.1, bord + (moyen - 0.5) * 0.35 + (fin - 0.5) * 0.12);
	// Ombre douce, anneau de givre au pied et lumière bleue qui traverse chaque bloc.
	float ombre = 1.0;
	float pied = 0.0;
	float caustique = 0.0;
	for (int i = 0; i < 12; i++) {
		float r = blocs[i].z;
		if (blocs[i].w <= 0.0) { continue; }
		vec2 q = p - blocs[i].xy;
		float d = length(q) / r + (moyen - 0.5) * 0.25;
		ombre *= mix(1.0, smoothstep(0.8, 1.7, d), blocs[i].w * 0.75);
		pied = max(pied, smoothstep(1.45, 1.05, d) * blocs[i].w * blocs[i].w);
		q = (q - vec2(1.3, 0.35) * r) * vec2(0.9, 1.2);
		caustique += exp(-dot(q, q) / (r * r)) * blocs[i].w * r;
	}
	ALBEDO = mix(glace * mix(0.3, 1.0, ombre), vec3(0.5, 0.58, 0.7), max(neige * 0.85, pied * 0.3));
	ROUGHNESS = mix(0.42, 0.9, max(neige, pied));
	SPECULAR = 0.45;
	EMISSION = vec3(0.1, 0.3, 0.46) * caustique * (0.25 + 0.5 * v);
	vec2 e = vec2(0.04, 0.0);
	float h = texture(bruit, p * 0.18 + 0.3).r;
	vec3 n = normalize(vec3(h - texture(bruit, (p + e.xy) * 0.18 + 0.3).r, 1.6, h - texture(bruit, (p + e.yx) * 0.18 + 0.3).r));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
