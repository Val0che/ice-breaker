class_name ModeleMasse
extends ModeleOutil
## Sculpte la masse : un énorme bloc de fonte aux faces usées, sur un long manche à deux mains.

@export var fonte: Material
@export var acier: Material
@export var bois: Material


func _sculpter() -> void:
	const Y: float = 1.35
	contact = Vector3(0.0, Y, -0.62)
	_tuyau([Vector3(0, -1.62, 0.0), Vector3(0, -1.6, 0.0), Vector3(0, -1.5, 0.0), Vector3(0, -1.0, 0.0), Vector3(0, 0.3, 0.0), Vector3(0, Y + 0.36, 0.0)],
		[Vector2(0.04, 0.05), Vector2(0.066, 0.082), Vector2(0.07, 0.088), Vector2(0.054, 0.068), Vector2(0.048, 0.062), Vector2(0.06, 0.08)], bois)
	# Le bloc de fonte.
	_tuyau([Vector3(0, Y, 0.5), Vector3(0, Y, 0.48), Vector3(0, Y, 0.2), Vector3(0, Y, 0.14), Vector3(0, Y, -0.14), Vector3(0, Y, -0.2), Vector3(0, Y, -0.48), Vector3(0, Y, -0.5)],
		[Vector2(0.27, 0.27), Vector2(0.3, 0.3), Vector2(0.3, 0.3), Vector2(0.26, 0.26), Vector2(0.26, 0.26), Vector2(0.3, 0.3), Vector2(0.3, 0.3), Vector2(0.27, 0.27)], fonte, _tete)
	# Les deux faces, polies à force de cogner.
	for sens: float in [-1.0, 1.0]:
		_tuyau([Vector3(0, Y, 0.49 * sens), Vector3(0, Y, 0.57 * sens), Vector3(0, Y, 0.62 * sens)],
			[Vector2(0.27, 0.27), Vector2(0.265, 0.265), Vector2(0.21, 0.21)], acier, _tete)
