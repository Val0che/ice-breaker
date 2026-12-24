class_name ModelePiolet
extends ModeleOutil
## Sculpte le piolet : manche en bois, longue pointe courbe et lame en acier.

@export var acier: Material
@export var bois: Material
@export var cuir: Material


func _sculpter() -> void:
	contact = Vector3(0.0, 1.13, -0.6)
	# Le manche, légèrement courbé, un peu ovale.
	_tuyau([Vector3(0, -0.95, 0.12), Vector3(0, -0.4, 0.05), Vector3(0, 0.2, 0.0), Vector3(0, 0.8, 0.0), Vector3(0, 1.42, 0.02)],
		[Vector2(0.042, 0.056), Vector2(0.042, 0.056), Vector2(0.037, 0.049), Vector2(0.036, 0.048), Vector2(0.046, 0.062)], bois)
	# La pique d'acier au bout du manche.
	_tuyau([Vector3(0, -0.88, 0.11), Vector3(0, -0.98, 0.125), Vector3(0, -1.2, 0.165)],
		[Vector2(0.048, 0.062), Vector2(0.044, 0.056), Vector2(0.004, 0.004)], acier)
	# La poignée : des tours de cuir.
	for k: int in 9:
		var y: float = -0.72 + k * 0.055
		_tuyau([Vector3(0, y, 0.05 - y * 0.07), Vector3(0, y + 0.027, 0.05 - y * 0.07), Vector3(0, y + 0.054, 0.05 - y * 0.07)],
			[Vector2(0.044, 0.058), Vector2(0.051, 0.066), Vector2(0.044, 0.058)], cuir)
	# La tête : une longue pointe courbe d'un côté, une lame de l'autre.
	_tuyau([Vector3(0, 1.345, 0.1), Vector3(0, 1.35, 0.0), Vector3(0, 1.345, -0.12), Vector3(0, 1.315, -0.27), Vector3(0, 1.255, -0.42), Vector3(0, 1.185, -0.53), contact],
		[Vector2(0.055, 0.075), Vector2(0.075, 0.1), Vector2(0.058, 0.075), Vector2(0.046, 0.062), Vector2(0.034, 0.047), Vector2(0.02, 0.027), Vector2(0.002, 0.002)], acier, _tete)
	_tuyau([Vector3(0, 1.35, 0.08), Vector3(0, 1.35, 0.18), Vector3(0, 1.335, 0.3), Vector3(0, 1.3, 0.4), Vector3(0, 1.285, 0.43)],
		[Vector2(0.055, 0.072), Vector2(0.07, 0.045), Vector2(0.11, 0.028), Vector2(0.14, 0.012), Vector2(0.142, 0.002)], acier, _tete)
