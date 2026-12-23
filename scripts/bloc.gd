class_name Bloc
extends Node3D
## Le bloc de glace : il encaisse les coups, se fissure, perd des morceaux, puis éclate.

signal morceau_detache(maillage: ArrayMesh, points: PackedVector3Array, position_monde: Transform3D, final: bool)
signal pieces_liberees(positions: PackedVector3Array)
signal pose_au_sol
signal casse(centre: Vector3)

const HAUTEUR_CHUTE: float = 5.5

@export var reglages: ReglagesBloc

var vie: int = 0
var actif: bool = false

var _forme: FormeBloc
var _degats: PackedFloat32Array
var _degats_affiches: PackedFloat32Array
var _pieces: Array[Dictionary] = []
var _hasard := RandomNumberGenerator.new()
var _impact := Vector4.ZERO
var _penche := Vector3.ZERO
var _vitesse_penche := Vector3.ZERO
var _ecrase: float = 0.0
var _vitesse_ecrase: float = 0.0
var _chute: float = 0.0
var _vitesse_chute: float = 0.0
var _chaleur: float = 0.0

@onready var _glace: MeshInstance3D = $Glace
@onready var _rendu_pieces: MultiMeshInstance3D = $Pieces
@onready var _matiere: ShaderMaterial = _glace.material_override


func _ready() -> void:
	_hasard.randomize()


## Fabrique un bloc tout neuf et le laisse tomber du ciel.
func nouveau() -> void:
	vie = reglages.vie
	_forme = FormeBloc.new(reglages.taille, reglages.morceaux, _hasard)
	_degats.resize(_forme.morceaux.size())
	_degats.fill(0.0)
	_degats_affiches = _degats.duplicate()
	_cacher_pieces()
	_glace.mesh = _forme.maillage_debout()
	var plans: Array[Vector4] = []
	for p: Plane in _forme.plans:
		plans.append(Vector4(p.normal.x, p.normal.y, p.normal.z, p.d))
	_matiere.set_shader_parameter("nb_plans", plans.size())
	plans.resize(FormeBloc.MAX_PLANS)
	_matiere.set_shader_parameter("plans", plans)
	_matiere.set_shader_parameter("nb_graines", _forme.morceaux.size())
	_matiere.set_shader_parameter("couleur", reglages.couleur)
	_matiere.set_shader_parameter("opacite", reglages.opacite)
	_impact = Vector4.ZERO
	_chaleur = 0.0
	_penche = Vector3.ZERO
	_vitesse_penche = Vector3.ZERO
	_ecrase = 0.0
	_vitesse_ecrase = 0.0
	_chute = HAUTEUR_CHUTE
	_vitesse_chute = -3.0
	_envoyer_graines()
	visible = true
	_animer(0.0)


## Où le rayon de la souris touche la glace. Si on vise à côté, on ramène le coup sur le bloc.
func viser(origine: Vector3, direction: Vector3) -> Dictionary:
	if _forme == null or not visible:
		return {}
	var vers_local: Transform3D = global_transform.affine_inverse()
	var o: Vector3 = vers_local * origine
	var d: Vector3 = (vers_local.basis * direction).normalized()
	var r: Dictionary = _forme.toucher(o, d)
	if r.is_empty():
		# À côté du bloc, ou dans un trou : on glisse vers le morceau debout le plus proche.
		var proche := Vector3.ZERO
		var record: float = INF
		for m: FormeBloc.Morceau in _forme.morceaux:
			var ecart: float = (m.centre - o).cross(d).length()
			if m.present and ecart < record:
				record = ecart
				proche = m.centre
		var vers_morceau: Vector3 = (proche - o).normalized()
		for essai: int in range(1, 11):
			r = _forme.toucher(o, d.slerp(vers_morceau, essai / 10.0))
			if not r.is_empty():
				break
	if not r.is_empty():
		return {"point": global_transform * (r["point"] as Vector3), "normale": (global_basis * (r["normale"] as Vector3)).normalized()}
	return {}


## Encaisse un coup. Renvoie vrai si le bloc vient de casser.
func encaisser(point: Vector3, degats: int, direction: Vector3) -> bool:
	if not actif:
		return false
	vie = maxi(vie - degats, 0)
	var ici: Vector3 = to_local(point)
	var usure: float = 1.0 - float(vie) / reglages.vie
	_impact = Vector4(ici.x, ici.y, ici.z, 1.0 + 0.35 * (degats - 1))
	for i: int in _degats.size():
		var distance: float = _forme.morceaux[i].centre.distance_to(ici)
		var local: float = (0.42 + 0.12 * degats) * exp(-distance * distance * 3.2)
		_degats[i] = clampf(maxf(_degats[i] + local, usure * 0.55), 0.0, 1.0)
	_vitesse_penche += Vector3(direction.z, 0.0, -direction.x) * (0.9 + 0.35 * degats)
	_vitesse_ecrase -= 1.5 + 0.5 * degats
	if vie == 0:
		_eclater()
		return true
	_perdre_morceaux(ici, usure)
	return false


func usure() -> float:
	return 1.0 - float(vie) / reglages.vie


func _process(delta: float) -> void:
	if visible:
		_animer(delta)


func _animer(delta: float) -> void:
	if _chute > 0.0:
		_vitesse_chute -= 26.0 * delta
		_chute += _vitesse_chute * delta
		if _chute <= 0.0:
			_chute = 0.0
			_vitesse_ecrase = -4.5
			actif = true
			pose_au_sol.emit()
	# Deux ressorts : le bloc penche sous le coup et s'écrase un peu, puis revient.
	# On avance par tout petits pas : si l'image saccade, un ressort calculé d'un
	# seul coup s'emballe et le bloc disparaît.
	var reste: float = minf(delta, 0.1)
	while reste > 0.0:
		var pas: float = minf(reste, 1.0 / 120.0)
		reste -= pas
		_vitesse_penche += (-_penche * 520.0 - _vitesse_penche * 17.0) * pas
		_penche += _vitesse_penche * pas
		_vitesse_ecrase += (-_ecrase * 620.0 - _vitesse_ecrase * 18.0) * pas
		_ecrase += _vitesse_ecrase * pas
	position.y = _chute
	basis = Basis.from_euler(_penche).scaled(Vector3(1.0 - _ecrase * 0.5, 1.0 + _ecrase, 1.0 - _ecrase * 0.5))
	_impact.w *= exp(-delta * 9.0)
	_chaleur = lerpf(_chaleur, smoothstep(0.55, 1.0, usure()), 1.0 - exp(-delta * 8.0))
	_matiere.set_shader_parameter("impact", _impact)
	_matiere.set_shader_parameter("rouge", _chaleur * (0.8 + 0.2 * sin(Time.get_ticks_msec() * 0.012)))
	for i: int in _degats.size():
		_degats_affiches[i] = lerpf(_degats_affiches[i], _degats[i], 1.0 - exp(-delta * 22.0))
	_envoyer_graines()


func _envoyer_graines() -> void:
	var g: Array[Vector4] = []
	for i: int in _forme.morceaux.size():
		var m: FormeBloc.Morceau = _forme.morceaux[i]
		g.append(Vector4(m.graine.x, m.graine.y, m.graine.z, _degats_affiches[i] if m.present else -1.0))
	g.resize(28)
	_matiere.set_shader_parameter("graines", g)


func _centre_debout() -> Vector3:
	var somme := Vector3.ZERO
	var n: int = 0
	for m: FormeBloc.Morceau in _forme.morceaux:
		if m.present:
			somme += m.centre
			n += 1
	return somme / maxi(n, 1)


func _perdre_morceaux(ici: Vector3, usure_actuelle: float) -> void:
	var total: int = _forme.morceaux.size()
	var voulus: int = floori(usure_actuelle * total * reglages.part_avant_casse)
	var tombes: int = 0
	for m: FormeBloc.Morceau in _forme.morceaux:
		if not m.present:
			tombes += 1
	var change: bool = false
	while tombes < voulus:
		var choix: int = -1
		var record: float = INF
		for i: int in total:
			var m: FormeBloc.Morceau = _forme.morceaux[i]
			if not m.present or not _forme.est_expose(i):
				continue
			# On préfère les morceaux proches du coup et plutôt en hauteur.
			var note: float = m.centre.distance_to(ici) - m.centre.y * 0.25
			if note < record:
				record = note
				choix = i
		if choix < 0:
			break
		_detacher(choix, false)
		tombes += 1
		change = true
	for i: int in _forme.isoles():
		_detacher(i, false)
		change = true
	if change:
		_glace.mesh = _forme.maillage_debout()


func _detacher(i: int, final: bool) -> void:
	var m: FormeBloc.Morceau = _forme.morceaux[i]
	m.present = false
	var ou: Transform3D = global_transform * Transform3D(Basis.IDENTITY, m.centre)
	morceau_detache.emit(_forme.maillage_morceau(i), _forme.points_morceau(i), ou.orthonormalized(), final)
	var libres := PackedVector3Array()
	for k: int in _pieces.size():
		if _pieces[k]["morceau"] == i:
			libres.append(global_transform * (_pieces[k]["place"] as Transform3D).origin)
			_rendu_pieces.multimesh.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
	if not libres.is_empty():
		pieces_liberees.emit(libres)


func _eclater() -> void:
	actif = false
	var centre: Vector3 = to_global(_centre_debout())
	for i: int in _forme.morceaux.size():
		if _forme.morceaux[i].present:
			_detacher(i, true)
	visible = false
	casse.emit(centre)


## Répartit les pièces dans les morceaux, plutôt au cœur du bloc.
func _cacher_pieces() -> void:
	_pieces.clear()
	var mm: MultiMesh = _rendu_pieces.multimesh
	mm.instance_count = reglages.pieces
	var coeur := Vector3(0.0, reglages.taille.y * 0.5, 0.0)
	var ordre: Array = range(_forme.morceaux.size())
	ordre.sort_custom(func(a: int, b: int) -> bool:
		return _forme.morceaux[a].centre.distance_to(coeur) < _forme.morceaux[b].centre.distance_to(coeur))
	for k: int in reglages.pieces:
		var i: int = ordre[k % ceili(ordre.size() * 0.75)]
		var ecart := Vector3(_hasard.randf_range(-1, 1), _hasard.randf_range(-1, 1), _hasard.randf_range(-1, 1)) * 0.07
		var b := Basis.from_euler(Vector3(_hasard.randf_range(0.7, 2.4), _hasard.randf_range(0, TAU), _hasard.randf_range(-0.8, 0.8)))
		var place := Transform3D(b, _forme.morceaux[i].centre * 0.94 + Vector3(0, 0.05, 0) + ecart)
		_pieces.append({"morceau": i, "place": place})
		mm.set_instance_transform(k, place)
