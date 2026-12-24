shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled;
// Les flammes de la hache de feu, dessinées devant la glace : une image plate, toujours tournée vers nous, où un bruit monte sans arrêt.

uniform sampler2D bruit : repeat_enable, filter_linear;
uniform float force = 1.0; // 1 = grand feu, 0 = éteint
uniform float decalage = 0.0; // pour que deux flammes ne bougent pas pareil

void vertex() {
	// On tourne la flamme vers la caméra, mais elle reste bien droite.
	vec3 vers = CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz;
	vec3 cote = normalize(cross(vec3(0.0, 1.0, 0.0), vers));
	vec3 haut = normalize(mix(vec3(0.0, 1.0, 0.0), normalize(cross(vers, cote)), 0.6));
	float taille = length(MODEL_MATRIX[1].xyz);
	vec3 p = MODEL_MATRIX[3].xyz + (cote * VERTEX.x + haut * VERTEX.y) * taille;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0);
}

void fragment() {
	vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y); // y : 0 en bas, 1 en haut
	float t = TIME + decalage;
	float h = p.y / max(mix(0.12, 1.0, force), 0.01);
	float n1 = texture(bruit, vec2(p.x * 0.22 + decalage, p.y * 0.32 - t * 0.55) ).r;
	float n2 = texture(bruit, vec2(p.x * 0.5 - decalage, p.y * 0.7 - t * 1.0)).r;
	float n = n1 * 0.65 + n2 * 0.35;
	p.x += (n1 - 0.5) * 0.9 * h; // les langues ondulent, surtout en haut
	float largeur = mix(0.78, 0.08, pow(clamp(h, 0.0, 1.0), 0.75)) * smoothstep(-0.12, 0.12, h) * mix(0.55, 1.0, force);
	float corps = 1.0 - abs(p.x) / max(largeur, 0.001);
	float feu = corps + (n - 0.5) * 2.4 * (0.25 + h) - h * 0.35;
	float forme = smoothstep(0.0, 0.35, feu) * smoothstep(1.05, 0.7, h);
	float coeur = smoothstep(0.35, 1.0, feu - h * 0.45);
	vec3 c = mix(vec3(0.85, 0.12, 0.015), vec3(1.0, 0.42, 0.06), smoothstep(0.1, 0.6, feu));
	c = mix(c, vec3(1.0, 0.8, 0.38), coeur);
	ALBEDO = c * 1.25;
	ALPHA = forme * smoothstep(0.0, 0.08, force) * mix(0.8, 1.0, coeur);
}
