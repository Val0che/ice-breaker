class_name Piolet
extends Node3D
## Le piolet : il suit la visée, s'abat vite, reste planté un instant, puis remonte.

signal impact

enum Etat { REPOS, DESCENTE, PLANTE, REMONTEE }

@export var reglages: ReglagesFrappe

const POINTE := Vector3(0.0, 1.13, -0.6)
const MAIN := Vector3(0.0, -1.6, 0.14)  ## Là où on tient le manche : tout tourne autour.
const LEVEE: float = 16.0  ## Angle du piolet levé, en degrés.
## Combien le manche remonte vers le côté libre : un peu sur un bloc, beaucoup par terre,
## où il doit passer au-dessus des blocs voisins.
const PENTE_BLOC: float = 0.45
const PENTE_SOL: float = 1.1
const TEMPS_PLANTE: float = 0.05

var _etat: Etat = Etat.REPOS
var _temps: float = 0.0
var _depuis_coup: float = 10.0
var _cible := Vector3(0.0, 1.0, 0.7)
var _cible_douce := Vector3(0.0, 1.0, 0.7)
var _pose_voulue := Quaternion.IDENTITY
var _pose := Quaternion.IDENTITY
var _leve: float = 1.0  ## 1 = levé, 0 = planté
var _leve_depart: float = 1.0
var _tremble: float = 0.0


func _ready() -> void:
	_pose_voulue = pose_pour(Vector3.UP)
	_pose = _pose_voulue


## « dehors » : la direction qui sort du bloc à cet endroit.
func viser(point: Vector3, dehors: Vector3, pente: float = PENTE_BLOC) -> void:
	_cible = point
	_pose_voulue = pose_pour(dehors, pente)


## Renvoie vrai si le coup part. Il faut que la cadence soit écoulée.
func frapper() -> bool:
	if _depuis_coup < reglages.cadence or _etat == Etat.DESCENTE:
		return false
	_etat = Etat.DESCENTE
	_temps = 0.0
	_depuis_coup = 0.0
	_leve_depart = _leve
	return true


func secouer(force: float) -> void:
	_tremble = force


func _process(delta: float) -> void:
	_temps += delta
	_depuis_coup += delta
	match _etat:
		Etat.DESCENTE:
			var k: float = clampf(_temps / reglages.descente, 0.0, 1.0)
			_leve = _leve_depart * (1.0 - k * k)
			_cible_douce = _cible_douce.lerp(_cible, k)
			_pose = _pose.slerp(_pose_voulue, k)
			if k >= 1.0:
				_etat = Etat.PLANTE
				_temps = 0.0
				_placer()
				impact.emit()
		Etat.PLANTE:
			_leve = 0.0
			if _temps > TEMPS_PLANTE:
				_etat = Etat.REMONTEE
				_temps = 0.0
		Etat.REMONTEE:
			var duree: float = maxf(reglages.cadence - reglages.descente - TEMPS_PLANTE, 0.05)
			var k: float = clampf(_temps / duree, 0.0, 1.0)
			_leve = 1.0 - pow(1.0 - k, 2.6) + sin(k * PI) * 0.12
			if k >= 1.0:
				_etat = Etat.REPOS
		Etat.REPOS:
			_leve = 1.0 + sin(Time.get_ticks_msec() * 0.0022) * 0.025
	if _etat == Etat.REPOS or _etat == Etat.REMONTEE:
		_cible_douce = _cible_douce.lerp(_cible, 1.0 - exp(-delta * 16.0))
		_pose = _pose.slerp(_pose_voulue, 1.0 - exp(-delta * 16.0))
	_tremble *= exp(-delta * 16.0)
	_placer()


## Pose le piolet pour que sa pointe touche la cible, et que tout le reste soit hors du bloc.
func _placer() -> void:
	var plante := Basis(_pose)
	var main: Vector3 = _cible_douce - plante * (POINTE - MAIN)
	var angle: float = deg_to_rad(LEVEE) * _leve + sin(_temps * 95.0) * _tremble * 0.03
	var b: Basis = plante * Basis(Vector3.RIGHT, angle)
	global_transform = Transform3D(b, main - b * MAIN + plante.z * 0.12 * _leve)


## L'orientation du piolet planté : la tête du côté libre, le manche vers la droite.
static func pose_pour(dehors: Vector3, pente: float = PENTE_BLOC) -> Quaternion:
	var libre: Vector3 = (dehors + Vector3(0.0, 0.6, 0.3)).normalized()
	# Le manche part vers la droite. Cette direction pointe un peu vers le bas pour ne
	# jamais se confondre avec « libre », sinon le piolet se retournerait d'un coup.
	var manche := Vector3(1.0, -0.1, 0.25)
	manche = (manche - libre * manche.dot(libre)).normalized()
	manche = (manche + libre * pente).normalized()
	var z: Vector3 = (libre - manche * libre.dot(manche)).normalized()
	return Basis((-manche).cross(z), -manche, z).get_rotation_quaternion()
