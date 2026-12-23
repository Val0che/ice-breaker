class_name ModeleMarteau
extends ModeleOutil
## Sculpte le marteau : une tête d'acier massive, un arrache-clou recourbé derrière, un manche en bois avec une poignée gainée.

@export var acier: Material
@export var bois: Material
@export var gaine: Material


func _sculpter() -> void:
	const Y: float = 1.35
	contact = Vector3(0.0, Y, -0.56)
	# Le manche en bois, mince sous la tête, puis la poignée gainée.
	_tuyau([Vector3(0, -0.4, 0.02), Vector3(0, 0.3, 0.0), Vector3(0, 0.95, 0.0), Vector3(0, Y + 0.21, 0.0)],
		[Vector2(0.042, 0.058), Vector2(0.036, 0.05), Vector2(0.036, 0.052), Vector2(0.046, 0.066)], bois)
	_tuyau([Vector3(0, -1.12, 0.04), Vector3(0, -1.1, 0.04), Vector3(0, -1.02, 0.03), Vector3(0, -0.7, 0.0), Vector3(0, -0.36, 0.02), Vector3(0, -0.33, 0.02)],
		[Vector2(0.035, 0.05), Vector2(0.056, 0.08), Vector2(0.06, 0.086), Vector2(0.05, 0.068), Vector2(0.05, 0.068), Vector2(0.042, 0.058)], gaine)
	# Le corps, puis le cou, puis la grosse face plate qui frappe.
	_tuyau([Vector3(0, Y, 0.2), Vector3(0, Y, 0.15), Vector3(0, Y, -0.12), Vector3(0, Y, -0.17), Vector3(0, Y, -0.29), Vector3(0, Y, -0.34), Vector3(0, Y, -0.37), Vector3(0, Y, -0.53), contact],
		[Vector2(0.11, 0.13), Vector2(0.145, 0.175), Vector2(0.145, 0.175), Vector2(0.115, 0.13), Vector2(0.11, 0.12), Vector2(0.16, 0.16), Vector2(0.2, 0.2), Vector2(0.2, 0.2), Vector2(0.17, 0.17)], acier, _tete)
	# L'arrache-clou : deux griffes qui s'écartent et plongent vers le manche.
	for cote: float in [-1.0, 1.0]:
		_tuyau([Vector3(0.05 * cote, Y + 0.01, 0.12), Vector3(0.06 * cote, Y + 0.02, 0.24), Vector3(0.085 * cote, Y - 0.02, 0.36), Vector3(0.115 * cote, Y - 0.1, 0.46), Vector3(0.135 * cote, Y - 0.19, 0.52)],
			[Vector2(0.085, 0.14), Vector2(0.072, 0.11), Vector2(0.062, 0.07), Vector2(0.052, 0.04), Vector2(0.035, 0.008)], acier, _tete)
