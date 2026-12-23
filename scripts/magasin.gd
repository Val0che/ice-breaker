class_name Magasin
extends Panneau
## Le magasin d'outils : on dépense la cagnotte, on choisit son piolet, puis on part.

signal partir
signal achat
signal tout_efface

const FICHE: PackedScene = preload("res://scenes/fiche_outil.tscn")

@export var expedition: ReglagesExpedition
@export var sauvegarde: Sauvegarde

var _fiches: Array[FicheOutil] = []

@onready var _record: Label = %Record
@onready var _outils: HBoxContainer = %Outils
@onready var _depart: Button = %Partir
@onready var _recommencer: Button = %Recommencer
@onready var _question: Control = %Question
@onready var _annuler: Button = %Annuler
@onready var _effacer: Button = %Effacer


func _ready() -> void:
	super()
	for outil: ReglagesOutil in expedition.outils:
		var fiche: FicheOutil = FICHE.instantiate()
		_outils.add_child(fiche)
		fiche.montrer(outil)
		fiche.choisi.connect(_sur_choix.bind(outil))
		_fiches.append(fiche)
	_depart.pressed.connect(func() -> void:
		if _pret:
			partir.emit())
	_recommencer.pressed.connect(_demander)
	_annuler.pressed.connect(_fermer_question)
	_effacer.pressed.connect(_tout_effacer)


func ouvrir(attente: float = ATTENTE) -> void:
	super(attente)
	_actualiser()
	_fermer_question()


func outil_en_main() -> ReglagesOutil:
	for outil: ReglagesOutil in expedition.outils:
		if outil.id == sauvegarde.outil_en_main and sauvegarde.possede(outil):
			return outil
	return expedition.outils[0]


func _sur_choix(outil: ReglagesOutil) -> void:
	if not _pret:
		return
	if sauvegarde.possede(outil):
		sauvegarde.prendre(outil)
	elif sauvegarde.acheter(outil):
		achat.emit()
	_actualiser()


## Effacer ne se rattrape pas : on demande d'abord.
func _demander() -> void:
	if _pret:
		_question.show()
		_annuler.grab_focus()


func _fermer_question() -> void:
	_question.hide()
	_depart.grab_focus()


func _tout_effacer() -> void:
	sauvegarde.tout_effacer()
	_actualiser()
	_fermer_question()
	tout_efface.emit()


func _actualiser() -> void:
	_recommencer.visible = sauvegarde.entamee()
	_record.text = "Meilleure expédition : %d $" % sauvegarde.record if sauvegarde.record > 0 else ""
	for fiche: FicheOutil in _fiches:
		fiche.actualiser(sauvegarde.possede(fiche.outil), fiche.outil == outil_en_main(), sauvegarde.cagnotte)
