class_name Bilan
extends Panneau
## La fin d'une expédition : la facture, l'aventurier, et l'argent qui rejoint la cagnotte.

signal continuer

@onready var _titre: Label = %Titre
@onready var _facture: Label = %Facture
@onready var _aventurier: Label = %Aventurier
@onready var _cagnotte: Label = %Cagnotte
@onready var _record: Label = %Record
@onready var _suite: Button = %Suite


func _ready() -> void:
	super()
	_suite.pressed.connect(func() -> void:
		if _pret:
			continuer.emit())


## « avant » est l'argent en poche au moment de payer.
func annoncer(expedition: Expedition, avant: int, paye: bool, cagnotte: int, nouveau_record: bool) -> void:
	_titre.text = "Expédition réussie !" if paye else "Le feu s'éteint..."
	_titre.modulate = Affichage.OR if paye else Affichage.FROID
	if paye:
		_facture.text = "Bois du feu payé : %d $ sur tes %d $" % [expedition.facture(), avant]
	else:
		_facture.text = "Il te manquait %d $ pour payer le bois (%d $)" % [expedition.facture() - avant, expedition.facture()]
	var captif: ReglagesAventurier = expedition.etage().captif
	_aventurier.visible = captif != null
	if captif != null:
		_aventurier.text = "%s %s" % [captif.nom, "est libre" if expedition.aventurier_libre else "est resté dans la glace"]
	_record.text = "Nouveau record !" if nouveau_record else ""
	_record.visible = nouveau_record
	ouvrir()
	_compter(cagnotte - expedition.recolte, cagnotte, expedition.recolte)
	_suite.grab_focus()


## La cagnotte se remplit sous les yeux du joueur.
func _compter(depart: int, arrivee: int, recolte: int) -> void:
	var ecrire := func(v: float) -> void: _cagnotte.text = "Cagnotte : %d $  (+%d $)" % [roundi(v), recolte]
	ecrire.call(depart)
	var t: Tween = create_tween()
	t.tween_interval(0.4)
	t.tween_method(ecrire, float(depart), float(arrivee), 0.8)
