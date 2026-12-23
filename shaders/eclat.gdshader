shader_type spatial;
render_mode unshaded, depth_draw_always, shadows_disabled;
// Les morceaux qui volent : même glace, en version plus légère pour l'ordinateur.

#include "lumieres.gdshaderinc"

uniform sampler2D ecran : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler3D bruit : repeat_enable, filter_linear;
uniform vec3 couleur : source_color = vec3(0.2, 0.6, 0.92);
uniform float finesse = 1.0; // grand pour les petits éclats

varying vec3 local;
varying vec3 monde;
varying vec3 nm;

void vertex() {
	local = VERTEX;
	monde = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	nm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 rd = normalize(monde - CAMERA_POSITION_WORLD);
	float g = texture(bruit, local * 1.4 * finesse).r;
	vec3 b = vec3(g, texture(bruit, local * 2.0 * finesse + 0.3).r, texture(bruit, local * 2.0 * finesse + 0.6).r) - 0.5;
	vec3 n = normalize(nm + b * 0.6);
	vec3 nv = (VIEW_MATRIX * vec4(n, 0.0)).xyz;
	vec3 fond = textureLod(ecran, SCREEN_UV - nv.xy * 0.03, 1.2).rgb;
	vec3 vue = fond * mix(vec3(1.0), couleur + 0.35, 0.6) + couleur * 0.1;
	vec3 r = reflect(rd, n);
	float fresnel = 0.06 + 0.94 * pow(1.0 - max(dot(-rd, n), 0.0), 4.0);
	vec3 res = mix(vue, ciel(r, monde), clamp(fresnel, 0.0, 1.0)) + ciel(r, monde) * 0.22;
	res = mix(res, givre(n, monde) * 1.3, 0.12 + 0.22 * smoothstep(0.3, 0.8, g));
	// Arêtes vives et givrées : c'est ce qui fait lire la forme.
	float arete = smoothstep(0.018, 0.002, UV2.x + (g - 0.5) * 0.035) * step(finesse, 2.0);
	res = mix(res, givre(n, monde) * 1.4 + vec3(0.25, 0.4, 0.55), arete * (0.2 + 0.7 * g));
	res = mix(res, givre(n, monde) * 1.5 + vec3(0.08, 0.16, 0.24), 0.45 * step(2.0, finesse));
	ALBEDO = res;
}
