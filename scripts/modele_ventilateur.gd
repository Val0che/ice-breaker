class_name ModeleVentilateur
extends ModeleOutil
## Sculpte le ventilateur : une cage ronde bleue, quatre pales qui s'emballent quand il souffle, et des traits de vent.

@export var bleu: Material
@export var pales: Material
@export var blanc: Material

const Y: float = 0.55
const RAYON: float = 0.6
const PORTEE: float = 0.95

var _helice := Node3D.new()
var _tour: float = 3.0
var _depuis: float = 10.0
var _vent := CPUParticles3D.new()


func _sculpter() -> void:
	# Il souffle de loin, depuis la droite : rien ne touche la glace.
	contact = Vector3(0.0, Y, -PORTEE)
	dessus = Vector3(0.95, 0.5, 0.75)
	vers_manche = Vector3(0.35, -1.0, 0.25)
	main = contact
	recul = Vector3(0.0, 0.0, 0.05)
	cap_mur = PI
	# Le manche et le moteur.
	_tuyau([Vector3(0, -1.0, 0.02), Vector3(0, -0.98, 0.02), Vector3(0, -0.85, 0.02), Vector3(0, -0.4, 0.02), Vector3(0, -0.05, 0.02)],
		[Vector2(0.05, 0.05), Vector2(0.09, 0.09), Vector2(0.085, 0.085), Vector2(0.065, 0.065), Vector2(0.06, 0.06)], bleu)
	_tuyau([Vector3(0, -0.72, 0.02), Vector3(0, -0.7, 0.02), Vector3(0, -0.4, 0.02), Vector3(0, -0.38, 0.02)],
		[Vector2(0.07, 0.07), Vector2(0.09, 0.09), Vector2(0.082, 0.082), Vector2(0.066, 0.066)], blanc)
	_tuyau([Vector3(0, Y, 0.3), Vector3(0, Y, 0.27), Vector3(0, Y, 0.1), Vector3(0, Y, 0.05)],
		[Vector2(0.09, 0.09), Vector2(0.15, 0.15), Vector2(0.17, 0.17), Vector2(0.12, 0.12)], bleu)
	# La cage : deux gros anneaux, des anneaux fins et des rayons.
	for z: float in [-0.13, 0.13]:
		_anneau(RAYON, 0.035, z, bleu)
		_anneau(RAYON * 0.62, 0.011, z * 1.25, blanc)
		for k: int in 8:
			var a: float = TAU * k / 8.0 + 0.2
			var d := Vector3(cos(a), sin(a), 0.0)
			var fin := Vector2(0.011, 0.011)
			_tuyau([Vector3(0, Y, z * 1.35) + d * 0.1, Vector3(0, Y, z * 1.25) + d * RAYON * 0.62, Vector3(0, Y, z) + d * RAYON], [fin, fin, fin], blanc)
	# L'hélice.
	_helice.position = Vector3(0, Y, 0)
	_tete.add_child(_helice)
	_tuyau([Vector3(0, 0, 0.09), Vector3(0, 0, -0.09), Vector3(0, 0, -0.15)],
		[Vector2(0.11, 0.11), Vector2(0.11, 0.11), Vector2(0.04, 0.04)], bleu, _helice)
	for k: int in 4:
		var pale := Node3D.new()
		pale.rotation = Vector3(0.0, 0.0, TAU * k / 4.0)
		_helice.add_child(pale)
		var tordue := Node3D.new()
		tordue.rotation.y = 0.5
		pale.add_child(tordue)
		_tuyau([Vector3(0, 0.07, 0), Vector3(0.02, 0.2, 0), Vector3(0.05, 0.38, 0), Vector3(0.05, 0.5, 0), Vector3(0.04, 0.54, 0)],
			[Vector2(0.05, 0.02), Vector2(0.12, 0.016), Vector2(0.17, 0.013), Vector2(0.12, 0.01), Vector2(0.03, 0.006)], pales, tordue)
	_preparer_vent()


func _anneau(rayon: float, gros: float, z: float, matiere: Material) -> void:
	var tour := TorusMesh.new()
	tour.inner_radius = rayon - gros
	tour.outer_radius = rayon + gros
	tour.rings = 48
	tour.ring_segments = 12
	var support := Node3D.new()
	support.position = Vector3(0, Y, z)
	support.rotation.x = PI * 0.5
	_tete.add_child(support)
	_ajouter(tour, matiere, support)


func _preparer_vent() -> void:
	var trait_de_vent := BoxMesh.new()
	trait_de_vent.size = Vector3(0.012, 0.3, 0.012)
	var matiere := StandardMaterial3D.new()
	matiere.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	matiere.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	matiere.no_depth_test = true
	matiere.vertex_color_use_as_albedo = true
	_vent.mesh = trait_de_vent
	_vent.material_override = matiere
	_vent.color = Color(0.65, 0.92, 1.0, 0.5)
	_vent.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_vent.emitting = false
	_vent.amount = 22
	_vent.lifetime = 0.28
	_vent.position = Vector3(0, Y, -0.2)
	_vent.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_vent.emission_sphere_radius = 0.4
	_vent.direction = Vector3(0, 0, -1)
	_vent.spread = 5.0
	_vent.gravity = Vector3.ZERO
	_vent.initial_velocity_min = 3.5
	_vent.initial_velocity_max = 5.5
	_vent.particle_flag_align_y = true
	add_child(_vent)


func ecraser(_force: float) -> void:
	_depuis = 0.0


func _process(delta: float) -> void:
	_depuis += delta
	var souffle: bool = _depuis < 0.25
	_tour = lerpf(_tour, 26.0 if souffle else 3.0, 1.0 - exp(-delta * (12.0 if souffle else 2.5)))
	_helice.rotate_z(_tour * delta)
	_vent.emitting = souffle
