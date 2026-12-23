class_name Piolet
extends Node3D
## Le piolet : il suit la visée, s'abat vite, reste planté un instant, puis remonte.

signal impact

enum Etat { REPOS, DESCENTE, PLANTE, REMONTEE }

@export var reglages: ReglagesFrappe

const POINTE := Vector3(0.0, 1.13, -0.6)
const TEMPS_PLANTE: float = 0.05

var _etat: Etat = Etat.REPOS
var _temps: float = 0.0
var _depuis_coup: float = 10.0
var _cible := Vector3(0.0, 1.0, 0.7)
var _cible_douce := Vector3(0.0, 1.0, 0.7)
var _leve: float = 1.0  ## 1 = levé, 0 = planté
var _leve_depart: float = 1.0
var _tremble: float = 0.0


func viser(point: Vector3) -> void:
	_cible = point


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
	_tremble *= exp(-delta * 16.0)
	_placer()


func _placer() -> void:
	var angle: float = deg_to_rad(lerpf(-58.0, 4.0, _leve)) + sin(_temps * 95.0) * _tremble * 0.05
	var b: Basis = Basis(Vector3.UP, deg_to_rad(38.0)) * Basis(Vector3.RIGHT, angle)
	var plante: Basis = Basis(Vector3.UP, deg_to_rad(38.0)) * Basis(Vector3.RIGHT, deg_to_rad(-58.0))
	var pivot: Vector3 = _cible_douce - plante * POINTE
	global_transform = Transform3D(b, pivot + Vector3(0.2, -0.02, 0.4) * _leve)
