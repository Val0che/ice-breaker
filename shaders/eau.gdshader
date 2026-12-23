shader_type spatial;
// L'eau noire autour de la banquise : elle ondule, et la lune et le feu s'y reflètent.

#include "lumieres.gdshaderinc"

uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
varying vec3 monde;

void vertex() { monde = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

float vague(vec2 p) {
	return texture(bruit, p * 0.09 + TIME * vec2(0.008, 0.005)).r + texture(bruit, p * 0.21 - TIME * vec2(0.012, -0.009)).r * 0.4;
}

void fragment() {
	vec2 p = monde.xz;
	vec2 e = vec2(0.12, 0.0);
	float h = vague(p);
	vec3 n = normalize(vec3(h - vague(p + e.xy), 0.16, h - vague(p + e.yx)));
	vec3 vue = normalize(monde - CAMERA_POSITION_WORLD);
	float rasant = pow(1.0 - max(dot(-vue, n), 0.0), 3.0);
	ALBEDO = vec3(0.004, 0.014, 0.028);
	// Les reflets sont bornés : sinon la lune fait des points blancs, comme des étoiles.
	vec3 reflet = min(ciel(reflect(vue, n), monde), vec3(0.5));
	EMISSION = vec3(0.008, 0.055, 0.09) + reflet * (0.22 + 0.6 * rasant);
	ROUGHNESS = 0.6;
	SPECULAR = 0.2;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
