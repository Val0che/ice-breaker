class_name FicheCarte
extends Button
## Une carte à l'écran : son symbole, ce qu'elle fait, son prix.

var carte: ReglagesCarte
var prise: bool = false

@onready var _icone: IconeCarte = %Icone
@onready var _nom: Label = %Nom
@onready var _texte: Label = %Texte
@onready var _prix: Label = %Prix


func _ready() -> void:
	mouse_entered.connect(_grossir.bind(1.04))
	mouse_exited.connect(_grossir.bind(1.0))


func montrer(laquelle: ReglagesCarte) -> void:
	carte = laquelle
	_icone.carte = carte
	_nom.text = carte.nom
	_nom.modulate = carte.couleur()
	_texte.text = carte.texte_final()


func actualiser(gratuite: bool, argent: int) -> void:
	disabled = prise or (not gratuite and argent < carte.prix)
	modulate.a = 0.45 if disabled and not prise else 1.0
	if prise:
		_prix.text = "Prise !"
	else:
		_prix.text = "Gratuite" if gratuite else "%d $" % carte.prix


func _grossir(taille: float) -> void:
	pivot_offset = size * 0.5
	create_tween().tween_property(self, "scale", Vector2.ONE * (1.0 if disabled else taille), 0.1)
