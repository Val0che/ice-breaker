class_name ModeleMaillet
extends ModeleOutil
## Sculpte le maillet : un gros cylindre de caoutchouc aux bords ronds, sur un manche en bois.

@export var caoutchouc: Material
@export var bande: Material
@export var bois: Material


func _sculpter() -> void:
	const Y: float = 1.35
	contact = Vector3(0.0, Y, -0.42)
	_tuyau([Vector3(0, -2.2, 0.1), Vector3(0, -0.5, 0.03), Vector3(0, 0.4, 0.0), Vector3(0, Y, 0.0)],
		[Vector2(0.075, 0.075), Vector2(0.062, 0.062), Vector2(0.05, 0.05), Vector2(0.055, 0.055)], bois)
	# Le bout du manche dépasse un peu, sur le dessus.
	_tuyau([Vector3(0, Y + 0.2, 0.0), Vector3(0, Y + 0.27, 0.0), Vector3(0, Y + 0.31, 0.0)],
		[Vector2(0.055, 0.055), Vector2(0.055, 0.055), Vector2(0.035, 0.035)], bois, _tete)
	# La tête, un peu bombée, avec des bords ronds.
	_tuyau([Vector3(0, Y, 0.42), Vector3(0, Y, 0.4), Vector3(0, Y, 0.33), Vector3(0, Y, 0.15), Vector3(0, Y, -0.15), Vector3(0, Y, -0.33), Vector3(0, Y, -0.4), contact],
		[Vector2(0.15, 0.15), Vector2(0.21, 0.21), Vector2(0.255, 0.255), Vector2(0.235, 0.235), Vector2(0.235, 0.235), Vector2(0.255, 0.255), Vector2(0.21, 0.21), Vector2(0.15, 0.15)], caoutchouc, _tete)
	# Deux bandes claires, comme sur un jouet.
	for z: float in [-0.2, 0.2]:
		_tuyau([Vector3(0, Y, z - 0.035), Vector3(0, Y, z), Vector3(0, Y, z + 0.035)],
			[Vector2(0.24, 0.24), Vector2(0.256, 0.256), Vector2(0.24, 0.24)], bande, _tete)
