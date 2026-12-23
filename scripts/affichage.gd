class_name Affichage
extends CanvasLayer
## Tout ce qui s'écrit à l'écran : l'objectif, l'énergie, le bloc visé et le résultat.

signal rejouer

const OR := Color(1.0, 0.79, 0.36)
const BLANC := Color(0.93, 0.97, 1.0)
const CHAUD := Color(1.0, 0.62, 0.24)
const FROID := Color(0.5, 0.82, 1.0)

var _objectif: int = 1
var _givre: float = 0.0
var _givre_voulu: float = 0.0
var _rebond: Tween

@onready var _titre: Label = %Titre
@onready var _compte: Label = %Compte
@onready var _barre_pieces: ProgressBar = %BarrePieces
@onready var _energie: Control = %Energie
@onready var _texte_energie: Label = %TexteEnergie
@onready var _barre_energie: ProgressBar = %BarreEnergie
@onready var _bloc_vise: Label = %BlocVise
@onready var _panneau: Control = %Panneau
@onready var _resultat: Label = %Resultat
@onready var _detail: Label = %Detail
@onready var _record: Label = %Record
@onready var _bouton: Button = %Rejouer
@onready var _remplissage: StyleBoxFlat = _barre_energie.get_theme_stylebox("fill")
@onready var _matiere_givre: ShaderMaterial = %Givre.material


func _ready() -> void:
	_bouton.pressed.connect(rejouer.emit)


func debut(objectif: int) -> void:
	_objectif = objectif
	_titre.text = "Récolte %d $" % objectif
	_titre.modulate = BLANC
	_barre_pieces.max_value = objectif
	_barre_pieces.value = 0
	_compte.text = "0 $"
	_compte.modulate = BLANC
	_panneau.hide()
	_energie.show()


func montrer_pieces(pieces: int) -> void:
	_compte.text = "%d $" % pieces
	_barre_pieces.value = pieces - _objectif if pieces >= _objectif else pieces
	_rebondir(_compte, 1.14)


func objectif_atteint(double: bool) -> void:
	_titre.text = "Doublé !" if double else "Objectif atteint ! Vise le double : %d $" % (_objectif * 2)
	_titre.modulate = OR
	_compte.modulate = OR


func montrer_energie(energie: float, part: float) -> void:
	_barre_energie.value = part
	_texte_energie.text = "Énergie %d" % ceili(energie)
	var alerte: float = smoothstep(0.35, 0.1, part)
	_remplissage.bg_color = CHAUD.lerp(FROID, alerte)
	_givre_voulu = smoothstep(0.45, 0.0, part)


## Sous la souris : combien de coups il demande, et combien il rapporte.
func montrer_bloc_vise(ou: Vector2, coups: int, pieces: int) -> void:
	_bloc_vise.text = "%d coup%s · %d $" % [coups, "s" if coups > 1 else "", pieces]
	_bloc_vise.reset_size()
	_bloc_vise.position = ou + Vector2(-_bloc_vise.size.x * 0.5, 26.0)
	_bloc_vise.show()


func cacher_bloc_vise() -> void:
	_bloc_vise.hide()


func dernieres_pieces() -> void:
	_texte_energie.text = "Plus d'énergie !"
	_barre_energie.value = 0.0
	_givre_voulu = 1.0


func verdict(pieces: int, objectif: int, record: int, nouveau_record: bool) -> void:
	var gagne: bool = pieces >= objectif
	_energie.hide()
	_givre_voulu = 0.0 if gagne else 1.0
	if pieces >= objectif * 2:
		_resultat.text = "Doublé !"
	elif gagne:
		_resultat.text = "Gagné !"
	else:
		_resultat.text = "Trop froid…"
	_resultat.modulate = OR if gagne else FROID
	if gagne:
		_detail.text = "Tu as récolté %d $ pour un objectif de %d $." % [pieces, objectif]
	else:
		_detail.text = "Il te manquait %d $." % (objectif - pieces)
	_record.text = "Nouveau record !" if nouveau_record else "Ton record : %d $" % record
	_record.modulate = OR if nouveau_record else BLANC
	_panneau.show()
	_panneau.modulate.a = 0.0
	# Le bouton attend un peu : on tape encore quand la manche s'arrête.
	_bouton.disabled = true
	var t: Tween = create_tween()
	t.tween_property(_panneau, "modulate:a", 1.0, 0.25)
	t.tween_interval(0.35)
	t.tween_callback(func() -> void:
		_bouton.disabled = false
		_bouton.grab_focus())


func _process(delta: float) -> void:
	_givre = lerpf(_givre, _givre_voulu, 1.0 - exp(-delta * 5.0))
	_matiere_givre.set_shader_parameter("force", _givre)


func _rebondir(quoi: Control, force: float) -> void:
	if _rebond != null:
		_rebond.kill()
	quoi.pivot_offset = quoi.size * 0.5
	quoi.scale = Vector2.ONE * force
	_rebond = create_tween()
	_rebond.tween_property(quoi, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
