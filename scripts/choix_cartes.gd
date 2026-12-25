class_name ChoixCartes
extends Panneau
## Entre deux étages : trois cartes au choix. La première est gratuite, les autres se paient.

signal continuer
signal carte_prise

const FICHE: PackedScene = preload("res://scenes/fiche_carte.tscn")

var _expedition: Expedition
var _gratuite: bool = true

@onready var _titre: Label = %Titre
@onready var _suivant: Label = %Suivant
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
	_suivant.text = "Ensuite : %s" % expedition.etage_suivant().but.to_lower()
	if expedition.prochaine_meteo != null:
		_suivant.text = "Ensuite : %s. %s" % [expedition.prochaine_meteo.nom.to_lower(), expedition.prochaine_meteo.texte]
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
	for fiche: FicheCarte in _cartes.get_children():
		fiche.actualiser(_gratuite, _expedition.argent, _expedition.prix(fiche.carte))
	_suite.disabled = _gratuite and _cartes.get_child_count() > 0
	if not _suite.disabled:
		_suite.grab_focus()
