class_name Equipe
extends Node3D
## L'équipe : celui qui est pris dans la glace, et ceux qu'on a déjà libérés.

## Un allié touche ce bloc.
signal frappe(bloc: Bloc, qui: Aventurier)

## Où chacun attend, dans l'ordre où on les a libérés.
const PLACES: Array[Vector3] = [Vector3(-4.5, 0.0, 1.0), Vector3(1.85, 0.0, -2.4), Vector3(4.9, 0.0, -0.75)]

@export var champ: Champ

## Les alliés ne tapent que quand la manche a commencé, sinon ils travailleraient sans que le froid avance.
var au_travail: bool = false:
	set(oui):
		au_travail = oui
		for a: Aventurier in _allies:
			a.au_travail = oui

var _gele: Aventurier
var _allies: Array[Aventurier] = []


## Vide la banquise, puis place les alliés déjà libérés.
func arriver(allies: Array[ReglagesAventurier]) -> void:
	partir()
	for qui: ReglagesAventurier in allies:
		var a: Aventurier = _nouveau()
		_accepter(a)
		a.attendre(qui)


## Enferme quelqu'un, ou le cœur du glacier, dans le grand bloc.
func geler(qui: ReglagesAventurier) -> void:
	_gele = _nouveau()
	_gele.geler(qui)


func est_gele() -> bool:
	return _gele != null


## Celui qui était gelé rejoint les autres.
func liberer() -> void:
	var a: Aventurier = _gele
	_gele = null
	_accepter(a)
	a.au_travail = au_travail
	a.liberer()


## Le cœur du glacier vient de se briser : il disparaît.
func briser_coeur() -> void:
	_gele.queue_free()
	_gele = null


## La manche est finie : ils arrêtent de frapper.
func se_reposer() -> void:
	au_travail = false
	for a: Aventurier in _allies:
		a.se_reposer()


func partir() -> void:
	au_travail = false
	_gele = null
	_allies.clear()
	for enfant: Node in get_children():
		enfant.queue_free()


func _nouveau() -> Aventurier:
	var a := Aventurier.new()
	a.champ = champ
	add_child(a)
	return a


func _accepter(a: Aventurier) -> void:
	a.rang = _allies.size()
	a.maison = PLACES[a.rang % PLACES.size()]
	a.frappe.connect(func(bloc: Bloc) -> void: frappe.emit(bloc, a))
	_allies.append(a)
