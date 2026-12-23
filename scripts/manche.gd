class_name Manche
extends Node
## Les règles d'une manche : l'énergie descend, les pièces montent. À zéro d'énergie, c'est fini.

signal record_battu
signal plus_d_energie

enum Etat { ATTENTE, EN_COURS, FINIE }

@export var reglages: ReglagesManche

var etat: Etat = Etat.ATTENTE
var energie: float = 0.0
var pieces: int = 0
var record: int = 0  ## Meilleure récolte depuis le lancement du jeu.


func preparer() -> void:
	etat = Etat.ATTENTE
	energie = reglages.energie
	pieces = 0


## Un coup vient de porter, sur un bloc ou par terre. Le premier lance la manche, et le froid avec.
func coup_porte(au_sol: bool = false) -> void:
	if etat == Etat.ATTENTE:
		etat = Etat.EN_COURS
	_perdre(reglages.cout_sol if au_sol else reglages.cout_coup)


func piece_gagnee() -> void:
	pieces += 1
	if record > 0 and pieces == record + 1:
		record_battu.emit()


func peut_frapper() -> bool:
	return etat != Etat.FINIE


## À appeler quand toutes les pièces sont rangées. Renvoie vrai si le record précédent est battu.
func faire_les_comptes() -> bool:
	var battu: bool = record > 0 and pieces > record
	record = maxi(record, pieces)
	return battu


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
