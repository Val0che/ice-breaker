class_name Manche
extends Node
## Les règles d'une manche : l'énergie descend, les pièces montent, puis on compare à l'objectif.

signal objectif_atteint
signal double_atteint
signal plus_d_energie

enum Etat { ATTENTE, EN_COURS, FINIE }

@export var reglages: ReglagesManche

var etat: Etat = Etat.ATTENTE
var energie: float = 0.0
var pieces: int = 0


func preparer() -> void:
	etat = Etat.ATTENTE
	energie = reglages.energie
	pieces = 0


## Un coup vient de toucher la glace. Le premier lance la manche, et le froid avec.
func coup_porte() -> void:
	if etat == Etat.ATTENTE:
		etat = Etat.EN_COURS
	_perdre(reglages.cout_coup)


func piece_gagnee() -> void:
	pieces += 1
	if pieces == reglages.objectif:
		objectif_atteint.emit()
	elif pieces == reglages.objectif * 2:
		double_atteint.emit()


func peut_frapper() -> bool:
	return etat != Etat.FINIE


func gagnee() -> bool:
	return pieces >= reglages.objectif


## 1 = plein d'énergie, 0 = gelé.
func part_energie() -> float:
	return energie / reglages.energie


func _process(delta: float) -> void:
	if etat == Etat.EN_COURS:
		_perdre(reglages.froid * delta)


func _perdre(combien: float) -> void:
	if etat != Etat.EN_COURS:
		return
	energie = maxf(energie - combien, 0.0)
	if energie <= 0.0:
		etat = Etat.FINIE
		plus_d_energie.emit()
