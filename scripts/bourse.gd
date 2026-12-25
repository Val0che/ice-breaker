class_name Bourse
extends CanvasLayer
## Le petit panneau d'argent, visible sur tous les écrans : ce qu'on a en poche face au prix du bois, et la cagnotte.

var _cagnotte: float = 0.0
var _poche: int = -1
var _compteur: Tween
var _rebond: Tween

@onready var _ligne_poche: Control = %LignePoche
@onready var _texte_poche: Label = %Poche
@onready var _detail: Label = %Detail
@onready var _texte_cagnotte: Label = %Cagnotte
@onready var _piece: Control = %Piece
@onready var _coffre: Control = %Coffre


func _ready() -> void:
	_piece.draw.connect(_dessiner_piece)
	_coffre.draw.connect(_dessiner_coffre)


## Au magasin, il n'y a que la cagnotte.
func au_magasin(cagnotte: int) -> void:
	_ligne_poche.hide()
	_detail.hide()
	_poche = -1
	_texte_cagnotte.add_theme_font_size_override("font_size", 34)
	montrer_cagnotte(cagnotte)


## En expédition : l'argent en poche, sur le prix du bois à payer.
func montrer_poche(expedition: Expedition, manches_restantes: int) -> void:
	_texte_cagnotte.add_theme_font_size_override("font_size", 22)
	_ligne_poche.show()
	_detail.show()
	if expedition.plus_de_facture():
		_texte_poche.text = "%d $" % expedition.argent
		_texte_poche.modulate = Affichage.OR
		_detail.text = "plus de bois à payer"
	else:
		_texte_poche.text = "%d / %d $" % [expedition.argent, expedition.facture()]
		_texte_poche.modulate = Affichage.OR if expedition.argent >= expedition.facture() else Affichage.BLANC
		match manches_restantes:
			0: _detail.text = "bois du feu à payer"
			1: _detail.text = "bois du feu, à la fin de la manche"
			_: _detail.text = "bois du feu, dans %d manches" % manches_restantes
	if expedition.argent != _poche and _poche >= 0:
		_rebondir()
	_poche = expedition.argent


## La facture est passée : ce qui reste, ou ce qui manquait.
func facture_reglee(expedition: Expedition, paye: bool) -> void:
	if paye:
		_texte_poche.text = "%d $" % expedition.argent
	_detail.text = "bois du feu payé" if paye else "pas assez pour le bois"


## La cagnotte défile jusqu'à sa nouvelle valeur.
func montrer_cagnotte(cagnotte: int) -> void:
	if _compteur != null:
		_compteur.kill()
	_compteur = create_tween()
	_compteur.tween_method(_ecrire_cagnotte, _cagnotte, float(cagnotte), 0.7)


func _ecrire_cagnotte(v: float) -> void:
	_cagnotte = v
	_texte_cagnotte.text = "Cagnotte : %d $" % roundi(v)


func _rebondir() -> void:
	if _rebond != null:
		_rebond.kill()
	_texte_poche.pivot_offset = _texte_poche.size * 0.5
	_texte_poche.scale = Vector2.ONE * 1.14
	_rebond = create_tween()
	_rebond.tween_property(_texte_poche, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _dessiner_piece() -> void:
	var c: Vector2 = _piece.size * 0.5
	var r: float = minf(c.x, c.y)
	_piece.draw_circle(c, r, Color(0.55, 0.3, 0.05))
	_piece.draw_circle(c, r * 0.88, Color(1.0, 0.74, 0.28))
	_piece.draw_arc(c, r * 0.6, 0.0, TAU, 32, Color(0.72, 0.42, 0.08), r * 0.13, true)


func _dessiner_coffre() -> void:
	var t: Vector2 = _coffre.size
	_coffre.draw_rect(Rect2(0, t.y * 0.45, t.x, t.y * 0.5), Color(0.45, 0.25, 0.13))
	_coffre.draw_rect(Rect2(0, t.y * 0.12, t.x, t.y * 0.3), Color(0.6, 0.35, 0.18))
	_coffre.draw_rect(Rect2(t.x * 0.4, t.y * 0.34, t.x * 0.2, t.y * 0.28), Color(1.0, 0.79, 0.36))
