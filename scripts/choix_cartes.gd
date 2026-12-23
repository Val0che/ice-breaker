class_name ChoixCartes
extends Panneau
## Entre deux étages : trois cartes au choix. La première est gratuite, les autres se paient.

signal continuer
signal carte_prise

const FICHE: PackedScene = preload("res://scenes/fiche_carte.tscn")

var _expedition: Expedition
var _gratuite: bool = true

@onready var _titre: Label = %Titre
@onready var _argent: Label = %Argent
@onready var _facture: Label = %Facture
@onready var _cartes: HBoxContainer = %Cartes
@onready var _suite: Button = %Suite


func _ready() -> void:
	super()
	_suite.pressed.connect(func() -> void:
		if _pret:
			continuer.emit())


func proposer(expedition: Expedition, gagne: int) -> void:
	_expedition = expedition
	_gratuite = true
	_titre.text = "Étage %d : +%d $" % [expedition.numero, gagne]
	_suite.text = "Étage %d" % (expedition.numero + 1)
	for enfant: Node in _cartes.get_children():
		_cartes.remove_child(enfant)
		enfant.queue_free()
	for carte: ReglagesCarte in expedition.tirer_cartes():
		var fiche: FicheCarte = FICHE.instantiate()
		_cartes.add_child(fiche)
		fiche.montrer(carte)
		fiche.pressed.connect(_sur_clic.bind(fiche))
	_actualiser()
	ouvrir()


func _sur_clic(fiche: FicheCarte) -> void:
	if not _pret or fiche.prise or not _expedition.prendre(fiche.carte, _gratuite):
		return
	_gratuite = false
	fiche.prise = true
	carte_prise.emit()
	_actualiser()


func _actualiser() -> void:
	_argent.text = "Tu as %d $" % _expedition.argent
	var reste: int = _expedition.manches_avant_facture() - 1
	_facture.text = "Bois du feu : %d $, à payer dans %d manche%s" % [_expedition.facture(), reste, "s" if reste > 1 else ""]
	_facture.modulate = Affichage.OR if _expedition.argent >= _expedition.facture() else Affichage.BLANC
	for fiche: FicheCarte in _cartes.get_children():
		fiche.actualiser(_gratuite, _expedition.argent)
	_suite.disabled = _gratuite and _cartes.get_child_count() > 0
	if not _suite.disabled:
		_suite.grab_focus()
