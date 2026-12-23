shader_type spatial;
// La neige de la banquise : douce, bleutée dans l'ombre, avec quelques cristaux qui brillent.

uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
varying vec3 monde;
varying vec3 nm;

void vertex() {
	monde = VERTEX; // la place sur la banquise : le dessin bouge avec elle
	nm = NORMAL;
}

void fragment() {
	vec2 p = monde.xz;
	float a = texture(bruit, p * 0.6).r;
	float b = texture(bruit, p * 2.3).r;
	vec2 e = vec2(0.02, 0.0);
	vec3 relief = vec3(a - texture(bruit, (p + e.xy) * 0.6).r, 0.0, a - texture(bruit, (p + e.yx) * 0.6).r) * 1.1;
	relief += vec3(b - texture(bruit, (p + e.xy) * 2.3).r, 0.0, b - texture(bruit, (p + e.yx) * 2.3).r) * 0.22;
	vec3 n = normalize(normalize(nm) + relief);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ALBEDO = vec3(0.5, 0.58, 0.72) * (0.88 + 0.2 * a);
	// Sur la tranche, la glace bleue apparaît sous la neige.
	ALBEDO = mix(vec3(0.05, 0.2, 0.32), ALBEDO, smoothstep(-0.12, 0.08, monde.y));
	ROUGHNESS = 0.85;
	SPECULAR = 0.3;
	vec2 cellule = floor(p * 90.0);
	float h = fract(sin(dot(cellule, vec2(127.1, 311.7))) * 43758.5);
	float scintille = step(0.9965, h) * pow(0.5 + 0.5 * sin(h * 5000.0 + dot(VIEW, vec3(60.0))), 8.0);
	EMISSION = vec3(0.7, 0.85, 1.0) * scintille * 0.6;
}
