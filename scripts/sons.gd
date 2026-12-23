class_name Sons
extends Node
## Joue les sons, avec de petites variations pour que deux coups ne sonnent jamais pareil.

const GAMME: Array[int] = [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24]

@export var coups: Array[AudioStream]
@export var morceaux: Array[AudioStream]
@export var casses: Array[AudioStream]
@export var tintes: Array[AudioStream]
@export var critique: AudioStream
@export var piece: AudioStream
@export var souffle: AudioStream
@export var arrivee: AudioStream
@export var vent: AudioStream

var _lecteurs: Array[AudioStreamPlayer] = []
var _suivant: int = 0
var _dernier_coup: int = -1
var _dernier_tinte: int = 0


func _ready() -> void:
	for i: int in 20:
		var l := AudioStreamPlayer.new()
		add_child(l)
		_lecteurs.append(l)
	var fond := AudioStreamPlayer.new()
	fond.stream = vent
	fond.volume_db = -20.0
	add_child(fond)
	fond.play()


## Le coup monte dans les aigus à mesure que le bloc est près de casser.
func coup(usure: float, est_critique: bool) -> void:
	var i: int = randi() % coups.size()
	if i == _dernier_coup:
		i = (i + 1) % coups.size()
	_dernier_coup = i
	_jouer(coups[i], -3.0, lerpf(0.86, 1.28, usure) * randf_range(0.97, 1.03))
	if est_critique:
		_jouer(critique, -1.0, randf_range(0.97, 1.03))


func morceau() -> void:
	_jouer(morceaux.pick_random(), -7.0, randf_range(0.88, 1.15))


func casse() -> void:
	_jouer(casses.pick_random(), 0.0, randf_range(0.94, 1.05))


func piece_tinte() -> void:
	# Pas plus d'un tintement toutes les 35 ms, sinon c'est du bruit.
	if Time.get_ticks_msec() - _dernier_tinte < 35:
		return
	_dernier_tinte = Time.get_ticks_msec()
	_jouer(tintes.pick_random(), -17.0, randf_range(0.9, 1.15))


## Chaque pièce rangée joue la note suivante de la gamme.
func piece_rangee(rang: int) -> void:
	var demi_tons: int = GAMME[mini(rang, GAMME.size() - 1)]
	_jouer(piece, -13.0, pow(2.0, (demi_tons - 5) / 12.0))


func souffle_piolet() -> void:
	_jouer(souffle, -16.0, randf_range(0.9, 1.2))


func arrivee_bloc() -> void:
	_jouer(arrivee, -3.0, randf_range(0.95, 1.05))


func _jouer(son: AudioStream, volume: float, hauteur: float) -> void:
	var l: AudioStreamPlayer = _lecteurs[_suivant]
	_suivant = (_suivant + 1) % _lecteurs.size()
	l.stream = son
	l.volume_db = volume
	l.pitch_scale = hauteur
	l.play()
