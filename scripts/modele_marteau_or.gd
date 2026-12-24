class_name ModeleMarteauOr
extends ModeleOutil
## Sculpte le marteau d'or : une tête ronde et massive, cerclée, un rubis de chaque côté et un manche rouge.

@export var or_poli: Material
@export var or_sombre: Material
@export var rubis: Material
@export var manche: Material


func _sculpter() -> void:
	const Y: float = 1.35
	contact = Vector3(0.0, Y, -0.55)
	_tuyau([Vector3(0, -1.0, 0), Vector3(0, -0.4, 0), Vector3(0, 0.4, 0), Vector3(0, Y + 0.3, 0)],
		[Vector2(0.055, 0.06), Vector2(0.05, 0.055), Vector2(0.045, 0.05), Vector2(0.055, 0.06)], manche)
	# Le pommeau, les anneaux du manche et le bouton du dessus.
	_tuyau([Vector3(0, -1.2, 0), Vector3(0, -1.17, 0), Vector3(0, -1.09, 0), Vector3(0, -1.0, 0), Vector3(0, -0.96, 0)],
		[Vector2(0.03, 0.03), Vector2(0.085, 0.085), Vector2(0.105, 0.105), Vector2(0.075, 0.075), Vector2(0.06, 0.06)], or_poli)
	for y: float in [-0.35, 0.95]:
		_tuyau([Vector3(0, y - 0.04, 0), Vector3(0, y, 0), Vector3(0, y + 0.04, 0)],
			[Vector2(0.052, 0.056), Vector2(0.075, 0.08), Vector2(0.052, 0.056)], or_poli)
	_tuyau([Vector3(0, Y + 0.24, 0), Vector3(0, Y + 0.33, 0), Vector3(0, Y + 0.38, 0)],
		[Vector2(0.09, 0.09), Vector2(0.075, 0.075), Vector2(0.02, 0.02)], or_poli, _tete)
	# La tête : un milieu plus sombre entre deux grosses faces brillantes.
	_tuyau([Vector3(0, Y, 0.24), Vector3(0, Y, -0.24)], [Vector2(0.2, 0.2), Vector2(0.2, 0.2)], or_sombre, _tete)
	for sens: float in [-1.0, 1.0]:
		_tuyau([Vector3(0, Y, 0.2 * sens), Vector3(0, Y, 0.24 * sens), Vector3(0, Y, 0.31 * sens), Vector3(0, Y, 0.34 * sens), Vector3(0, Y, 0.48 * sens), Vector3(0, Y, 0.52 * sens), Vector3(0, Y, 0.55 * sens)],
			[Vector2(0.2, 0.2), Vector2(0.28, 0.28), Vector2(0.28, 0.28), Vector2(0.245, 0.245), Vector2(0.27, 0.27), Vector2(0.255, 0.255), Vector2(0.21, 0.21)], or_poli, _tete)
		_tuyau([Vector3(0.18 * sens, Y - 0.1, 0), Vector3(0.2 * sens, Y - 0.05, 0), Vector3(0.21 * sens, Y, 0), Vector3(0.2 * sens, Y + 0.05, 0), Vector3(0.18 * sens, Y + 0.1, 0)],
			[Vector2(0.01, 0.01), Vector2(0.045, 0.06), Vector2(0.06, 0.08), Vector2(0.045, 0.06), Vector2(0.01, 0.01)], rubis, _tete)
