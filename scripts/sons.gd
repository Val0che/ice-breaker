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
@export var carillon: AudioStream
@export var gagne: AudioStream
@export var froid: AudioStream
@export var vent: AudioStream

var _fond: AudioStreamPlayer
var _lecteurs: Array[AudioStreamPlayer] = []
var _suivant: int = 0
var _dernier_coup: int = -1
var _dernier_tinte: int = 0


func _ready() -> void:
	for i: int in 20:
		var l := AudioStreamPlayer.new()
		add_child(l)
		_lecteurs.append(l)
	_fond = AudioStreamPlayer.new()
	_fond.stream = vent
	add_child(_fond)
	souffler(1.0)
	_fond.play()


## Le vent de fond. 1 = calme.
func souffler(force: float) -> void:
	_fond.volume_db = -20.0 + linear_to_db(force) * 0.7
	_fond.pitch_scale = lerpf(1.0, 1.25, clampf((force - 1.0) / 4.0, 0.0, 1.0))


## Le coup monte dans les aigus à mesure que le bloc est près de casser. Un petit bloc sonne plus aigu.
func coup(usure: float, est_critique: bool, ampleur: float, choix: Array[AudioStream] = coups) -> void:
	var i: int = randi() % choix.size()
	if i == _dernier_coup:
		i = (i + 1) % choix.size()
	_dernier_coup = i
	_jouer(choix[i], -3.0, lerpf(0.86, 1.28, usure) * _hauteur(ampleur) * randf_range(0.97, 1.03))
	if est_critique:
		_jouer(critique, -1.0, randf_range(0.97, 1.03))


## Par terre, le son est plus sourd : la glace du lac est épaisse, et la neige étouffe tout.
func coup_sol(neige: bool, choix: Array[AudioStream]) -> void:
	if neige:
		_jouer(arrivee, -17.0, randf_range(1.5, 1.7))
	else:
		_jouer(choix.pick_random(), -6.0, randf_range(0.66, 0.74))


func morceau() -> void:
	_jouer(morceaux.pick_random(), -7.0, randf_range(0.88, 1.15))


func casse(ampleur: float) -> void:
	_jouer(casses.pick_random(), lerpf(-9.0, 0.0, clampf(ampleur, 0.0, 1.0)), _hauteur(ampleur) * randf_range(0.94, 1.05))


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


## L'outil fend l'air. Plus il est lent, plus c'est grave.
func souffle_outil(cadence: float) -> void:
	if cadence < 0.2:
		return  # trop rapide pour fendre l'air
	_jouer(souffle, -16.0, randf_range(0.9, 1.2) * clampf(0.38 / cadence, 0.5, 1.2))


func arrivee_bloc(ampleur: float) -> void:
	_jouer(arrivee, lerpf(-16.0, -4.0, clampf(ampleur, 0.0, 1.0)), _hauteur(ampleur) * randf_range(0.95, 1.05))


## Un bloc casse à cause d'un autre : chaque maillon de la chaîne sonne plus aigu.
func reaction(rang: int) -> void:
	var demi_tons: int = GAMME[mini(rang, GAMME.size() - 1)]
	_jouer(carillon, -9.0, pow(2.0, (demi_tons - 3) / 12.0))


## Dynamite et séisme : un choc très grave.
func explosion() -> void:
	_jouer(casses.pick_random(), 0.0, randf_range(0.5, 0.58))
	_jouer(arrivee, -2.0, 0.6)


func eclair() -> void:
	_jouer(critique, -9.0, randf_range(1.5, 1.7))


func tresor() -> void:
	_jouer(gagne, -9.0, 1.5)


func maudit() -> void:
	_jouer(froid, -9.0, 1.4)


func facture_couverte() -> void:
	_jouer(carillon, -5.0, 1.335)


func carte_prise() -> void:
	_jouer(carillon, -7.0, 1.12)


func achat() -> void:
	_jouer(gagne, -4.0, 1.0)


func aventurier_libre() -> void:
	_jouer(gagne, -2.0, 1.12)


func plus_d_energie() -> void:
	_jouer(froid, -4.0, 1.0)


func bilan(reussi: bool) -> void:
	_jouer(gagne if reussi else froid, -4.0, 1.0 if reussi else 0.8)


func _hauteur(ampleur: float) -> float:
	return lerpf(1.35, 1.0, clampf(ampleur, 0.3, 1.2))


func _jouer(son: AudioStream, volume: float, hauteur: float) -> void:
	var l: AudioStreamPlayer = _lecteurs[_suivant]
	_suivant = (_suivant + 1) % _lecteurs.size()
	l.stream = son
	l.volume_db = volume
	l.pitch_scale = hauteur
	l.play()
