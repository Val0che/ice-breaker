class_name Aventurier
extends Node3D
## Un aventurier : figé dans son bloc de glace, puis libre. Il bondit alors de bloc en bloc et frappe avec toi.

## Son arme touche ce bloc.
signal frappe(bloc: Bloc)

enum Etat { ABSENT, GELE, FETE, ATTEND, BOND, COUP }

const DUREE_FETE: float = 1.1
const VITESSE_BOND: float = 6.5
const INSTANT_COUP: float = 0.3  ## Entre le début du geste et l'impact.
const GEL := Color(0.75, 0.9, 1.0)

@export var champ: Champ

var _reglages: ReglagesAventurier
var _etat: Etat = Etat.ABSENT
var _temps: float = 0.0
var _modele: Node3D
var _anim: AnimationPlayer
var _matieres: Array[StandardMaterial3D] = []
var _cible: Bloc
var _depart := Vector3.ZERO
var _arrivee := Vector3.ZERO
var _touche: bool = false


## Place l'aventurier dans le grand bloc, figé en plein geste.
func geler(qui: ReglagesAventurier) -> void:
	partir()
	_reglages = qui
	_modele = qui.modele.instantiate()
	_modele.scale = Vector3.ONE * qui.echelle
	add_child(_modele)
	_anim = _modele.find_child("AnimationPlayer", true, false)
	for nom: String in ["Idle", "Running_A"]:
		_anim.get_animation(nom).loop_mode = Animation.LOOP_LINEAR
	_matieres.clear()
	for m: MeshInstance3D in _modele.find_children("*", "MeshInstance3D", true, false):
		var matiere: StandardMaterial3D = m.get_active_material(0).duplicate()
		matiere.roughness = 0.8
		m.material_override = matiere
		_matieres.append(matiere)
	_teinter(GEL)
	_anim.play("1H_Melee_Attack_Chop")
	_anim.seek(0.35, true)
	_anim.pause()
	_etat = Etat.GELE


func partir() -> void:
	_etat = Etat.ABSENT
	_cible = null
	if _modele != null:
		_modele.queue_free()
		_modele = null


func est_gele() -> bool:
	return _etat == Etat.GELE


func liberer() -> void:
	_changer(Etat.FETE)
	_teinter(Color.WHITE)
	transform = Transform3D(Basis.IDENTITY, Vector3(position.x, 0.0, position.z))
	_anim.play("Cheer", 0.1, 1.3)


## La manche est finie : il arrête de frapper.
func se_reposer() -> void:
	if _etat != Etat.ABSENT and _etat != Etat.GELE:
		position.y = 0.0
		_changer(Etat.FETE)
		_cible = null
		_anim.play("Cheer", 0.15)


func _process(delta: float) -> void:
	_temps += delta
	match _etat:
		Etat.GELE:
			# Il tombe et tremble avec son bloc.
			global_transform = champ.captif.global_transform
			visible = champ.captif.visible
		Etat.FETE:
			if _temps > DUREE_FETE and champ.est_ouvert():
				_changer(Etat.ATTEND)
			elif not _anim.is_playing():
				_anim.play("Idle", 0.2)
		Etat.ATTEND:
			_chercher()
		Etat.BOND:
			_bondir()
		Etat.COUP:
			if not _touche and _temps >= INSTANT_COUP:
				_touche = true
				if _cible != null and _cible.actif:
					frappe.emit(_cible)
			if _temps >= _reglages.cadence:
				_changer(Etat.ATTEND)


## Choisit le bloc posé le plus proche.
func _chercher() -> void:
	if _cible == null or not _cible.actif:
		_cible = null
		var record: float = INF
		for b: Bloc in champ.blocs:
			var d: float = b.global_position.distance_to(global_position)
			if b.actif and d < record:
				record = d
				_cible = b
	if _cible == null:
		if _anim.current_animation != "Idle":
			_anim.play("Idle", 0.2)
		return
	# Il se met sur le côté, un peu devant, pour ne pas cacher le bloc.
	var rayon: float = _cible.reglages.taille.x * 0.5 + 0.35
	var cote: float = 1.0 if global_position.x >= _cible.global_position.x else -1.0
	_depart = global_position
	_arrivee = _cible.global_position + Vector3(cote * rayon, 0.0, 0.3)
	if _depart.distance_to(_arrivee) < 0.3:
		_frapper()
	else:
		_changer(Etat.BOND)
		_anim.play("Running_A", 0.1, 1.4)
		_regarder(_arrivee)


func _bondir() -> void:
	var distance: float = _depart.distance_to(_arrivee)
	var k: float = clampf(_temps * VITESSE_BOND / maxf(distance, 0.1), 0.0, 1.0)
	global_position = _depart.lerp(_arrivee, k) + Vector3.UP * sin(k * PI) * (0.3 + distance * 0.35)
	if k < 1.0:
		return
	if _cible.actif:
		_frapper()
	else:
		_changer(Etat.ATTEND)


func _frapper() -> void:
	_regarder(_cible.global_position)
	_touche = false
	_changer(Etat.COUP)
	_anim.stop()
	_anim.play("1H_Melee_Attack_Chop", 0.05, 1.6)


func _regarder(point: Vector3) -> void:
	var v: Vector3 = point - global_position
	rotation.y = atan2(v.x, v.z)


func _changer(etat: Etat) -> void:
	_etat = etat
	_temps = 0.0


func _teinter(c: Color) -> void:
	for m: StandardMaterial3D in _matieres:
		m.albedo_color = c
		# Dans la glace, il éclaire un peu : sinon on ne le voit pas.
		m.emission_enabled = _etat != Etat.FETE
		m.emission_texture = m.albedo_texture
		m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		m.emission = Color.WHITE
		m.emission_energy_multiplier = 0.22
