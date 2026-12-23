class_name EtiquetteOutil
extends Button
## La zone à cliquer sur un outil accroché au mur, avec son étiquette de prix en bas.

const BLEU := Color(0.5, 0.82, 1.0)
const TERNE := Color(0.72, 0.78, 0.88)

@onready var _carton: PanelContainer = %Carton
@onready var _texte: Label = %Texte
@onready var _fond: StyleBoxFlat = _carton.get_theme_stylebox("panel").duplicate()


func _ready() -> void:
	_carton.add_theme_stylebox_override("panel", _fond)


func actualiser(outil: ReglagesOutil, possede: bool, en_main: bool, choisi: bool, cagnotte: int) -> void:
	tooltip_text = ""
	_fond.border_color = Color.WHITE if choisi else Color(0.3, 0.42, 0.6)
	if en_main:
		_texte.text = "En main"
		_texte.modulate = Affichage.OR
	elif possede:
		_texte.text = "À toi"
		_texte.modulate = Affichage.BLANC
	else:
		_texte.text = Magasin.prix_lisible(outil.prix)
		_texte.modulate = BLEU if cagnotte >= outil.prix else TERNE
