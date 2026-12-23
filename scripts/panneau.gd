class_name Panneau
extends CanvasLayer
## Ce que tous les écrans entre deux manches ont en commun : apparaître en douceur, et attendre un peu avant d'accepter un clic.

const ATTENTE: float = 0.6  ## On tape encore quand l'écran arrive : ces clics-là ne comptent pas.

var _pret: bool = false

@onready var _fond: Control = $Fond


func _ready() -> void:
	hide()


func ouvrir(attente: float = ATTENTE) -> void:
	_pret = false
	show()
	_fond.modulate.a = 0.0
	var t: Tween = create_tween()
	t.tween_property(_fond, "modulate:a", 1.0, 0.25)
	t.tween_interval(maxf(attente - 0.25, 0.0))
	t.tween_callback(func() -> void: _pret = true)


func fermer() -> void:
	_pret = false
	hide()
