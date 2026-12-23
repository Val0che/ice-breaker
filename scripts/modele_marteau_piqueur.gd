class_name ModeleMarteauPiqueur
extends ModeleOutil
## Sculpte le marteau-piqueur : un burin, un gros corps jaune et une barre à deux poignées. Il se tient debout.

@export var jaune: Material
@export var acier: Material
@export var gomme: Material


func _sculpter() -> void:
	contact = Vector3(0.0, -1.25, 0.0)
	# Debout, penché vers la droite pour ne pas cacher la glace. Il tremble autour de sa pointe.
	vers_manche = Vector3(-0.5, -1.0, -0.25)
	dessus = Vector3(1.0, 0.0, 0.0)
	main = contact
	recul = Vector3(0.0, 0.09, 0.0)
	# Le burin.
	_tuyau([contact, Vector3(0, -1.08, 0), Vector3(0, -0.98, 0), Vector3(0, -0.5, 0)],
		[Vector2(0.008, 0.008), Vector2(0.05, 0.05), Vector2(0.06, 0.06), Vector2(0.06, 0.06)], acier, _tete)
	_tuyau([Vector3(0, -0.68, 0), Vector3(0, -0.66, 0), Vector3(0, -0.5, 0), Vector3(0, -0.4, 0)],
		[Vector2(0.09, 0.09), Vector2(0.11, 0.11), Vector2(0.12, 0.12), Vector2(0.17, 0.17)], gomme)
	# Le corps, avec ses anneaux noirs.
	_tuyau([Vector3(0, -0.44, 0), Vector3(0, -0.4, 0), Vector3(0, 0.05, 0), Vector3(0, 0.12, 0), Vector3(0, 0.55, 0), Vector3(0, 0.64, 0)],
		[Vector2(0.15, 0.15), Vector2(0.19, 0.19), Vector2(0.2, 0.2), Vector2(0.25, 0.25), Vector2(0.25, 0.25), Vector2(0.15, 0.15)], jaune)
	for k: int in 4:
		var y: float = -0.32 + k * 0.09
		_tuyau([Vector3(0, y, 0), Vector3(0, y + 0.02, 0), Vector3(0, y + 0.04, 0)],
			[Vector2(0.18, 0.18), Vector2(0.215, 0.215), Vector2(0.18, 0.18)], gomme)
	# La barre et ses deux poignées.
	_tuyau([Vector3(0, 0.6, 0), Vector3(0, 0.84, 0)], [Vector2(0.07, 0.07), Vector2(0.07, 0.07)], acier)
	_tuyau([Vector3(0, 0.8, -0.5), Vector3(0, 0.84, -0.2), Vector3(0, 0.84, 0.2), Vector3(0, 0.8, 0.5)],
		[Vector2(0.045, 0.045), Vector2(0.05, 0.05), Vector2(0.05, 0.05), Vector2(0.045, 0.045)], acier)
	for sens: float in [-1.0, 1.0]:
		_tuyau([Vector3(0, 0.83, 0.25 * sens), Vector3(0, 0.825, 0.28 * sens), Vector3(0, 0.79, 0.56 * sens), Vector3(0, 0.785, 0.59 * sens)],
			[Vector2(0.055, 0.055), Vector2(0.072, 0.072), Vector2(0.075, 0.075), Vector2(0.05, 0.05)], gomme)
