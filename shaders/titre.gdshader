shader_type canvas_item;
// Le titre taillé dans la glace : de la neige posée dessus, des fissures claires, un reflet qui passe.

uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
/// Hauteur d'une ligne de texte, en pixels.
uniform float ligne = 118.0;
varying vec2 ou;

void vertex() { ou = VERTEX; }

void fragment() {
	// Le contour est dessiné en sombre : on n'y touche pas.
	float lettre = step(0.5, COLOR.r);
	float h = fract(ou.y / ligne);
	float b = texture(bruit, ou / 260.0).r;
	vec3 c = mix(vec3(0.72, 0.93, 1.0), vec3(0.16, 0.5, 0.82), smoothstep(0.3, 0.9, h + (b - 0.5) * 0.25));
	float fissure = abs(texture(bruit, ou / 420.0 + 0.37).r - 0.5);
	c += vec3(0.5, 0.75, 0.85) * smoothstep(0.022, 0.0, fissure) * 0.7;
	float neige = smoothstep(0.03, 0.0, h - 0.33 - (texture(bruit, vec2(ou.x / 150.0, 0.2)).r - 0.5) * 0.35);
	// Pas de neige sur la queue du « g », sous la dernière ligne.
	c = mix(c, vec3(0.97, 0.99, 1.0), neige * step(ou.y, ligne * 2.0));
	float reflet = fract(TIME * 0.13) * 2600.0 - 300.0;
	c += vec3(0.6, 0.75, 0.8) * smoothstep(46.0, 0.0, abs(ou.x + ou.y * 0.5 - reflet)) * 0.7;
	COLOR.rgb = mix(COLOR.rgb, c, lettre);
}
