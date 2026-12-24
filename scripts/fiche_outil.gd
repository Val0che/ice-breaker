class_name FicheOutil
extends PanelContainer
## Un outil sur l'étagère du magasin : il tourne sur lui-même, avec sa puissance et son prix.

signal choisi

const TAILLE: float = 2.5  ## Longueur d'un outil dans la vitrine.
const CADRE := Color(0.2, 0.3, 0.48)
const CADRE_EN_MAIN := Color(1.0, 0.7, 0.28)

var outil: ReglagesOutil

@onready var _pivot: Node3D = %Pivot
@onready var _nom: Label = %Nom
@onready var _texte: Label = %Texte
@onready var _puissance: Label = %Puissance
@onready var _bouton: Button = %Bouton
@onready var _cadre: StyleBoxFlat = get_theme_stylebox("panel").duplicate()


func _ready() -> void:
	add_theme_stylebox_override("panel", _cadre)
	_bouton.pressed.connect(choisi.emit)


func montrer(lequel: ReglagesOutil) -> void:
	outil = lequel
	var modele: ModeleOutil = outil.modele.instantiate()
	modele.toujours_devant = false
	%Modele.add_child(modele)
	# Chaque outil est agrandi ou réduit pour tenir dans la vitrine.
	var boite: AABB = modele.boite()
	modele.scale = Vector3.ONE * TAILLE / boite.get_longest_axis_size()
	modele.position = -boite.get_center() * modele.scale
	_nom.text = outil.nom
	_texte.text = outil.texte
	_puissance.text = "Puissance %d" % roundi(outil.puissance)
	if outil.cadence < 0.2:
		_puissance.text += " × %d/s" % roundi(1.0 / outil.cadence)


func actualiser(possede: bool, en_main: bool, cagnotte: int) -> void:
	_cadre.border_color = CADRE_EN_MAIN if en_main else CADRE
	_bouton.disabled = en_main or (not possede and cagnotte < outil.prix)
	if en_main:
		_bouton.text = "En main"
	elif possede:
		_bouton.text = "Prendre"
	else:
		_bouton.text = "Acheter %d $" % outil.prix


func _process(delta: float) -> void:
	if is_visible_in_tree():
		_pivot.rotate_y(delta * 0.7)
