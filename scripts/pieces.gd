class_name Pieces
extends Node3D
## Les pièces libérées : elles jaillissent, rebondissent, puis filent dans la caisse.

signal piece_tinte(point: Vector3)
signal piece_rangee(rang: int, valeur: int)

const NOMBRE: int = 160
const TAS_MAX: int = 170
const RAYON_CAISSE: float = 0.3

@export var caisse: Node3D

var _pos: PackedVector3Array
var _vit: PackedVector3Array
var _axe: PackedVector3Array
var _tour: PackedFloat32Array
var _age: PackedFloat32Array
var _attente: PackedFloat32Array
var _depart: PackedVector3Array
var _valeur: PackedInt32Array
var _suivante: int = 0
var _rang: int = 0
var _depuis_rangee: float = 9.0
var _dans_le_tas: int = 0
var _secousse: float = 0.0

@onready var _rendu: MultiMeshInstance3D = $EnVol
@onready var _tas: MultiMeshInstance3D = $Tas
@onready var _ouverture: Vector3 = caisse.global_position + Vector3(0, 0.42, 0)


func _ready() -> void:
	_pos.resize(NOMBRE)
	_vit.resize(NOMBRE)
	_axe.resize(NOMBRE)
	_tour.resize(NOMBRE)
	_age.resize(NOMBRE)
	_age.fill(-1.0)
	_attente.resize(NOMBRE)
	_depart.resize(NOMBRE)
	_valeur.resize(NOMBRE)
	_rendu.multimesh.instance_count = NOMBRE
	for i: int in NOMBRE:
		_cacher(i)
	_preparer_tas()


func jaillir(positions: PackedVector3Array, origine: Vector3, force: float, valeur: int = 1) -> void:
	origine = to_local(origine)
	for monde: Vector3 in positions:
		var p: Vector3 = to_local(monde)
		var i: int = _suivante
		_suivante = (_suivante + 1) % NOMBRE
		if _age[i] >= 0.0:
			_ranger(i)  # plus de place en vol : celle-ci file tout de suite dans la caisse
		var sens := Vector3(p.x - origine.x, 0.0, p.z - origine.z) * 1.4 + Vector3(randf_range(-0.6, 0.6), 0.0, randf_range(-0.2, 0.9))
		_pos[i] = p
		_vit[i] = sens * force + Vector3.UP * randf_range(3.2, 5.6) * sqrt(force)
		_axe[i] = Vector3(randf_range(-1, 1), randf_range(-0.3, 0.3), randf_range(-1, 1)).normalized()
		_tour[i] = randf_range(9, 20) * (1.0 if randf() < 0.5 else -1.0)
		_age[i] = 0.0
		_valeur[i] = valeur
		_attente[i] = randf_range(0.75, 1.35)


## Combien de pièces ne sont pas encore dans la caisse.
func en_vol() -> int:
	var n: int = 0
	for a: float in _age:
		if a >= 0.0:
			n += 1
	return n


## Ce que valent ces pièces-là, en $.
func valeur_en_vol() -> int:
	var somme: int = 0
	for i: int in NOMBRE:
		if _age[i] >= 0.0:
			somme += _valeur[i]
	return somme


func vider_caisse() -> void:
	_dans_le_tas = 0
	_tas.multimesh.visible_instance_count = 0


func _process(delta: float) -> void:
	_depuis_rangee += delta
	if _depuis_rangee > 1.1:
		_rang = 0
	_secousse *= exp(-delta * 12.0)
	caisse.scale = Vector3(1.0 + _secousse * 0.05, 1.0 - _secousse * 0.08, 1.0 + _secousse * 0.05)
	for i: int in NOMBRE:
		if _age[i] < 0.0:
			continue
		_age[i] += delta
		var vol: float = (_age[i] - _attente[i]) / 0.42
		if vol < 0.0:
			_vit[i].y -= 14.0 * delta
			_pos[i] += _vit[i] * delta
			if _pos[i].y < 0.09 and _vit[i].y < 0.0:
				if _vit[i].y < -1.2:
					piece_tinte.emit(_pos[i])
				_pos[i].y = 0.09
				_vit[i] *= Vector3(0.62, -0.46, 0.62)
				_tour[i] *= 0.7
			_depart[i] = _pos[i]
		elif vol < 1.0:
			# Vol en arc vers la caisse, de plus en plus vite.
			var k: float = vol * vol
			_pos[i] = _depart[i].lerp(_ouverture, k) + Vector3.UP * sin(k * PI) * 0.75
			_tour[i] = 22.0
		else:
			_ranger(i)
			continue
		_rendu.multimesh.set_instance_transform(i, Transform3D(Basis(_axe[i], _age[i] * _tour[i]), _pos[i]))


func _ranger(i: int) -> void:
	_age[i] = -1.0
	_cacher(i)
	_secousse = minf(_secousse + 0.6, 1.5)
	_dans_le_tas = mini(_dans_le_tas + 1, TAS_MAX)
	_tas.multimesh.visible_instance_count = _dans_le_tas
	piece_rangee.emit(_rang, _valeur[i])
	_rang += 1
	_depuis_rangee = 0.0


func _cacher(i: int) -> void:
	_rendu.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))


## Prépare à l'avance la place de chaque pièce dans la caisse : le tas monte peu à peu.
func _preparer_tas() -> void:
	var mm: MultiMesh = _tas.multimesh
	mm.instance_count = TAS_MAX
	mm.visible_instance_count = 0
	_tas.global_transform = caisse.global_transform
	for i: int in TAS_MAX:
		var plein: float = float(i) / TAS_MAX
		var r: float = sqrt(randf()) * RAYON_CAISSE * (1.0 - 0.35 * plein * plein)
		var a: float = randf() * TAU
		var bosse: float = (1.0 - r / RAYON_CAISSE) * 0.24 * plein
		var b := Basis.from_euler(Vector3(randf_range(-0.5, 0.5), randf() * TAU, randf_range(-0.5, 0.5)))
		mm.set_instance_transform(i, Transform3D(b, Vector3(cos(a) * r, 0.05 + plein * 0.34 + bosse, sin(a) * r)))
