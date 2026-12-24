class_name Pause
extends CanvasLayer
## Le menu en jeu : Échap arrête tout (même le froid) et propose de reprendre, de rentrer à l'accueil ou de quitter.

signal ouverte
signal accueil
signal quitter

## Vrai pendant une expédition seulement. Le bouton « Menu » suit.
var permise: bool = false:
	set(v):
		permise = v
		_bouton.visible = v

@onready var _fond: Control = $Fond
@onready var _bouton: Button = %Menu
@onready var _reprendre: Button = %Reprendre
@onready var _accueil: Button = %Accueil
@onready var _quitter: Button = %Quitter


func _ready() -> void:
	_fond.hide()
	_bouton.hide()
	_bouton.pressed.connect(ouvrir)
	_reprendre.pressed.connect(fermer)
	_accueil.pressed.connect(_partir.bind(accueil))
	_quitter.pressed.connect(_partir.bind(quitter))
	# Dans un navigateur, on ferme l'onglet : le bouton ne servirait à rien.
	_quitter.visible = not OS.has_feature("web")


## La souris est sur le petit bouton « Menu ».
func bouton_survole() -> bool:
	return _bouton.visible and _bouton.is_hovered()


func ouvrir() -> void:
	if not permise or _fond.visible:
		return
	get_tree().paused = true
	# Le jeu était peut-être au ralenti : le menu, lui, va à vitesse normale.
	Engine.time_scale = 1.0
	_fond.show()
	_reprendre.grab_focus()
	ouverte.emit()


func fermer() -> void:
	_fond.hide()
	get_tree().paused = false


func _partir(message: Signal) -> void:
	permise = false
	fermer()
	message.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel") or not permise:
		return
	get_viewport().set_input_as_handled()
	if _fond.visible:
		fermer()
	else:
		ouvrir()
