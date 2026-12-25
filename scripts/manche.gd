class_name Manche
extends Node
## Les règles d'une manche : l'énergie descend, les pièces montent. À zéro d'énergie, c'est fini.

signal plus_d_energie

enum Etat { ATTENTE, EN_COURS, FINIE }

@export var reglages: ReglagesManche

var etat: Etat = Etat.FINIE
var energie: float = 0.0
var energie_max: float = 1.0
var pieces: int = 0  ## L'argent gagné dans la manche, en $.
var froid: float = 1.0  ## Multiplie le froid. Vient de la météo.

var _duree: float = 0.0


func preparer(energie_de_depart: float) -> void:
	etat = Etat.ATTENTE
	energie_max = energie_de_depart
	energie = energie_max
	pieces = 0
	_duree = 0.0


## Un coup vient de porter, sur un bloc ou par terre. « effort » vient de l'outil. Le premier lance la manche, et le froid avec.
func coup_porte(au_sol: bool = false, effort: float = 1.0) -> void:
	if etat == Etat.ATTENTE:
		etat = Etat.EN_COURS
	_perdre((reglages.cout_sol if au_sol else reglages.cout_coup) * effort)


## Un bloc maudit vient de casser.
func voler_energie(combien: float) -> void:
	_perdre(combien)


## Le cœur du glacier est brisé : plus besoin d'énergie.
func arreter() -> void:
	etat = Etat.FINIE


func rendre_energie(combien: float) -> void:
	if etat != Etat.FINIE:
		energie = minf(energie + combien, energie_max)


func peut_frapper() -> bool:
	return etat != Etat.FINIE


## 1 = plein d'énergie, 0 = gelé.
func part_energie() -> float:
	return energie / energie_max


func _process(delta: float) -> void:
	if etat != Etat.EN_COURS:
		return
	_duree += delta
	_perdre((reglages.froid + reglages.froid_monte * maxf(_duree - reglages.froid_monte_apres, 0.0)) * froid * delta)


func _perdre(combien: float) -> void:
	if etat != Etat.EN_COURS:
		return
	energie = maxf(energie - combien, 0.0)
	if energie <= 0.0:
		etat = Etat.FINIE
		plus_d_energie.emit()
