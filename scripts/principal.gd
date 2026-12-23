extends Node3D
## Le chef d'orchestre : il relie la souris, le piolet, les blocs, la manche, les effets et les sons.

const ATTENTE_RESULTAT_MAX: float = 4.0  ## Au cas où une pièce traînerait en route.

@export var frappe: ReglagesFrappe

var _bouton_tenu: bool = false
var _coup_en_attente: bool = false
var _clic_au_sol: bool = false
var _frappe_un_bloc: bool = false
var _souris := Vector2.ZERO
var _fin_ralenti: int = 0
var _fin_arret: int = 0
var _attente_resultat: float = -1.0

@onready var _champ: Champ = $Champ
@onready var _manche: Manche = $Manche
@onready var _affichage: Affichage = $Affichage
@onready var _decor: Decor = $Decor
@onready var _piolet: Piolet = $Piolet
@onready var _camera: CameraJeu = $Camera
@onready var _eclats: Eclats = $Effets
@onready var _pieces: Pieces = $PiecesLibres
@onready var _sons: Sons = $Sons


func _ready() -> void:
	_souris = get_viewport().get_visible_rect().size * Vector2(0.52, 0.5)
	_piolet.impact.connect(_sur_impact)
	for bloc: Bloc in _champ.blocs:
		bloc.morceau_detache.connect(_sur_morceau.bind(bloc))
		bloc.pieces_liberees.connect(_sur_pieces.bind(bloc))
		bloc.pose_au_sol.connect(_sur_bloc_pose.bind(bloc))
		bloc.casse.connect(_sur_casse.bind(bloc))
	_pieces.piece_tinte.connect(func(_p: Vector3) -> void: _sons.piece_tinte())
	_pieces.piece_rangee.connect(_sur_piece_rangee)
	_manche.record_battu.connect(_sur_record_battu)
	_manche.plus_d_energie.connect(_sur_plus_d_energie)
	_affichage.rejouer.connect(_commencer)
	_commencer()


func _commencer() -> void:
	_attente_resultat = -1.0
	_coup_en_attente = false
	_bouton_tenu = false
	_pieces.vider_caisse()
	_manche.preparer()
	_affichage.debut(_manche.record)
	_champ.remplir()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_souris = (event as InputEventMouse).position
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_appuyer(event.is_pressed())
	elif event.is_action("ui_accept") and not event.is_echo():
		_appuyer(event.is_pressed())


func _appuyer(enfonce: bool) -> void:
	_bouton_tenu = enfonce
	if enfonce:
		_coup_en_attente = true
		_clic_au_sol = not _viser().has("bloc")


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_bouton_tenu = false


func _process(delta: float) -> void:
	_regler_temps()
	var visee: Dictionary = _viser() if _manche.peut_frapper() else {}
	if visee.is_empty():
		_coup_en_attente = false
		_affichage.cacher_bloc_vise()
	else:
		var sur_bloc: bool = visee.has("bloc")
		if sur_bloc:
			_piolet.viser(visee["point"], (visee["bloc"] as Bloc).dehors(visee["point"]))
			_montrer_bloc_vise(visee["bloc"])
		else:
			_piolet.viser(visee["point"], visee["normale"], Piolet.PENTE_SOL)
			_affichage.cacher_bloc_vise()
			# Par terre, un clic donne un seul coup. Sinon, garder le bouton enfoncé
			# viderait l'énergie dans le vide dès qu'un bloc casse.
			_coup_en_attente = _coup_en_attente and _clic_au_sol
		if (_coup_en_attente or (_bouton_tenu and sur_bloc)) and _piolet.frapper():
			_coup_en_attente = false
			_frappe_un_bloc = sur_bloc
			_sons.souffle_piolet()
	if _manche.peut_frapper():
		_affichage.montrer_energie(_manche.energie, _manche.part_energie())
		_decor.chaleur = _manche.part_energie()
	_attendre_resultat(delta)


## Le bloc sous la souris, sinon le sol.
func _viser() -> Dictionary:
	var origine: Vector3 = _camera.project_ray_origin(_souris)
	var direction: Vector3 = _camera.project_ray_normal(_souris)
	var bloc: Dictionary = _champ.viser(origine, direction)
	return bloc if not bloc.is_empty() else _decor.viser_sol(origine, direction)


func _montrer_bloc_vise(bloc: Bloc) -> void:
	_affichage.montrer_bloc_vise(_souris, ceili(float(bloc.vie) / frappe.degats), bloc.pieces_restantes())


func _sur_impact() -> void:
	var visee: Dictionary = _viser()
	if visee.is_empty() or not _manche.peut_frapper():
		return
	if not visee.has("bloc"):
		_taper_le_sol(visee["point"], visee["neige"])
		return
	var bloc: Bloc = visee["bloc"]
	var point: Vector3 = visee["point"]
	var normale: Vector3 = visee["normale"]
	var critique: bool = randf() < frappe.critique
	var degats: int = frappe.degats * (frappe.multiplicateur_critique if critique else 1)
	var force: float = 1.6 if critique else 1.0
	var sens := Vector3(-0.55, 0.0, -0.8)
	_sons.coup(bloc.usure(), critique, bloc.reglages.ampleur())
	_eclats.gerbe(point, normale, roundi(frappe.eclats_par_coup * force), force)
	_eclats.poudre(point, normale, force)
	_eclats.flash(point + normale * 0.35, 1.6 * force)
	_camera.secouer(0.42 * force * frappe.secousse, sens)
	_piolet.secouer(force)
	_arreter_temps(frappe.arret_impact * force)
	bloc.encaisser(point, degats, sens)
	_manche.coup_porte()


func _taper_le_sol(point: Vector3, neige: bool) -> void:
	_sons.coup_sol(neige)
	_eclats.poudre(point, Vector3.UP, 1.3 if neige else 0.7)
	if not neige:
		_eclats.gerbe(point, Vector3.UP, roundi(frappe.eclats_par_coup * 0.6), 0.8)
		_decor.marquer(point)
	_camera.secouer(0.25 * frappe.secousse, Vector3(0.0, -0.8, 0.0))
	_piolet.secouer(0.6)
	# Si la souris a glissé d'un bloc pendant le geste, ce coup raté est offert.
	if not _frappe_un_bloc:
		_manche.coup_porte(true)


func _sur_morceau(maillage: ArrayMesh, points: PackedVector3Array, ou: Transform3D, final: bool, bloc: Bloc) -> void:
	var pied: Vector3 = bloc.global_position
	var ampleur: float = bloc.reglages.ampleur()
	var origine: Vector3 = pied + Vector3(0.0, 0.6 * ampleur, 0.0) if final else Vector3(pied.x, ou.origin.y - 0.1, pied.z - 0.2)
	_eclats.morceau(maillage, points, ou, origine, (3.4 if final else 1.9) * lerpf(0.75, 1.0, ampleur))
	if not final:
		_sons.morceau()
		_eclats.gerbe(ou.origin, ((ou.origin - pied) * Vector3(1, 0, 1)).normalized(), 10, 0.8, 1.2)


func _sur_pieces(positions: PackedVector3Array, bloc: Bloc) -> void:
	_pieces.jaillir(positions, bloc.global_position, 1.0 if bloc.actif else 1.5)


## Plus le bloc est gros, plus sa casse est spectaculaire.
func _sur_casse(centre: Vector3, bloc: Bloc) -> void:
	var a: float = bloc.reglages.ampleur()
	_sons.casse(a)
	_eclats.gerbe(centre, Vector3.UP, roundi(110 * a * a), 1.45 * lerpf(0.7, 1.0, a), 1.5 * a)
	_eclats.poudre(centre, Vector3.UP, 2.4 * a)
	_eclats.poudre(centre + Vector3(0.2, -0.4, 0.3) * a, Vector3.BACK, 2.0 * a)
	_eclats.poudre(centre + Vector3(-0.3, 0.3, 0.2) * a, Vector3(-0.5, 0.5, 0.5), 2.6 * a)
	_eclats.flash(centre + Vector3(0, 0.3, 0.9), 6.0 * a)
	_camera.secouer(a * frappe.secousse, Vector3(0, -0.5, 0.6))
	_camera.coup_de_zoom(3.0 * a * a)
	var ralenti: float = frappe.ralenti_casse * clampf((a - 0.45) / 0.55, 0.0, 1.3)
	_fin_ralenti = maxi(_fin_ralenti, Time.get_ticks_msec() + roundi(ralenti * 1000.0))


func _sur_bloc_pose(bloc: Bloc) -> void:
	var a: float = bloc.reglages.ampleur()
	_sons.arrivee_bloc(a)
	_eclats.anneau(bloc.global_position, a)
	_camera.secouer(0.4 * a * a * frappe.secousse, Vector3(0, -1.0, 0))


func _sur_piece_rangee(rang: int) -> void:
	_sons.piece_rangee(rang)
	_manche.piece_gagnee()
	_affichage.montrer_pieces(_manche.pieces)


func _sur_record_battu() -> void:
	_sons.record_battu()
	_affichage.record_battu()


func _sur_plus_d_energie() -> void:
	_champ.fermer()
	_affichage.dernieres_pieces()
	_decor.chaleur = 0.0
	_sons.plus_d_energie()
	_attente_resultat = 0.0


## L'énergie est à zéro : on laisse les dernières pièces tomber avant d'annoncer le résultat.
func _attendre_resultat(delta: float) -> void:
	if _attente_resultat < 0.0:
		return
	_attente_resultat += delta
	if _attente_resultat < 0.6 or (_pieces.en_vol() > 0 and _attente_resultat < ATTENTE_RESULTAT_MAX):
		return
	_attente_resultat = -1.0
	_bouton_tenu = false
	var nouveau_record: bool = _manche.faire_les_comptes()
	_sons.resultat(nouveau_record)
	_decor.chaleur = 1.0  # la lanterne se ravive, prête pour la suite
	_affichage.resultat(_manche.pieces, _manche.record, nouveau_record)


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
