class_name Champ
extends Node3D
## Le lac couvert de blocs : il choisit leur taille, les fait tomber, et trouve celui qu'on vise.

const SCENE_BLOC: PackedScene = preload("res://scenes/bloc.tscn")
const AIMANT: float = 0.35  ## On peut viser à côté d'un bloc d'autant de mètres.
const GROS: int = 2

@export var manche: ReglagesManche
@export var frappe: ReglagesFrappe
@export var matiere_lac: ShaderMaterial

var blocs: Array[Bloc] = []

var _places: Array[Emplacement] = []
var _attentes: PackedFloat32Array
var _ouvert: bool = false
var _hasard := RandomNumberGenerator.new()
## Formes déjà découpées et libres, rangées par taille. En refaire une prend du temps.
var _reserve: Dictionary[ReglagesBloc, Array] = {}


func _ready() -> void:
	_hasard.randomize()
	for enfant: Node in get_children():
		if enfant is Emplacement:
			_places.append(enfant)
	for place: Emplacement in _places:
		var bloc: Bloc = SCENE_BLOC.instantiate()
		add_child(bloc)
		blocs.append(bloc)
	_attentes.resize(_places.size())
	for taille: ReglagesBloc in manche.tailles:
		_reserve[taille] = []
		if _permise(taille):
			for i: int in 3:
				_reserve[taille].append(_nouvelle_forme(taille))


## Vide le lac, puis fait tomber une nouvelle série de blocs.
func remplir() -> void:
	for i: int in blocs.size():
		_liberer(i)
		_attentes[i] = 0.12 + 0.09 * i
	# Toujours un gros bloc au départ, pour avoir un vrai choix dès la première seconde.
	var grandes: Array[int] = []
	for i: int in _places.size():
		if _places[i].taille_max >= GROS:
			grandes.append(i)
	var elue: int = grandes[_hasard.randi() % grandes.size()] if not grandes.is_empty() else -1
	for i: int in _places.size():
		var choix: int = _choisir(_places[i].taille_max)
		if i == elue:
			choix = maxi(choix, _plus_grosse(GROS))
		_poser(i, choix)
	_ouvert = true


## Plus aucun bloc ne tombe.
func fermer() -> void:
	_ouvert = false


## Le bloc visé : {"bloc", "point", "normale"}, ou {} si la souris est loin de tout.
func viser(origine: Vector3, direction: Vector3) -> Dictionary:
	var resultat: Dictionary = {}
	var record: float = INF
	for bloc: Bloc in blocs:
		if not bloc.actif or bloc.ecart(origine, direction) > 0.4:
			continue
		var r: Dictionary = bloc.viser(origine, direction)
		if not r.is_empty() and origine.distance_to(r["point"]) < record:
			record = origine.distance_to(r["point"])
			resultat = r
	if not resultat.is_empty():
		return resultat
	var proche: Bloc = null
	record = AIMANT
	for bloc: Bloc in blocs:
		if bloc.actif and bloc.ecart(origine, direction) < record:
			record = bloc.ecart(origine, direction)
			proche = bloc
	return proche.viser_au_plus_pres(origine, direction) if proche != null else {}


func _process(delta: float) -> void:
	for i: int in blocs.size():
		if _ouvert and blocs[i].casse_fini():
			_attentes[i] -= delta
			if _attentes[i] <= 0.0:
				_poser(i, _choisir(_places[i].taille_max))
	_envoyer_ombres()


func _poser(i: int, taille: int) -> void:
	_liberer(i)
	var reglages: ReglagesBloc = manche.tailles[taille]
	var libres: Array = _reserve[reglages]
	var forme: FormeBloc
	if libres.is_empty():
		forme = _nouvelle_forme(reglages)
	else:
		forme = libres.pop_at(_hasard.randi() % libres.size())
		forme.reparer()
	var ou: Vector3 = _places[i].position + Vector3(_hasard.randf_range(-0.08, 0.08), 0.0, _hasard.randf_range(-0.08, 0.08))
	blocs[i].nouveau(reglages, forme, ou, _hasard.randf_range(-0.35, 0.35), _attentes[i])
	_attentes[i] = frappe.attente_nouveau_bloc


func _liberer(i: int) -> void:
	var forme: FormeBloc = blocs[i].retirer()
	if forme != null:
		_reserve[blocs[i].reglages].append(forme)


func _nouvelle_forme(taille: ReglagesBloc) -> FormeBloc:
	return FormeBloc.new(taille.taille, taille.morceaux, _hasard)


## Aucun bloc ne doit demander une trop grosse part de l'énergie.
func _permise(taille: ReglagesBloc) -> bool:
	return ceilf(float(taille.vie) / frappe.degats) * manche.cout_coup <= manche.energie * manche.part_max


## La plus grosse taille permise, sans dépasser « limite ».
func _plus_grosse(limite: int) -> int:
	for k: int in range(mini(limite, manche.tailles.size() - 1), 0, -1):
		if _permise(manche.tailles[k]):
			return k
	return 0


func _choisir(taille_max: int) -> int:
	var total: float = 0.0
	for taille: ReglagesBloc in manche.tailles:
		total += taille.chance
	var tirage: float = _hasard.randf() * total
	var choix: int = 0
	for k: int in manche.tailles.size():
		tirage -= manche.tailles[k].chance
		if tirage <= 0.0:
			choix = k
			break
	return _plus_grosse(mini(choix, taille_max))


## Dit au lac où sont les blocs, pour qu'il dessine leur ombre et leur lueur.
func _envoyer_ombres() -> void:
	var liste: Array[Vector4] = []
	for bloc: Bloc in blocs:
		liste.append(bloc.ombre())
	liste.resize(12)
	matiere_lac.set_shader_parameter("blocs", liste)
