class_name Eclair
extends MeshInstance3D
## L'éclair de la magicienne : un trait brisé qui saute de bloc en bloc, puis s'éteint.

const LARGEUR: float = 0.045
const DUREE: float = 0.22
const CRANS: int = 7

var _reste: float = 0.0
var _trace := ImmediateMesh.new()

@onready var _matiere: StandardMaterial3D = material_override


func _ready() -> void:
	mesh = _trace
	hide()


## Relie ces points, dans l'ordre.
func foudroyer(points: PackedVector3Array) -> void:
	var cote: Vector3 = get_viewport().get_camera_3d().global_basis.y * LARGEUR
	_trace.clear_surfaces()
	_trace.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i: int in points.size() - 1:
		for k: int in CRANS:
			var p: Vector3 = to_local(points[i].lerp(points[i + 1], float(k) / CRANS))
			if k > 0:
				p += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.14
			_trace.surface_add_vertex(p - cote)
			_trace.surface_add_vertex(p + cote)
	_trace.surface_add_vertex(to_local(points[-1]) - cote)
	_trace.surface_add_vertex(to_local(points[-1]) + cote)
	_trace.surface_end()
	_reste = DUREE
	show()


func _process(delta: float) -> void:
	if not visible:
		return
	_reste -= delta
	_matiere.albedo_color.a = clampf(_reste / DUREE, 0.0, 1.0)
	if _reste <= 0.0:
		hide()
