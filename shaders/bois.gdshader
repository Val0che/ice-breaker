shader_type spatial;
// Des planches de bois sombre : chacune a sa teinte, ses veines et son creux au bord.

uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
uniform vec3 couleur : source_color = vec3(0.32, 0.18, 0.1);
/// Largeur d'une planche, en mètres.
uniform float planche = 0.5;
/// Vrai : les planches sont debout. Faux : elles sont couchées.
uniform bool debout = true;
varying vec2 ou;

void vertex() {
	// Le dessus d'un meuble se lit en profondeur, le reste en hauteur.
	ou = abs(NORMAL.y) > 0.5 ? VERTEX.xz : VERTEX.xy;
	if (debout) { ou = ou.yx; }
}

void fragment() {
	float rang = floor(ou.y / planche);
	float t = fract(ou.y / planche);
	float hasard = fract(sin(rang * 12.99) * 43758.5);
	vec2 p = vec2(ou.x * 0.14 + hasard * 7.0, ou.y * 0.9 + hasard);
	// Les veines suivent la planche, à peine ondulées.
	float onde = texture(bruit, p * vec2(0.7, 0.3)).r;
	float veine = texture(bruit, vec2(p.x * 0.22, p.y * 2.4 + onde * 0.16)).r * 0.65 + texture(bruit, vec2(p.x * 0.5, p.y * 6.0 + onde * 0.3)).r * 0.35;
	float bord = smoothstep(0.0, 0.045, t) * smoothstep(1.0, 0.955, t);
	ALBEDO = couleur * (0.72 + hasard * 0.5) * mix(0.6, 1.25, smoothstep(0.25, 0.75, veine)) * mix(0.12, 1.0, bord);
	ROUGHNESS = mix(0.85, 0.6, veine);
	SPECULAR = 0.3;
	// Le bord arrondi de la planche accroche la lumière.
	float pente = (smoothstep(0.1, 0.0, t) - smoothstep(0.9, 1.0, t)) * 0.7 + (veine - 0.5) * 0.2;
	vec3 travers = debout ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 1.0, 0.0);
	NORMAL = normalize(NORMAL - (VIEW_MATRIX * vec4(travers, 0.0)).xyz * pente);
}
