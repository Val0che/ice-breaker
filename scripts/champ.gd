class_name Champ
extends Node3D
## Le lac couvert de blocs : il choisit leur taille, les fait tomber, et trouve celui qu'on vise.

const SCENE_BLOC: PackedScene = preload("res://scenes/bloc.tscn")
const AIMANT: float = 0.15  ## On peut viser à côté d'un bloc d'autant de mètres.
const GROS: int = 2
const PLACE_CAPTIF: float = 1.95  ## Le grand bloc a besoin d'autant de mètres autour de lui.

@export var manche: ReglagesManche
@export var frappe: ReglagesFrappe
@export var matiere_lac: ShaderMaterial
## Dit quels blocs sont permis, et combien ils cachent de pièces.
@export var expedition: Expedition

var blocs: Array[Bloc] = []
var captif: Bloc  ## Le grand bloc qui enferme l'aventurier.

var _places: Array[Emplacement] = []
var _place_captif: Emplacement
var _fermees: Array[bool] = []  ## Places condamnées par le grand bloc.
var _attentes: PackedFloat32Array
var _ouvert: bool = false
var _hasard := RandomNumberGenerator.new()
## Formes déjà découpées et libres, rangées par taille. En refaire une prend du temps.
var _reserve: Dictionary[ReglagesBloc, Array] = {}


func _ready() -> void:
	_hasard.randomize()
	for enfant: Node in get_children():
		if enfant is Emplacement:
			if (enfant as Emplacement).pour_captif:
				_place_captif = enfant
			else:
				_places.append(enfant)
	for place: Emplacement in _places:
		var bloc: Bloc = SCENE_BLOC.instantiate()
		add_child(bloc)
		blocs.append(bloc)
	captif = SCENE_BLOC.instantiate()
	add_child(captif)
	_attentes.resize(_places.size())
	_fermees.resize(_places.size())
	for taille: ReglagesBloc in manche.tailles:
		_reserve[taille] = []
		if taille.chance > 0.0 and taille != manche.tailles[-1]:
			for i: int in 3:
				_reserve[taille].append(_nouvelle_forme(taille))


## Vide le lac, puis fait tomber une nouvelle série de blocs.
func remplir() -> void:
	_poser_captif()
	for i: int in blocs.size():
		_liberer(i)
		_attentes[i] = 0.12 + 0.09 * i
	# Toujours un gros bloc au départ, pour avoir un vrai choix dès la première seconde.
	var grandes: Array[int] = []
	for i: int in _places.size():
		if _places[i].taille_max >= GROS and not _fermees[i]:
			grandes.append(i)
	var elue: int = grandes[_hasard.randi() % grandes.size()] if not grandes.is_empty() else -1
	for i: int in _places.size():
		if _fermees[i]:
			continue
		_poser(i, GROS if i == elue else 0)
	_ouvert = true


## Plus aucun bloc ne tombe.
func fermer() -> void:
	_ouvert = false


func est_ouvert() -> bool:
	return _ouvert


## Enlève tous les blocs, sans rien casser.
func vider() -> void:
	fermer()
	for i: int in blocs.size():
		_liberer(i)
	captif.retirer()


## Tous les blocs, y compris celui de l'aventurier.
func tous() -> Array[Bloc]:
	var liste: Array[Bloc] = blocs.duplicate()
	liste.append(captif)
	return liste


## Les blocs posés autour de celui-ci.
func voisins(bloc: Bloc, rayon: float) -> Array[Bloc]:
	var liste: Array[Bloc] = []
	for b: Bloc in tous():
		if b != bloc and b.actif and b.global_position.distance_to(bloc.global_position) <= rayon:
			liste.append(b)
	return liste


## Le grand bloc tombe au milieu, et condamne les places trop proches.
func _poser_captif() -> void:
	captif.retirer()
	_fermees.fill(false)
	var qui: ReglagesAventurier = expedition.etage().captif
	if qui == null:
		return
	for i: int in _places.size():
		_fermees[i] = _places[i].position.distance_to(_place_captif.position) < PLACE_CAPTIF
	var pieces: int = roundi(qui.bloc.pieces * expedition.butin())
	captif.nouveau(qui.bloc, _nouvelle_forme(qui.bloc), _place_captif.position, 0.12, 0.5, qui.bloc.vie, pieces, expedition.etage().valeur_piece)
	captif.attente_regel = qui.attente_regel
	captif.regel = qui.regel


## Pour l'accueil : le grand bloc seul sur la glace, tourné vers la caméra.
func exposer(qui: ReglagesAventurier, cap: float) -> void:
	vider()
	captif.nouveau(qui.bloc, _nouvelle_forme(qui.bloc), _place_captif.position, cap, 0.0, qui.bloc.vie, qui.bloc.pieces)


## Le bloc visé : {"bloc", "point", "normale"}, ou {} si la souris est loin de tout.
func viser(origine: Vector3, direction: Vector3) -> Dictionary:
	var resultat: Dictionary = {}
	var record: float = INF
	for bloc: Bloc in tous():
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
	for bloc: Bloc in tous():
		if bloc.actif and bloc.ecart(origine, direction) < record:
			record = bloc.ecart(origine, direction)
			proche = bloc
	return proche.viser_au_plus_pres(origine, direction) if proche != null else {}


func _process(delta: float) -> void:
	for i: int in blocs.size():
		if _ouvert and not _fermees[i] and blocs[i].casse_fini():
			_attentes[i] -= delta
			if _attentes[i] <= 0.0:
				_poser(i)
	_envoyer_ombres()


## Fait tomber un nouveau bloc à cette place, d'au moins « taille_min » si l'outil est assez fort.
func _poser(i: int, taille_min: int = 0) -> void:
	_liberer(i)
	var genre: ReglagesSpecial = _tirer_special()
	var plus: float = genre.solidite if genre != null else 1.0
	var taille: int = maxi(_choisir(_places[i].taille_max, plus), _plus_grosse(taille_min, plus))
	var reglages: ReglagesBloc = manche.tailles[taille]
	var libres: Array = _reserve[reglages]
	var forme: FormeBloc
	if libres.is_empty():
		forme = _nouvelle_forme(reglages)
	else:
		forme = libres.pop_at(_hasard.randi() % libres.size())
		forme.reparer()
	var ou: Vector3 = _places[i].position + Vector3(_hasard.randf_range(-0.08, 0.08), 0.0, _hasard.randf_range(-0.08, 0.08))
	# Un reste de pièce devient une chance d'en avoir une de plus.
	var pieces: int = floori(reglages.pieces * expedition.butin() + _hasard.randf())
	blocs[i].nouveau(reglages, forme, ou, _hasard.randf_range(-0.35, 0.35), _attentes[i],
		reglages.vie * expedition.solidite() * plus, pieces,
		expedition.etage().valeur_piece * (genre.valeur if genre != null else 1), genre)
	_attentes[i] = frappe.attente_nouveau_bloc


func _liberer(i: int) -> void:
	var forme: FormeBloc = blocs[i].retirer()
	if forme != null:
		_reserve[blocs[i].reglages].append(forme)


func _nouvelle_forme(taille: ReglagesBloc) -> FormeBloc:
	return FormeBloc.new(taille.taille, taille.morceaux, _hasard)


## La plus grosse taille permise, sans dépasser « limite ».
func _plus_grosse(limite: int, plus: float) -> int:
	for k: int in range(mini(limite, manche.tailles.size() - 1), 0, -1):
		if expedition.bloc_permis(manche.tailles[k], plus):
			return k
	return 0


## Doré, maudit, ou rien.
func _tirer_special() -> ReglagesSpecial:
	var tirage: float = _hasard.randf()
	for genre: ReglagesSpecial in expedition.reglages.speciaux:
		tirage -= expedition.chance_special(genre)
		if tirage < 0.0:
			return genre
	return null


## La chance d'une taille. Pluie de glace double celle des gros.
func _chance(k: int) -> float:
	return manche.tailles[k].chance * (1.0 + (expedition.total(ReglagesCarte.Effet.GROS_BLOCS) if k >= GROS else 0.0))


func _choisir(taille_max: int, plus: float) -> int:
	var total: float = 0.0
	for k: int in manche.tailles.size():
		total += _chance(k)
	var tirage: float = _hasard.randf() * total
	var choix: int = 0
	for k: int in manche.tailles.size():
		tirage -= _chance(k)
		if tirage <= 0.0:
			choix = k
			break
	return _plus_grosse(mini(choix, taille_max), plus)


## Dit au lac où sont les blocs, pour qu'il dessine leur ombre et leur lueur.
func _envoyer_ombres() -> void:
	var liste: Array[Vector4] = []
	for bloc: Bloc in tous():
		liste.append(bloc.ombre())
	liste.resize(12)
	matiere_lac.set_shader_parameter("blocs", liste)
