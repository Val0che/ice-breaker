class_name Accueil
extends Panneau
## L'écran d'accueil : le titre et le menu, posés sur le décor du jeu.

signal jouer
signal magasin
signal tout_efface

@export var sauvegarde: Sauvegarde

@onready var _jouer: Button = %Jouer
@onready var _magasin: Button = %Magasin
@onready var _recommencer: Button = %Recommencer
@onready var _quitter: Button = %Quitter
@onready var _record: Label = %Record
@onready var _question: Control = %Question
@onready var _annuler: Button = %Annuler
@onready var _effacer: Button = %Effacer


func _ready() -> void:
	super()
	_jouer.pressed.connect(_si_pret.bind(jouer))
	_magasin.pressed.connect(_si_pret.bind(magasin))
	_recommencer.pressed.connect(_demander)
	_annuler.pressed.connect(_fermer_question)
	_effacer.pressed.connect(_tout_effacer)
	_quitter.pressed.connect(func() -> void: get_tree().quit())
	# Dans un navigateur, on ferme l'onglet : le bouton ne servirait à rien.
	_quitter.visible = not OS.has_feature("web")


func ouvrir(attente: float = ATTENTE) -> void:
	super(attente)
	_actualiser()
	_fermer_question()


func _si_pret(message: Signal) -> void:
	if _pret:
		message.emit()


## Effacer ne se rattrape pas : on demande d'abord.
func _demander() -> void:
	if _pret:
		_question.show()
		_annuler.grab_focus()


func _fermer_question() -> void:
	_question.hide()
	_jouer.grab_focus()


func _tout_effacer() -> void:
	sauvegarde.tout_effacer()
	_actualiser()
	_fermer_question()
	tout_efface.emit()


func _actualiser() -> void:
	_recommencer.visible = sauvegarde.entamee()
	_record.visible = sauvegarde.record > 0
	_record.text = "Meilleure expédition : %d $" % sauvegarde.record


func _unhandled_input(event: InputEvent) -> void:
	if _question.is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		_fermer_question()
		get_viewport().set_input_as_handled()
