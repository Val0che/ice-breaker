class_name Bilan
extends Panneau
## La fin d'une expédition : jusqu'où on est allé, l'équipe, et l'argent qui rejoint la cagnotte.

signal continuer

@onready var _titre: Label = %Titre
@onready var _detail: Label = %Detail
@onready var _equipe: Label = %Equipe
@onready var _cagnotte: Label = %Cagnotte
@onready var _record: Label = %Record
@onready var _suite: Button = %Suite


func _ready() -> void:
	super()
	_suite.pressed.connect(func() -> void:
		if _pret:
			continuer.emit())


## « reste » : ce qu'il restait de la glace du cœur, de 0 à 1. Ne sert qu'au dernier étage.
func annoncer(expedition: Expedition, reste: float, nouveau_record: bool) -> void:
	_titre.modulate = Affichage.OR if expedition.coeur_brise else Affichage.FROID
	if expedition.coeur_brise:
		_titre.text = "Le glacier est brisé !"
		_detail.text = "Tu as traversé les %d étages." % expedition.numero
	elif expedition.facture_due():
		_titre.text = "Le feu s'éteint..."
		_detail.text = "Étage %d sur %d. Il te manquait %d $ pour payer le bois (%d $)." % [expedition.numero,
			expedition.reglages.etages.size(), expedition.facture() - expedition.argent, expedition.facture()]
	else:
		_titre.text = "Le cœur du glacier tient bon..."
		_detail.text = "Il restait %d %% de sa glace." % ceili(reste * 100.0)
	_equipe.visible = not expedition.equipe.is_empty()
	_equipe.text = "Ton équipe : " + ", ".join(expedition.equipe.map(func(a: ReglagesAventurier) -> String: return a.nom.to_lower()))
	_record.text = "Nouveau record !" if nouveau_record else ""
	_record.visible = nouveau_record
	ouvrir()
	_cagnotte.text = "+%d $ dans ta cagnotte" % expedition.recolte
	_suite.grab_focus()
