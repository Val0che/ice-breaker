shader_type spatial;
// Le lac gelé : glace sombre, veines claires, neige soufflée et lueur sous le bloc.

uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
varying vec3 monde;

void vertex() { monde = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

float veine(vec2 p) {
	float a = texture(bruit, p).r;
	return smoothstep(0.018, 0.0, abs(a - 0.5));
}

void fragment() {
	vec2 p = monde.xz;
	float grand = texture(bruit, p * 0.07).r;
	float fin = texture(bruit, p * 0.25 + 0.3).r;
	float neige = smoothstep(0.54, 0.74, grand * 0.8 + fin * 0.24);
	float v = veine(p * 0.055 + 0.2) * 0.55 + veine(p * 0.12 + 0.6) * 0.3;
	vec3 glace = mix(vec3(0.02, 0.065, 0.11), vec3(0.05, 0.16, 0.25), fin) + v * vec3(0.1, 0.22, 0.32);
	// Ombre douce et lumière bleue qui traverse le bloc.
	float r = length((p - vec2(0.12, -0.1)) * vec2(1.0, 1.15));
	float ombre = smoothstep(0.75, 1.25, r + (fin - 0.5) * 0.15);
	vec2 q = p - vec2(1.15, -0.35);
	float caustique = exp(-dot(q * vec2(0.9, 1.5), q * vec2(0.9, 1.5)) * 1.5);
	caustique *= 0.35 + 1.4 * veine(p * 0.23 + 0.1) + 0.8 * smoothstep(0.5, 0.7, texture(bruit, p * 0.6).r);
	ALBEDO = mix(glace, vec3(0.62, 0.7, 0.82), neige * 0.55) * mix(0.3, 1.0, ombre);
	ROUGHNESS = mix(0.2 + fin * 0.2, 0.9, neige);
	SPECULAR = 0.6;
	EMISSION = vec3(0.12, 0.34, 0.5) * caustique * 0.5;
	vec2 e = vec2(0.012, 0.0);
	float h = texture(bruit, p * 0.45 + 0.3).r;
	vec3 n = normalize(vec3(h - texture(bruit, (p + e.xy) * 0.45 + 0.3).r, 0.25, h - texture(bruit, (p + e.yx) * 0.45 + 0.3).r));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
