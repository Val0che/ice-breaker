class_name Decor
extends Node3D
## Le lieu : les congères autour du lac gelé, et la flamme de la lanterne, qui faiblit avec l'énergie.

@export var matiere_neige: Material
## Demi-largeur et demi-profondeur de la glace, en mètres.
@export var lac: Vector2 = Vector2(5.9, 3.9)

## 1 = pleine énergie, la lanterne brûle fort. 0 = elle s'éteint presque.
var chaleur: float = 1.0

var _chaleur_douce: float = 1.0
var _bruit := FastNoiseLite.new()

@onready var _lampe: OmniLight3D = $Lanterne/Lampe
@onready var _flamme: MeshInstance3D = $Lanterne/Flamme
@onready var _energie: float = _lampe.light_energy


func _ready() -> void:
	_bruit.seed = 11
	_bruit.frequency = 0.22
	_bruit.fractal_octaves = 4
	_former_congeres()
	RenderingServer.global_shader_parameter_set("position_lampe", _lampe.global_position)


func _process(delta: float) -> void:
	var t: float = Time.get_ticks_msec() * 0.001
	var v: float = 1.0 + _bruit.get_noise_1d(t * 22.0) * 0.16 + _bruit.get_noise_1d(t * 6.0 + 50.0) * 0.12
	_chaleur_douce = lerpf(_chaleur_douce, chaleur, 1.0 - exp(-delta * 4.0))
	var vive: float = lerpf(0.3, 1.0, smoothstep(0.0, 0.6, _chaleur_douce))
	_lampe.light_energy = _energie * v * vive
	_flamme.scale = Vector3(1.0, v, 1.0) * lerpf(0.5, 1.0, vive)
	RenderingServer.global_shader_parameter_set("chaleur_lampe", vive)


func _former_congeres() -> void:
	const PAS_X: int = 140
	const PAS_Z: int = 110
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	for j: int in PAS_Z + 1:
		for i: int in PAS_X + 1:
			var x: float = lerpf(-15.0, 15.0, float(i) / PAS_X)
			var z: float = lerpf(-13.0, 9.0, float(j) / PAS_Z)
			st.set_uv(Vector2(x, z) * 0.4)
			st.add_vertex(Vector3(x, _hauteur(x, z), z))
	for j: int in PAS_Z:
		for i: int in PAS_X:
			var a: int = j * (PAS_X + 1) + i
			for v: int in [a, a + 1, a + PAS_X + 1, a + 1, a + PAS_X + 2, a + PAS_X + 1]:
				st.add_index(v)
	st.generate_normals()
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = matiere_neige
	add_child(m)


## Plat au milieu (la glace du lac), puis la neige monte vers les bords.
func _hauteur(x: float, z: float) -> float:
	var d: float = Vector2(x / lac.x, (z - 0.1) / lac.y).length() + _bruit.get_noise_2d(x, z) * 0.55
	var bord: float = smoothstep(0.95, 1.9, d)
	var colline: float = maxf(d - 2.0, 0.0) * (0.3 + 0.25 * _bruit.get_noise_2d(x * 0.4 + 40.0, z * 0.4))
	return -0.12 + bord * (0.34 + 0.22 * _bruit.get_noise_2d(x * 1.6, z * 1.6 + 20.0)) + colline * 0.75
