extends Node3D
## Le cœur du glacier : une braise géante qui bat dans la glace.

@onready var _noyau: Node3D = $Noyau
@onready var _lueur: OmniLight3D = $Lueur
@onready var _energie: float = _lueur.light_energy


func _process(_delta: float) -> void:
	# Deux battements rapprochés, puis une pause, comme un vrai cœur.
	var t: float = fmod(Time.get_ticks_msec() * 0.001, 1.3)
	var b: float = exp(-pow((t - 0.15) * 11.0, 2.0)) + 0.7 * exp(-pow((t - 0.42) * 11.0, 2.0))
	_noyau.scale = Vector3.ONE * (1.0 + 0.13 * b)
	_lueur.light_energy = _energie * (0.7 + 0.8 * b)
