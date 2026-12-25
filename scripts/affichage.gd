class_name Affichage
extends CanvasLayer
## Tout ce qui s'écrit à l'écran pendant une manche : le but, l'énergie, les cartes.

const OR := Color(1.0, 0.79, 0.36)
const BLANC := Color(0.93, 0.97, 1.0)
const CHAUD := Color(1.0, 0.62, 0.24)
const FROID := Color(0.5, 0.82, 1.0)
const MAUDIT := Color(0.8, 0.55, 1.0)
const FLOTTANTS_MAX: int = 12

var _givre: float = 0.0
var _givre_voulu: float = 0.0

@onready var _ecran: Control = $Ecran
@onready var _titre: Label = %Titre
@onready var _meteo: Label = %Meteo
@onready var _captif: Control = %Captif
@onready var _barre_captif: ProgressBar = %BarreCaptif
@onready var _texte_captif: Label = %TexteCaptif
@onready var _main: HFlowContainer = %Main
@onready var _flottants: Control = %Flottants
@onready var _texte_energie: Label = %TexteEnergie
@onready var _barre_energie: ProgressBar = %BarreEnergie
@onready var _remplissage: StyleBoxFlat = _barre_energie.get_theme_stylebox("fill")
@onready var _matiere_givre: ShaderMaterial = %Givre.material


func debut(expedition: Expedition) -> void:
	_titre.text = "Étage %d / %d : %s" % [expedition.numero, expedition.reglages.etages.size(), expedition.etage().but.to_lower()]
	_titre.modulate = BLANC
	_meteo.visible = expedition.meteo != null
	if expedition.meteo != null:
		_meteo.text = "%s : %s" % [expedition.meteo.nom, expedition.meteo.texte]
	_captif.visible = expedition.etage().captif != null
	_texte_captif.text = ""
	_montrer_cartes(expedition)
	_ecran.show()


func cacher() -> void:
	_ecran.hide()
	_givre_voulu = 0.0


func montrer_energie(energie: float, part: float) -> void:
	_barre_energie.value = part
	_texte_energie.text = "Énergie %d" % ceili(energie)
	var alerte: float = smoothstep(0.35, 0.1, part)
	_remplissage.bg_color = CHAUD.lerp(FROID, alerte)
	_givre_voulu = smoothstep(0.45, 0.0, part)


## Où en est la glace du grand bloc. Elle se referme si on arrête de frapper.
func montrer_captif(bloc: Bloc) -> void:
	_barre_captif.value = 1.0 - bloc.usure()
	_texte_captif.text = "La glace se referme !" if bloc.regele() else ""


func aventurier_libre(nom: String) -> void:
	_captif.hide()
	_titre.text = "%s est libre !" % nom
	_titre.modulate = OR


func glacier_brise() -> void:
	_captif.hide()
	_titre.text = "Le glacier est brisé !"
	_titre.modulate = OR


func dernieres_pieces() -> void:
	_texte_energie.text = "Plus d'énergie !"
	_barre_energie.value = 0.0
	_givre_voulu = 1.0


## Un mot qui monte et s'efface, à l'endroit de l'action.
func flotter(texte: String, ou: Vector2, couleur: Color, taille: int = 30) -> void:
	if _flottants.get_child_count() >= FLOTTANTS_MAX:
		return
	var l := Label.new()
	l.text = texte
	l.add_theme_font_size_override("font_size", taille)
	l.modulate = couleur
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flottants.add_child(l)
	l.reset_size()
	l.pivot_offset = l.size * 0.5
	l.position = ou - l.size * 0.5
	l.scale = Vector2.ONE * 0.5
	var t: Tween = l.create_tween()
	t.tween_property(l, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(l, "position:y", l.position.y - 70.0, 0.85).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(l, "modulate:a", 0.0, 0.3).set_delay(0.55)
	t.tween_callback(l.queue_free)


## Les cartes qu'on a, en petit, en bas à gauche.
func _montrer_cartes(expedition: Expedition) -> void:
	for enfant: Node in _main.get_children():
		enfant.queue_free()
	for c: ReglagesCarte in expedition.cartes:
		var icone := IconeCarte.new()
		icone.custom_minimum_size = Vector2(38, 38)
		icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icone.carte = c
		icone.nombre = expedition.cartes[c]
		_main.add_child(icone)


func _process(delta: float) -> void:
	_givre = lerpf(_givre, _givre_voulu, 1.0 - exp(-delta * 5.0))
	_matiere_givre.set_shader_parameter("force", _givre)
