class_name OutilTenu
extends Node3D
## L'outil en main : il suit la visée, s'abat, reste posé un instant, puis remonte. Un outil lourd remonte lentement, un outil mou rebondit.

signal impact

enum Etat { REPOS, DESCENTE, PLANTE, REMONTEE }

## Les matières des outils (« Z Clip Scale » dans scenes/outils/) les dessinent toujours devant
## la glace : la tête ne disparaît jamais, quel que soit l'endroit visé.

var _etat: Etat = Etat.REPOS
var _temps: float = 0.0
var _depuis_coup: float = 10.0
var _cible := Vector3(0.0, 1.0, 0.7)
var _cible_douce := Vector3(0.0, 1.0, 0.7)
var _pose := Basis.IDENTITY
var _leve: float = 1.0  ## 1 = levé, 0 = planté
var _leve_depart: float = 1.0
var _tremble: float = 0.0
var _outil: ReglagesOutil
var _vitesse: float = 1.0  ## La carte Main rapide accélère tout le geste.
var _modele: ModeleOutil


## Prend cet outil en main.
func prendre(outil: ReglagesOutil) -> void:
	_outil = outil
	if _modele != null:
		_modele.queue_free()
	_modele = outil.modele.instantiate()
	add_child(_modele)
	_pose = Basis(orientation(_modele.dessus, _modele.vers_manche))
	_etat = Etat.REPOS
	_leve = 1.0
	_depuis_coup = 10.0


## « cadence » : secondes entre deux coups, cartes comprises.
func regler_cadence(cadence: float) -> void:
	_vitesse = _outil.cadence / cadence


func viser(point: Vector3) -> void:
	_cible = point


## Renvoie vrai si le coup part. Il faut que la cadence soit écoulée.
func frapper() -> bool:
	if _depuis_coup < _outil.cadence or _etat == Etat.DESCENTE:
		return false
	_etat = Etat.DESCENTE
	_temps = 0.0
	_depuis_coup = 0.0
	_leve_depart = _leve
	return true


func secouer(force: float) -> void:
	_tremble = force
	_modele.ecraser(force)


func _process(delta: float) -> void:
	if _outil == null:
		return
	delta *= _vitesse
	_temps += delta
	_depuis_coup += delta
	match _etat:
		Etat.DESCENTE:
			var k: float = clampf(_temps / _outil.descente, 0.0, 1.0)
			_leve = _leve_depart * (1.0 - k * k)
			_cible_douce = _cible_douce.lerp(_cible, k)
			if k >= 1.0:
				_etat = Etat.PLANTE
				_temps = 0.0
				_placer()
				impact.emit()
		Etat.PLANTE:
			_leve = 0.0
			if _temps > _outil.contact:
				_etat = Etat.REMONTEE
				_temps = 0.0
		Etat.REMONTEE:
			var duree: float = maxf(_outil.cadence - _outil.descente - _outil.contact, 0.05)
			var k: float = clampf(_temps / duree, 0.0, 1.0)
			_leve = 1.0 - pow(1.0 - k, 2.6) + sin(k * PI) * 0.12
			# Le rebond : il remonte trop haut, puis se balance.
			_leve += sin(k * TAU * 1.5) * (1.0 - k) * _outil.rebond
			if k >= 1.0:
				_etat = Etat.REPOS
		Etat.REPOS:
			_leve = 1.0 + sin(Time.get_ticks_msec() * 0.0022) * 0.025
	if _etat == Etat.REPOS or _etat == Etat.REMONTEE:
		_cible_douce = _cible_douce.lerp(_cible, 1.0 - exp(-delta * 16.0))
	_tremble *= exp(-delta * 16.0)
	_placer()


## Pose l'outil pour que sa tête touche la cible, avec toujours la même orientation.
func _placer() -> void:
	var main: Vector3 = _cible_douce - _pose * (_modele.contact - _modele.main)
	var angle: float = deg_to_rad(_outil.levee) * _leve + sin(_temps * 95.0) * _tremble * 0.03
	var b: Basis = _pose * Basis(Vector3.RIGHT, angle)
	global_transform = Transform3D(b, main - b * _modele.main + _pose * _modele.recul * _leve)


## L'orientation de l'outil posé. C'est la même partout.
static func orientation(dessus: Vector3, vers_manche: Vector3) -> Quaternion:
	var manche: Vector3 = vers_manche.normalized()
	var z: Vector3 = (dessus - manche * dessus.dot(manche)).normalized()
	return Basis((-manche).cross(z), -manche, z).get_rotation_quaternion()
