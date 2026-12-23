class_name Feu
extends Node3D
## Le feu de bois : ses flammes montent et baissent avec la chaleur, jusqu'à ne laisser que des braises.

## 1 = grand feu, 0 = il ne reste que des braises.
var force: float = 1.0

@export var flammes: Array[MeshInstance3D] = []
@export var matieres_braises: Array[ShaderMaterial] = []

@onready var _etincelles: CPUParticles3D = $Etincelles
@onready var _crepitement: AudioStreamPlayer = $Crepitement


func _process(_delta: float) -> void:
	for f: MeshInstance3D in flammes:
		(f.material_override as ShaderMaterial).set_shader_parameter("force", force)
	for m: ShaderMaterial in matieres_braises:
		m.set_shader_parameter("vive", force)
	_etincelles.emitting = force > 0.2
	_crepitement.volume_db = lerpf(-34.0, -17.0, force)
