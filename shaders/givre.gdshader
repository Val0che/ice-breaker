shader_type canvas_item;
// Le givre qui gagne les bords de l'écran quand l'énergie baisse.

uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
uniform float force : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 c = abs(UV - 0.5) * 2.0;
	float bord = length(pow(c, vec2(3.0)));
	vec2 p = UV * vec2(SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x, 1.0);
	float grand = texture(bruit, p * 0.9).r;
	float fin = texture(bruit, p * 2.7 + 0.4).r;
	float cristaux = grand * 0.65 + fin * 0.35;
	// Le givre avance vers le centre par plaques, avec un liseré plus clair.
	float avance = bord + (cristaux - 0.5) * 1.1 - mix(1.25, 0.5, force);
	float plaque = smoothstep(0.0, 0.45, avance);
	float lisere = smoothstep(0.0, 0.05, avance) * smoothstep(0.16, 0.05, avance);
	vec3 teinte = mix(vec3(0.3, 0.52, 0.78), vec3(0.88, 0.96, 1.0), smoothstep(0.3, 0.8, fin));
	COLOR = vec4(teinte, clamp(plaque * 0.62 + lisere * 0.22, 0.0, 1.0) * smoothstep(0.0, 0.3, force));
}
