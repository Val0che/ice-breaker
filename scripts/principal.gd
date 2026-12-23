extends Node3D
## Le chef d'orchestre : il relie la souris, le piolet, le bloc, les effets et les sons.

@export var frappe: ReglagesFrappe

var _bouton_tenu: bool = false
var _coup_en_attente: bool = false
var _souris := Vector2.ZERO
var _fin_ralenti: int = 0
var _fin_arret: int = 0
var _dernier_impact := Vector3.ZERO

@onready var _bloc: Bloc = $Bloc
@onready var _piolet: Piolet = $Piolet
@onready var _camera: CameraJeu = $Camera
@onready var _eclats: Eclats = $Effets
@onready var _pieces: Pieces = $PiecesLibres
@onready var _sons: Sons = $Sons


func _ready() -> void:
	_souris = get_viewport().get_visible_rect().size * Vector2(0.52, 0.5)
	_piolet.impact.connect(_sur_impact)
	_bloc.morceau_detache.connect(_sur_morceau)
	_bloc.pieces_liberees.connect(_sur_pieces)
	_bloc.pose_au_sol.connect(_sur_bloc_pose)
	_bloc.casse.connect(_sur_casse)
	_pieces.piece_tinte.connect(func(_p: Vector3) -> void: _sons.piece_tinte())
	_pieces.piece_rangee.connect(_sons.piece_rangee)
	_bloc.nouveau()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_souris = (event as InputEventMouse).position
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_bouton_tenu = event.is_pressed()
		if _bouton_tenu:
			_coup_en_attente = true
	elif event.is_action("ui_accept") and not event.is_echo():
		_bouton_tenu = event.is_pressed()
		if _bouton_tenu:
			_coup_en_attente = true


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_bouton_tenu = false


func _process(_delta: float) -> void:
	_regler_temps()
	var visee: Dictionary = _viser()
	if not visee.is_empty() and _bloc.actif:
		_piolet.viser(visee["point"])
	if (_bouton_tenu or _coup_en_attente) and _bloc.actif and _piolet.frapper():
		_coup_en_attente = false
		_sons.souffle_piolet()


func _viser() -> Dictionary:
	return _bloc.viser(_camera.project_ray_origin(_souris), _camera.project_ray_normal(_souris))


func _sur_impact() -> void:
	var visee: Dictionary = _viser()
	if visee.is_empty() or not _bloc.actif:
		return
	var point: Vector3 = visee["point"]
	var normale: Vector3 = visee["normale"]
	_dernier_impact = point
	var critique: bool = randf() < frappe.critique
	var degats: int = frappe.degats * (frappe.multiplicateur_critique if critique else 1)
	var force: float = 1.6 if critique else 1.0
	var sens := Vector3(-0.55, 0.0, -0.8)
	_sons.coup(_bloc.usure(), critique)
	_eclats.gerbe(point, normale, roundi(frappe.eclats_par_coup * force), force)
	_eclats.poudre(point, normale, force)
	_eclats.flash(point + normale * 0.35, 1.6 * force)
	_camera.secouer(0.42 * force * frappe.secousse, sens)
	_piolet.secouer(force)
	_arreter_temps(frappe.arret_impact * force)
	_bloc.encaisser(point, degats, sens)


func _sur_morceau(maillage: ArrayMesh, points: PackedVector3Array, ou: Transform3D, final: bool) -> void:
	_eclats.morceau(maillage, points, ou, Vector3(0.0, 0.6, 0.0) if final else Vector3(0.0, ou.origin.y - 0.1, -0.2), 3.4 if final else 1.9)
	if not final:
		_sons.morceau()
		_eclats.gerbe(ou.origin, (ou.origin * Vector3(1, 0, 1)).normalized(), 10, 0.8, 1.2)


func _sur_pieces(positions: PackedVector3Array) -> void:
	_pieces.jaillir(positions, Vector3.ZERO, 1.0 if _bloc.actif else 1.5)


func _sur_casse(centre: Vector3) -> void:
	_sons.casse()
	_eclats.gerbe(centre, Vector3.UP, 110, 1.45, 1.5)
	_eclats.poudre(centre, Vector3.UP, 2.4)
	_eclats.poudre(centre + Vector3(0.2, -0.4, 0.3), Vector3.BACK, 2.0)
	_eclats.poudre(centre + Vector3(-0.3, 0.3, 0.2), Vector3(-0.5, 0.5, 0.5), 2.6)
	_eclats.flash(centre + Vector3(0, 0.3, 0.9), 6.0)
	_camera.secouer(1.0 * frappe.secousse, Vector3(0, -0.5, 0.6))
	_camera.coup_de_zoom(3.0)
	_fin_ralenti = Time.get_ticks_msec() + roundi(frappe.ralenti_casse * 1000.0)
	await get_tree().create_timer(frappe.attente_nouveau_bloc + frappe.ralenti_casse, true, false, true).timeout
	_bloc.nouveau()


func _sur_bloc_pose() -> void:
	_sons.arrivee_bloc()
	_eclats.anneau()
	_camera.secouer(0.6 * frappe.secousse, Vector3(0, -1.0, 0))


func _arreter_temps(duree: float) -> void:
	# Sur un ordinateur lent, une seule image dure déjà plus longtemps que l'arrêt.
	if Engine.get_frames_per_second() < 25.0:
		return
	_fin_arret = maxi(_fin_arret, Time.get_ticks_msec() + roundi(duree * 1000.0))


## Arrêt bref à l'impact, ralenti à la casse, vitesse normale sinon.
func _regler_temps() -> void:
	var maintenant: int = Time.get_ticks_msec()
	if maintenant < _fin_arret:
		Engine.time_scale = 0.04
	elif maintenant < _fin_ralenti:
		Engine.time_scale = 0.22
	else:
		Engine.time_scale = 1.0
