class_name Eclats
extends Node3D
## Tout ce qui vole : éclats de glace, gros morceaux, poudre blanche, éclair de lumière.

const NOMBRE: int = 320

var _pos: PackedVector3Array
var _vit: PackedVector3Array
var _axe: PackedVector3Array
var _tour: PackedFloat32Array
var _age: PackedFloat32Array
var _grosseur: PackedFloat32Array
var _suivant: int = 0
var _poudre_suivante: int = 0
var _gerbes: Array[CPUParticles3D] = []  ## Les étincelles de couleur.
var _gerbe_suivante: int = 0

@onready var _rendu: MultiMeshInstance3D = $Eclats
@onready var _poudres: Array[Node] = $Poudres.get_children()
@onready var _anneau: CPUParticles3D = $Anneau
@onready var _flash: OmniLight3D = $Flash
@onready var _matiere_morceau: ShaderMaterial = preload("res://reglages/matiere_eclat.tres")


func _ready() -> void:
	_pos.resize(NOMBRE)
	_vit.resize(NOMBRE)
	_axe.resize(NOMBRE)
	_tour.resize(NOMBRE)
	_age.resize(NOMBRE)
	_grosseur.resize(NOMBRE)
	_preparer_etincelles()
	var mm: MultiMesh = _rendu.multimesh
	mm.mesh = _maillage_eclat()
	mm.instance_count = NOMBRE
	for i: int in NOMBRE:
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))


## Gerbe d'éclats qui part du point frappé, dans le sens « normale ».
func gerbe(point: Vector3, normale: Vector3, nombre: int, force: float, taille: float = 1.0) -> void:
	point = to_local(point)
	for k: int in nombre:
		var i: int = _suivant
		_suivant = (_suivant + 1) % NOMBRE
		var dispersion := Vector3(randf_range(-1, 1), randf_range(-0.5, 1.2), randf_range(-1, 1))
		var sens: Vector3 = (normale + dispersion * 0.8 + Vector3.UP * 0.5).normalized()
		_pos[i] = point + dispersion * 0.05 * force
		_vit[i] = sens * randf_range(1.2, 5.2) * force
		_axe[i] = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized()
		_tour[i] = randf_range(-16, 16)
		_age[i] = randf_range(0.7, 1.5)
		# Beaucoup de petits, quelques gros.
		_grosseur[i] = lerpf(0.4, 2.0, pow(randf(), 2.5)) * taille


func poudre(point: Vector3, normale: Vector3, force: float) -> void:
	var p: CPUParticles3D = _poudres[_poudre_suivante]
	_poudre_suivante = (_poudre_suivante + 1) % _poudres.size()
	p.global_position = point
	p.direction = (normale + Vector3.UP * 0.4).normalized()
	p.initial_velocity_min = 0.4 * force
	p.initial_velocity_max = 2.4 * force
	p.scale_amount_min = 0.35 * force
	p.scale_amount_max = 1.1 * force
	p.restart()


func _preparer_etincelles() -> void:
	var grain := SphereMesh.new()
	grain.radius = 0.028
	grain.height = 0.056
	grain.radial_segments = 6
	grain.rings = 3
	var matiere := StandardMaterial3D.new()
	matiere.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	matiere.vertex_color_use_as_albedo = true
	var fonte := Curve.new()
	fonte.add_point(Vector2(0, 1))
	fonte.add_point(Vector2(1, 0))
	for i: int in 4:
		var p := CPUParticles3D.new()
		p.mesh = grain
		p.material_override = matiere
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		p.emitting = false
		p.one_shot = true
		p.explosiveness = 1.0
		p.lifetime = 0.6
		p.spread = 55.0
		p.gravity = Vector3(0, -7, 0)
		p.scale_amount_min = 0.4
		p.scale_amount_max = 1.3
		p.scale_amount_curve = fonte
		add_child(p)
		_gerbes.append(p)


## Des étincelles de la couleur de l'outil.
func etincelles(point: Vector3, normale: Vector3, nombre: int, couleur: Color, force: float) -> void:
	if nombre <= 0:
		return
	var p: CPUParticles3D = _gerbes[_gerbe_suivante]
	_gerbe_suivante = (_gerbe_suivante + 1) % _gerbes.size()
	p.amount = nombre
	p.color = couleur
	p.global_position = point
	p.direction = (normale + Vector3.UP * 0.8).normalized()
	p.initial_velocity_min = 1.5 * force
	p.initial_velocity_max = 4.5 * force
	p.restart()


func anneau(point: Vector3, taille: float) -> void:
	_anneau.global_position = point + Vector3.UP * 0.12
	_anneau.scale = Vector3.ONE * taille
	_anneau.restart()


func flash(point: Vector3, energie: float, couleur: Color = Color(0.6, 0.85, 1.0)) -> void:
	_flash.light_color = couleur
	_flash.global_position = point
	_flash.light_energy = energie


## Un vrai morceau du bloc qui se détache : il tombe, rebondit, roule et fond.
func morceau(maillage: ArrayMesh, points: PackedVector3Array, ou: Transform3D, origine: Vector3, force: float) -> void:
	var corps := RigidBody3D.new()
	corps.mass = 1.0
	corps.collision_layer = 2
	corps.collision_mask = 3
	corps.gravity_scale = 1.7
	corps.top_level = true  # il vole tout seul, sans suivre la banquise
	var physique := PhysicsMaterial.new()
	physique.bounce = 0.25
	physique.friction = 0.35
	corps.physics_material_override = physique
	var forme := ConvexPolygonShape3D.new()
	var reduits := PackedVector3Array()
	for p: Vector3 in points:
		reduits.append(p * 0.9)
	forme.points = reduits
	var collision := CollisionShape3D.new()
	collision.shape = forme
	corps.add_child(collision)
	var rendu := MeshInstance3D.new()
	rendu.mesh = maillage
	rendu.material_override = _matiere_morceau
	rendu.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	corps.add_child(rendu)
	add_child(corps)
	corps.global_transform = ou
	var fuite: Vector3 = (ou.origin - origine + Vector3(0, 0.15, 0.12)).normalized()
	corps.linear_velocity = (fuite * randf_range(0.7, 1.3) + Vector3.UP * randf_range(0.3, 0.8)) * force
	corps.angular_velocity = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 3.0 * force
	var fin: Tween = corps.create_tween()
	fin.tween_interval(randf_range(0.55, 1.25))
	fin.tween_property(rendu, "scale", Vector3.ONE * 0.01, 0.45).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	fin.tween_callback(corps.queue_free)


func _process(delta: float) -> void:
	_flash.light_energy *= exp(-delta * 13.0)
	var mm: MultiMesh = _rendu.multimesh
	for i: int in NOMBRE:
		if _age[i] <= 0.0:
			continue
		_age[i] -= delta
		_vit[i].y -= 13.0 * delta
		_pos[i] += _vit[i] * delta
		if _pos[i].y < 0.03:
			_pos[i].y = 0.03
			_vit[i] *= Vector3(0.6, -0.34, 0.6)
			_tour[i] *= 0.5
		var s: float = maxf(_grosseur[i] * clampf(_age[i] * 3.5, 0.0, 1.0), 0.0001)
		mm.set_instance_transform(i, Transform3D(Basis(_axe[i], _age[i] * _tour[i]).scaled(Vector3.ONE * s), _pos[i]))


func _maillage_eclat() -> ArrayMesh:
	var p: Array[Vector3] = [Vector3(-0.055, -0.02, 0.03), Vector3(0.06, -0.015, 0.02), Vector3(0.0, -0.02, -0.06), Vector3(0.015, 0.035, 0.005)]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for f: Array in [[0, 1, 2], [0, 3, 1], [1, 3, 2], [2, 3, 0]]:
		var a: Vector3 = p[f[0]]
		var b: Vector3 = p[f[1]]
		var c: Vector3 = p[f[2]]
		var n: Vector3 = (b - a).cross(c - a).normalized()
		if n.dot(a + b + c) < 0.0:
			n = -n
		else:
			var t: Vector3 = b
			b = c
			c = t
		st.set_normal(n)
		for v: Vector3 in [a, b, c]:
			st.add_vertex(v)
	return st.commit()
