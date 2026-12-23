class_name QualiteAuto
extends Node
## Si l'ordinateur peine, baisse un peu la finesse de l'image pour garder un jeu fluide.

const PALIERS: Array[float] = [1.0, 0.8, 0.65, 0.5]
const IMAGES_PAR_SECONDE_MINI: float = 48.0

var _palier: int = 0
var _chrono: float = 0.0
var _images: int = 0
var _debut: int = Time.get_ticks_msec() + 1500  # on ignore le démarrage


func _process(_delta: float) -> void:
	# Le ralenti et les arrêts du jeu ne comptent pas : on mesure en temps réel.
	var maintenant: int = Time.get_ticks_msec()
	if maintenant < _debut:
		return
	_images += 1
	_chrono = (maintenant - _debut) / 1000.0
	if _chrono < 2.0:
		return
	if _images / _chrono < IMAGES_PAR_SECONDE_MINI and _palier < PALIERS.size() - 1:
		_palier += 1
		get_viewport().scaling_3d_scale = PALIERS[_palier]
	_images = 0
	_debut = maintenant


func _notification(what: int) -> void:
	# Un onglet mis de côté tourne au ralenti : ce n'est pas la faute de l'ordinateur.
	if what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_images = 0
		_debut = Time.get_ticks_msec() + 1000
