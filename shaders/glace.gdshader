shader_type spatial;
render_mode unshaded, depth_draw_always, shadows_disabled;
// La glace du bloc : on voit à travers, elle déforme ce qui est derrière,
// et les fissures sont de vraies surfaces placées à l'intérieur.

#include "lumieres.gdshaderinc"

uniform sampler2D ecran : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler3D bruit : repeat_enable, filter_linear;
uniform vec4 graines[28]; // xyz : position, w : dégâts de 0 à 1, ou -1 si le morceau est tombé
uniform int nb_graines = 0;
uniform vec4 plans[16]; // faces extérieures du bloc
uniform int nb_plans = 0;
uniform vec3 couleur : source_color = vec3(0.12, 0.5, 0.95);
uniform float opacite = 0.55;
uniform float durete = 0.0; // 0 : glace claire et tendre, 1 : glace sombre prise dans la roche
uniform vec4 impact = vec4(0.0); // xyz : dernier point frappé, w : éclat qui s'éteint
uniform float rouge = 0.0; // chaleur dorée qui monte quand le bloc va céder

varying vec3 local;
varying vec3 normale_locale;
varying vec3 oeil;

void vertex() {
	local = VERTEX;
	normale_locale = NORMAL;
	oeil = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

float grain(vec3 p) { return texture(bruit, p).r; }

void fragment() {
	int c = int(UV.x + 0.5);
	float cassure = step(0.5, UV.y);
	vec3 rd = normalize(local - oeil);
	vec3 n = normalize(normale_locale);
	float arete = cassure * smoothstep(0.02, 0.002, UV2.x + (grain(local * 2.6) - 0.5) * 0.03);

	// Arêtes arrondies : près d'un bord, la surface se penche vers la face voisine.
	float bord = 0.0;
	if (cassure < 0.5) {
		vec3 penche = vec3(0.0);
		for (int i = 1; i < nb_plans; i++) {
			float d = plans[i].w - dot(plans[i].xyz, local);
			if (dot(plans[i].xyz, n) < 0.995) {
				float k = clamp(1.0 - d / 0.075, 0.0, 1.0);
				penche += plans[i].xyz * k * k * 0.9;
				bord = max(bord, k);
			}
		}
		n = normalize(n + penche);
	}
	float g1 = grain(local * 0.55);
	float g2 = grain(local * 1.9 + 0.37);
	vec3 pente = vec3(grain(local * 0.8 + 0.11), grain(local * 0.8 + 0.43), grain(local * 0.8 + 0.77)) - 0.5;
	vec3 fine = vec3(grain(local * 3.7), grain(local * 3.7 + 0.3), grain(local * 3.7 + 0.6)) - 0.5;
	vec3 n_douce = normalize(n + pente * 0.2);
	n = normalize(n + pente * 0.24 + fine * mix(0.12, 0.5, cassure));

	// Fissures en surface : la distance à la prochaine cassure.
	vec3 ga = graines[c].xyz;
	float fissure = 0.0;
	float halo = 0.0;
	for (int j = 0; j < nb_graines; j++) {
		if (j == c) { continue; }
		vec3 e = graines[j].xyz - ga;
		float d = dot((graines[j].xyz + ga) * 0.5 - local, e) / length(e);
		if (d > 0.13) { continue; }
		if (graines[j].w < 0.0) { bord = max(bord, 1.0 - d / 0.05); continue; }
		float force = max(graines[j].w, graines[c].w);
		float ouvert = smoothstep(0.0, 0.16, force - g1 * 0.62 + 0.08) * step(0.02, force);
		d += (g2 - 0.5) * 0.03;
		fissure = max(fissure, ouvert * smoothstep(0.006 + force * 0.012, 0.0, abs(d)));
		halo = max(halo, ouvert * exp(-max(d, 0.0) * 32.0) * force);
	}

	// Trajet du regard dans la glace, de morceau en morceau.
	vec3 dir = refract(rd, n_douce, 0.8);
	if (dot(dir, dir) < 0.5) { dir = rd; }
	vec3 p = local;
	float epais = 0.0;
	float voile = 0.0;
	vec3 lueur = vec3(0.0);
	float eclat_interne = 0.0;
	for (int pas = 0; pas < 6; pas++) {
		float t = 9.0;
		int suivant = -1;
		for (int i = 0; i < nb_plans; i++) {
			float v = dot(plans[i].xyz, dir);
			if (v > 0.0001) { t = min(t, max((plans[i].w - dot(plans[i].xyz, p)) / v, 0.0)); }
		}
		for (int j = 0; j < nb_graines; j++) {
			if (j == c) { continue; }
			vec3 e = graines[j].xyz - graines[c].xyz;
			float v = dot(e, dir);
			if (v > 0.0001) {
				float s = max(dot((graines[j].xyz + graines[c].xyz) * 0.5 - p, e) / v, 0.0);
				if (s < t) { t = s; suivant = j; }
			}
		}
		if (graines[c].w >= 0.0) {
			epais += t;
			float nuage = grain((p + dir * t * 0.5) * 0.9 + 0.2);
			voile += t * smoothstep(0.52, 0.85, nuage) * 0.35;
		}
		p += dir * t;
		if (suivant < 0) { break; }
		float da = graines[c].w;
		float db = graines[suivant].w;
		if (da >= 0.0 && db >= 0.0) {
			float force = max(da, db);
			float gp = grain(p * 0.55);
			float ouvert = smoothstep(0.0, 0.16, force - gp * 0.62 + 0.08) * step(0.02, force);
			vec3 ns = normalize(graines[suivant].xyz - graines[c].xyz);
			ns = normalize(ns + (vec3(grain(p * 2.3), grain(p * 2.3 + 0.3), grain(p * 2.3 + 0.6)) - 0.5) * 0.7);
			float rasant = pow(1.0 - abs(dot(ns, dir)), 2.0);
			float s = ouvert * (0.1 + 0.75 * rasant) * exp(-epais * 0.6);
			lueur += s * (ciel(reflect(dir, ns), p) * 1.1 + givre(ns, p) * 0.35);
			eclat_interne += s * exp(-distance(p, impact.xyz) * 3.0);
			voile += s * 0.22;
		} else if (da >= 0.0) {
			lueur += vec3(0.1, 0.2, 0.3) * 0.4;
		}
		c = suivant;
	}

	// Ce qu'on voit derrière, dévié et teinté.
	vec3 nv = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(n_douce, 0.0)).xyz);
	vec3 nplat = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(normalize(normale_locale), 0.0)).xyz);
	// Vu de loin, le bloc est plus petit à l'écran : il doit dévier l'image d'autant moins.
	float recul = min(1.83 * PROJECTION_MATRIX[1][1] / distance(CAMERA_POSITION_WORLD, (MODEL_MATRIX * vec4(local, 1.0)).xyz), 1.0);
	vec2 frange = vec2(0.0008 * recul, 0.0);
	vec2 uv = SCREEN_UV - (nv.xy - nplat.xy * 0.75) * 0.075 * recul * clamp(epais, 0.1, 1.0) * vec2(VIEWPORT_SIZE.y / VIEWPORT_SIZE.x, 1.0);
	float flou = (cassure * 1.2 + voile * 1.5) * recul;
	vec3 fond = vec3(textureLod(ecran, uv + frange, flou).r, textureLod(ecran, uv, flou).g, textureLod(ecran, uv - frange, flou).b);
	vec3 absorbe = exp(-epais * opacite * (vec3(1.0) - couleur) * vec3(1.3, 1.6, 1.0));
	vec3 vue = fond * absorbe * 1.25;
	// Plus la glace est dure, plus elle est sombre et tassée en couches, comme au fond d'un glacier.
	float or_visible = 1.0 - 0.8 * smoothstep(0.12, 0.5, fond.r - fond.b);
	float couche = smoothstep(0.3, 0.46, abs(fract(local.y * 3.2 + g1 * 1.6) - 0.5));
	float tasse = smoothstep(0.0, 0.65, durete);
	vec3 teinte = couleur * mix(vec3(1.25, 1.15, 1.05), vec3(0.3, 0.37, 0.6), tasse);
	vue *= mix(1.0, 0.8, tasse * or_visible);

	// Lumière qui se diffuse dans la masse.
	vec3 monde = (MODEL_MATRIX * vec4(local, 1.0)).xyz;
	vec3 vl = position_lampe - monde;
	float chaud = 1.6 * chaleur_lampe / (1.5 + dot(vl, vl) * 0.12);
	float masse = 1.0 - exp(-epais * (0.35 + opacite * 0.5));
	vue += or_visible * teinte * vec3(0.06, 0.07, 0.08) * (1.0 - cassure); // un peu de corps, même là où la glace est mince
	vue += or_visible * masse * teinte * (0.26 + 0.42 * smoothstep(0.0, 1.6, local.y));
	vue += masse * COULEUR_LAMPE * chaud * 0.5;
	vec3 blanc = givre(n, monde);
	vue = mix(vue, blanc * 0.95, clamp(voile, 0.0, 0.6));
	vue = mix(vue, blanc * 0.55, couche * tasse * 0.3 * or_visible);
	vue += lueur;

	// Surface : reflets, arêtes givrées, fissures, neige sur le dessus.
	float fresnel = 0.035 + 0.965 * pow(1.0 - max(dot(-rd, n), 0.0), 5.0);
	vec3 rm = normalize((MODEL_MATRIX * vec4(reflect(rd, n), 0.0)).xyz);
	vec3 res = mix(vue, ciel(rm, monde), clamp(fresnel + 0.05, 0.0, 1.0)) + ciel(rm, monde) * 0.16;
	float depoli = cassure * (0.2 + 0.22 * smoothstep(0.3, 0.8, g2)) + bord * bord * (0.2 + g2 * 0.45) + smoothstep(0.72, 0.95, bord + (g2 - 0.5) * 0.25) * 0.5 + arete * 0.6;
	res = mix(res, blanc * 1.35 + vec3(0.06, 0.12, 0.18), clamp(depoli, 0.0, 0.8));
	float neige = (1.0 - cassure) * smoothstep(0.98, 1.22, normalize(normale_locale).y + (g2 - 0.5) * 0.6 + (g1 - 0.5) * 0.6 + bord * 0.2);
	res = mix(res, givre(normalize(n + vec3(0.0, 0.6, 0.0)), monde) * 1.5, neige * 0.85);
	// La roche prise dans la glace : rien sur un bloc tendre, elle monte du pied sur un bloc dur.
	if (durete > 0.42) {
		vec3 q = local * 0.42 + 0.5;
		float r0 = grain(q);
		float roche = r0 + smoothstep(1.1, 0.0, local.y) * 0.18 + (g2 - 0.5) * 0.07;
		float seuil = mix(0.78, 0.55, smoothstep(0.42, 1.0, durete));
		float plaque = smoothstep(seuil, seuil + 0.02, roche);
		float ombre = smoothstep(seuil - 0.07, seuil, roche) * (1.0 - plaque);
		// Des facettes : la pente du bruit, taillée en marches.
		vec3 bosse = r0 - vec3(grain(q + vec3(0.03, 0.0, 0.0)), grain(q + vec3(0.0, 0.03, 0.0)), grain(q + vec3(0.0, 0.0, 0.03)));
		vec3 nr = normalize(normalize(normale_locale) + floor(bosse * 45.0 + fine * 2.2) * 0.4 + fine * 0.5);
		vec3 pierre = (givre(nr, monde) + vec3(0.11, 0.115, 0.14)) * mix(vec3(0.6, 0.6, 0.68), vec3(1.1, 1.05, 1.05), smoothstep(0.35, 0.7, g2));
		// Un peu de givre accroché sur le dessus de la pierre.
		pierre = mix(pierre, blanc * 1.1, smoothstep(0.75, 1.0, nr.y) * 0.5);
		res = mix(res * (1.0 - ombre * 0.55), pierre, plaque);
	}
	res += halo * vec3(0.35, 0.6, 0.85) * 0.35;
	res = mix(res, vec3(0.9, 1.05, 1.2) * (0.75 + impact.w), clamp(fissure, 0.0, 1.0) * 0.9);

	// Éclair au point frappé, qui court dans les fissures.
	float pres = exp(-distance(local, impact.xyz) * 4.5);
	res += impact.w * (vec3(0.5, 0.8, 1.0) * (pres * 0.9 + eclat_interne * 1.6) + vec3(0.6, 0.85, 1.0) * halo * pres * 2.0);
	res += rouge * vec3(1.0, 0.55, 0.12) * (halo * 0.7 + fissure * 0.5 + masse * 0.07);
	ALBEDO = res;
}
