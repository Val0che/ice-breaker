class_name FicheOutil
extends PanelContainer
## La fiche de l'outil qu'on regarde : ses qualités, comparées à l'outil en main, et son prix.

signal acheter

const MIEUX := Color(0.55, 0.95, 0.6)
const MOINS := Color(1.0, 0.6, 0.55)

@onready var _nom: Label = %Nom
@onready var _texte: Label = %Texte
@onready var _puissance: Label = %Puissance
@onready var _vitesse: Label = %Vitesse
@onready var _critique: Label = %Critique
@onready var _barre_puissance: ProgressBar = %BarrePuissance
@onready var _barre_vitesse: ProgressBar = %BarreVitesse
@onready var _barre_critique: ProgressBar = %BarreCritique
@onready var _etat: Label = %Etat
@onready var _acheter: Button = %Acheter


func _ready() -> void:
	_acheter.pressed.connect(acheter.emit)


## « tous » sert d'échelle : la barre est pleine pour le meilleur outil du magasin.
func montrer(outil: ReglagesOutil, en_main: ReglagesOutil, tous: Array[ReglagesOutil], possede: bool, cagnotte: int) -> void:
	_nom.text = outil.nom
	_texte.text = outil.texte
	var puissance := func(o: ReglagesOutil) -> float: return o.puissance
	var vitesse := func(o: ReglagesOutil) -> float: return 1.0 / o.cadence
	var critique := func(o: ReglagesOutil) -> float: return o.critique
	_comparer(_barre_puissance, _puissance, puissance, outil, en_main, tous)
	_comparer(_barre_vitesse, _vitesse, vitesse, outil, en_main, tous)
	_comparer(_barre_critique, _critique, critique, outil, en_main, tous)
	_puissance.text = "%d" % roundi(outil.puissance)
	_vitesse.text = ("%.1f / s" % (1.0 / outil.cadence)).replace(".", ",")
	_critique.text = "%d %%" % roundi(outil.critique * 100.0)
	_acheter.visible = not possede
	_acheter.disabled = cagnotte < outil.prix
	_acheter.text = "Acheter %s" % Magasin.prix_lisible(outil.prix)
	_etat.visible = possede or _acheter.disabled
	if possede:
		_etat.text = "En main"
		_etat.modulate = Affichage.OR
	else:
		_etat.text = "Il te manque %s" % Magasin.prix_lisible(outil.prix - cagnotte)
		_etat.modulate = Affichage.FROID


## Le chiffre est vert s'il est meilleur que celui de l'outil en main, rouge s'il est moins bon.
func _comparer(barre: ProgressBar, chiffre: Label, mesure: Callable, outil: ReglagesOutil, en_main: ReglagesOutil, tous: Array[ReglagesOutil]) -> void:
	var maximum: float = 0.0
	for o: ReglagesOutil in tous:
		maximum = maxf(maximum, mesure.call(o))
	var valeur: float = mesure.call(outil)
	var t: Tween = create_tween()
	t.tween_property(barre, "value", valeur / maximum, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	var ecart: float = valeur - mesure.call(en_main)
	chiffre.modulate = Color.WHITE if absf(ecart) < 0.001 else (MIEUX if ecart > 0.0 else MOINS)
