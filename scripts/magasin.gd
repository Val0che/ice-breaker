class_name Magasin
extends Panneau
## La page du magasin : on clique un outil au mur pour le voir de près, on l'achète avec la cagnotte, puis on part.

signal partir
signal retour
signal achat

const ETIQUETTE: PackedScene = preload("res://scenes/etiquette_outil.tscn")

@export var expedition: ReglagesExpedition
@export var sauvegarde: Sauvegarde
@export var atelier: Atelier

var _etiquettes: Array[EtiquetteOutil] = []
var _regarde: ReglagesOutil

@onready var _zone: Control = %Etiquettes
@onready var _fiche: FicheOutil = %Fiche
@onready var _depart: Button = %Partir
@onready var _retour: Button = %Retour


func _ready() -> void:
	super()
	atelier.accrocher(expedition.outils)
	for i: int in expedition.outils.size():
		var etiquette: EtiquetteOutil = ETIQUETTE.instantiate()
		_zone.add_child(etiquette)
		etiquette.pressed.connect(_regarder.bind(expedition.outils[i]))
		etiquette.focus_entered.connect(atelier.survoler.bind(i))
		etiquette.mouse_entered.connect(atelier.survoler.bind(i))
		etiquette.focus_exited.connect(atelier.survoler.bind(-1))
		etiquette.mouse_exited.connect(atelier.survoler.bind(-1))
		_etiquettes.append(etiquette)
	_fiche.acheter.connect(_acheter)
	_depart.pressed.connect(func() -> void:
		if _pret:
			partir.emit())
	_retour.pressed.connect(func() -> void:
		if _pret:
			retour.emit())


func ouvrir(attente: float = ATTENTE) -> void:
	super(attente)
	atelier.montrer()
	_regarde = outil_en_main()
	_actualiser()
	_depart.grab_focus()


func fermer() -> void:
	super()
	atelier.hide()


func outil_en_main() -> ReglagesOutil:
	for outil: ReglagesOutil in expedition.outils:
		if outil.id == sauvegarde.outil_en_main and sauvegarde.possede(outil):
			return outil
	return expedition.outils[0]


## 1200 s'écrit « 1 200 $ ».
static func prix_lisible(prix: int) -> String:
	return "%d %03d $" % [prix / 1000, prix % 1000] if prix >= 1000 else "%d $" % prix


## Un outil qu'on a déjà passe directement en main. Les autres, on les regarde.
func _regarder(outil: ReglagesOutil) -> void:
	if not _pret:
		return
	_regarde = outil
	if sauvegarde.possede(outil):
		sauvegarde.prendre(outil)
	_actualiser()


func _acheter() -> void:
	if _pret and sauvegarde.acheter(_regarde):
		_actualiser()
		_depart.grab_focus()
		achat.emit()


func _actualiser() -> void:
	var en_main: ReglagesOutil = outil_en_main()
	atelier.choisir(expedition.outils.find(_regarde))
	atelier.empiler(sauvegarde.cagnotte)
	_fiche.montrer(_regarde, en_main, expedition.outils, sauvegarde.possede(_regarde), sauvegarde.cagnotte)
	for i: int in _etiquettes.size():
		var outil: ReglagesOutil = expedition.outils[i]
		_etiquettes[i].actualiser(outil, sauvegarde.possede(outil), outil == en_main, outil == _regarde, sauvegarde.cagnotte)


func _process(_delta: float) -> void:
	if not visible:
		return
	for i: int in _etiquettes.size():
		var cadre: Rect2 = atelier.cadre(i)
		_etiquettes[i].position = cadre.position
		_etiquettes[i].size = cadre.size


func _unhandled_input(event: InputEvent) -> void:
	if visible and _pret and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		retour.emit()
