class_name QualiteAuto
extends Node
## Si l'ordinateur peine, baisse un peu la finesse de l'image, puis la remonte dès que ça va mieux.

const PALIERS: Array[float] = [1.0, 0.85, 0.7]
const IMAGES_PAR_SECONDE_MINI: float = 40.0

var _palier: int = 0
var _bonnes_mesures: int = 0
var _mesures_voulues: int = 4  # double à chaque rechute, pour ne pas osciller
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
	# Un écran lent (30 images par seconde) n'est pas un ordinateur lent.
	var ecran: float = DisplayServer.screen_get_refresh_rate()
	var seuil: float = minf(IMAGES_PAR_SECONDE_MINI, ecran * 0.75) if ecran > 0.0 else IMAGES_PAR_SECONDE_MINI
	if _images / _chrono < seuil:
		_bonnes_mesures = 0
		_mesures_voulues = mini(_mesures_voulues * 2, 64)
		_changer(1)
	else:
		_bonnes_mesures += 1
		if _bonnes_mesures >= _mesures_voulues:
			_bonnes_mesures = 0
			_changer(-1)
	_images = 0
	_debut = maintenant


func _changer(sens: int) -> void:
	_palier = clampi(_palier + sens, 0, PALIERS.size() - 1)
	get_viewport().scaling_3d_scale = PALIERS[_palier]


func _notification(what: int) -> void:
	# Un onglet mis de côté tourne au ralenti : ce n'est pas la faute de l'ordinateur.
	# Le menu de pause non plus.
	if what == NOTIFICATION_UNPAUSED or what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_images = 0
		_debut = Time.get_ticks_msec() + 1000
