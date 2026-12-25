class_name Aventurier
extends Node3D
## Un aventurier : figé dans son bloc de glace, puis libre. Il bondit alors de bloc en bloc et frappe avec toi.

## Son arme touche ce bloc.
signal frappe(bloc: Bloc)

enum Etat { GELE, FETE, ATTEND, BOND, COUP }

const DUREE_FETE: float = 1.1
const VITESSE_BOND: float = 6.5
const INSTANT_COUP: float = 0.3  ## Entre le début du geste et l'impact.
const GEL := Color(0.75, 0.9, 1.0)

var champ: Champ
var maison := Vector3.ZERO  ## Où il attend quand il n'a rien à frapper.
var rang: int = 0  ## Sa place dans l'équipe.
var au_travail: bool = false

var _reglages: ReglagesAventurier
var _etat: Etat = Etat.GELE
var _temps: float = 0.0
var _modele: Node3D
var _anim: AnimationPlayer
var _matieres: Array[StandardMaterial3D] = []
var _cible: Bloc
var _depart := Vector3.ZERO
var _arrivee := Vector3.ZERO
var _touche: bool = false


## Qui c'est : sa force, son arme.
func reglages() -> ReglagesAventurier:
	return _reglages


func _entrer(qui: ReglagesAventurier) -> void:
	_reglages = qui
	_modele = qui.modele.instantiate()
	_modele.scale = Vector3.ONE * qui.echelle
	add_child(_modele)
	_anim = _modele.find_child("AnimationPlayer", true, false)
	if _anim == null:
		return  # le cœur du glacier n'est pas un personnage
	for nom: String in ["Idle", "Running_A"]:
		_anim.get_animation(nom).loop_mode = Animation.LOOP_LINEAR
	for m: MeshInstance3D in _modele.find_children("*", "MeshInstance3D", true, false):
		var matiere: StandardMaterial3D = m.get_active_material(0).duplicate()
		matiere.roughness = 0.8
		m.material_override = matiere
		_matieres.append(matiere)


## Le place dans le grand bloc, figé en plein geste.
func geler(qui: ReglagesAventurier) -> void:
	_entrer(qui)
	_etat = Etat.GELE
	if _anim != null:
		_teinter(GEL)
		_anim.play(qui.geste)
		_anim.seek(0.35, true)
		_anim.pause()


## Il est déjà libre : il attend à sa place que la manche commence.
func attendre(qui: ReglagesAventurier) -> void:
	_entrer(qui)
	position = maison
	_regarder(Vector3(0.0, 0.0, 1.0))
	_changer(Etat.ATTEND)
	_teinter(Color.WHITE)
	_anim.play("Idle")


func liberer() -> void:
	_changer(Etat.FETE)
	_teinter(Color.WHITE)
	transform = Transform3D(Basis.IDENTITY, Vector3(position.x, 0.0, position.z))
	_anim.play("Cheer", 0.1, 1.3)


## La manche est finie : il arrête de frapper.
func se_reposer() -> void:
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


## Choisit le grand bloc s'il y en a un, sinon le bloc posé le plus proche.
func _chercher() -> void:
	if not au_travail:
		_cible = null
	elif champ.captif.actif:
		_cible = champ.captif
	elif _cible == null or not _cible.actif:
		_cible = null
		var record: float = INF
		for b: Bloc in champ.blocs:
			var d: float = b.position.distance_to(position)
			if b.actif and d < record:
				record = d
				_cible = b
	if _reglages.arme == ReglagesAventurier.Arme.ECLAIR and position.distance_to(maison) > 0.3:
		_sauter(maison)  # la magicienne frappe de loin : elle retourne d'abord à sa place
		return
	if _cible == null:
		if _anim.current_animation != "Idle":
			_anim.play("Idle", 0.2)
		return
	if _reglages.arme == ReglagesAventurier.Arme.ECLAIR:
		_frapper()
		return
	# Il se met sur le côté, un peu devant, pour ne pas cacher le bloc.
	var rayon: float = _cible.reglages.taille.x * 0.5 + 0.35
	var cote: float = 1.0 if position.x >= _cible.position.x else -1.0
	var place: Vector3 = _cible.position + Vector3(cote * rayon, 0.0, 0.3 + 0.45 * rang)
	if position.distance_to(place) < 0.3:
		_frapper()
	else:
		_sauter(place)


func _sauter(ou: Vector3) -> void:
	_depart = position
	_arrivee = ou
	_changer(Etat.BOND)
	_anim.play("Running_A", 0.1, 1.4)
	_regarder(_arrivee)


func _bondir() -> void:
	var distance: float = _depart.distance_to(_arrivee)
	var k: float = clampf(_temps * VITESSE_BOND / maxf(distance, 0.1), 0.0, 1.0)
	position = _depart.lerp(_arrivee, k) + Vector3.UP * sin(k * PI) * (0.3 + distance * 0.35)
	if k < 1.0:
		return
	if _cible != null and _cible.actif:
		_frapper()
	else:
		_changer(Etat.ATTEND)


func _frapper() -> void:
	_regarder(_cible.position)
	_touche = false
	_changer(Etat.COUP)
	_anim.stop()
	_anim.play(_reglages.geste, 0.05, 1.6)


func _regarder(point: Vector3) -> void:
	var v: Vector3 = point - position
	rotation.y = atan2(v.x, v.z)


func _changer(etat: Etat) -> void:
	_etat = etat
	_temps = 0.0


func _teinter(c: Color) -> void:
	for m: StandardMaterial3D in _matieres:
		m.albedo_color = c
		# Dans la glace, il éclaire un peu : sinon on ne le voit pas.
		m.emission_enabled = _etat == Etat.GELE
		m.emission_texture = m.albedo_texture
		m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		m.emission = Color.WHITE
		m.emission_energy_multiplier = 0.22
