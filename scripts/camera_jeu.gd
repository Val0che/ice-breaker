class_name CameraJeu
extends Camera3D
## La caméra : elle se place selon reglages/vue.tres, tremble aux impacts, encaisse les coups et suit un peu la souris.

@export var vue: ReglagesVue

var _tremblement: float = 0.0
var _recul := Vector3.ZERO
var _zoom: float = 0.0
var _derive := Vector2.ZERO
## Vue de loin, un même mouvement se voit moins : on l'agrandit d'autant.
var _echelle: float = 1.0
var _bruit := FastNoiseLite.new()

@onready var _repos: Transform3D = vue.placement()
@onready var _champ: float = fov


func _ready() -> void:
	_bruit.frequency = 0.02
	_echelle = _repos.origin.length() * tan(deg_to_rad(_champ * 0.5)) / 1.83


func secouer(force: float, direction: Vector3 = Vector3.ZERO) -> void:
	_tremblement = minf(_tremblement + force, 1.4)
	_recul += direction * force * 0.09


func coup_de_zoom(force: float) -> void:
	_zoom = force


func _process(delta: float) -> void:
	_tremblement = maxf(_tremblement - delta * (1.2 + _tremblement * 3.0), 0.0)
	_recul = _recul.lerp(Vector3.ZERO, 1.0 - exp(-delta * 13.0))
	_zoom = lerpf(_zoom, 0.0, 1.0 - exp(-delta * 5.0))
	var ecran: Vector2 = get_viewport().get_visible_rect().size
	var souris: Vector2 = (get_viewport().get_mouse_position() / ecran - Vector2(0.5, 0.5)).clampf(-0.5, 0.5)
	_derive = _derive.lerp(souris, 1.0 - exp(-delta * 3.0))
	var t: float = Time.get_ticks_msec() * 0.9
	var force: float = _tremblement * _tremblement
	var secousse := Vector3(_bruit.get_noise_2d(t, 0.0), _bruit.get_noise_2d(t, 90.0), _bruit.get_noise_2d(t, 180.0)) * force
	var ecart: Vector3 = _recul + Vector3(_derive.x * 0.16, -_derive.y * 0.08, 0.0) + Vector3(secousse.x, secousse.y, 0.0) * 0.16
	position = _repos.origin + ecart * _echelle
	basis = _repos.basis * Basis.from_euler(Vector3(secousse.y * 0.05 + _derive.y * 0.02, secousse.x * 0.04 - _derive.x * 0.02, secousse.z * 0.09))
	# Sur un écran étroit (téléphone), on élargit pour garder le bloc entier.
	var etroit: float = clampf(1.45 / maxf(ecran.x / ecran.y, 0.1), 1.0, 2.4)
	fov = clampf(rad_to_deg(2.0 * atan(tan(deg_to_rad(_champ) * 0.5) * etroit)) - _zoom, 10.0, 100.0)
