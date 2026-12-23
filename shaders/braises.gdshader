shader_type spatial;
// Bois brûlé et braises : du noir, avec des veines rouges qui respirent.

uniform sampler2D bruit : repeat_enable, filter_linear;
uniform vec3 bois : source_color = vec3(0.12, 0.07, 0.045);
uniform float braise = 1.0; // part de la surface qui rougeoie
uniform float vive = 1.0; // 1 = grand feu, 0 = braises qui couvent

varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	float g = texture(bruit, local.xz * 0.9 + local.y * 0.55).r;
	float f = texture(bruit, local.zy * 1.7 + 0.4).r;
	float souffle = 0.8 + 0.2 * sin(TIME * 1.7 + g * 14.0);
	float veine = smoothstep(0.62 - braise * 0.3, 0.75, g * 0.6 + f * 0.4 + braise * 0.12);
	ALBEDO = mix(bois * (0.5 + f), vec3(0.015), braise * 0.7);
	ROUGHNESS = 0.95;
	EMISSION = mix(vec3(0.75, 0.06, 0.01), vec3(1.0, 0.36, 0.06), veine * vive) * veine * souffle * mix(1.0, 2.2, vive) * braise;
}
