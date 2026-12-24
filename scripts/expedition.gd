class_name Expedition
extends Node
## L'expédition en cours : l'étage, l'argent en poche, les cartes, et ce qu'elles changent.

const Effet := ReglagesCarte.Effet
const ACHARNEMENT_MAX: int = 5  ## Au-delà, un coup de plus n'ajoute plus rien. Le texte de la carte le dit aussi.

@export var reglages: ReglagesExpedition
@export var manche: ReglagesManche

var outil: ReglagesOutil
var numero: int = 1  ## L'étage, à partir de 1.
var argent: int = 0
var recolte: int = 0  ## Tout ce qu'on a gagné, même déjà dépensé.
var cartes: Dictionary[ReglagesCarte, int] = {}
var achats: int = 0  ## Combien de cartes on a payées. Chacune rend les suivantes plus chères.
var aventurier_libre: bool = false


func commencer(avec: ReglagesOutil) -> void:
	outil = avec
	numero = 1
	argent = 0
	recolte = 0
	cartes.clear()
	achats = 0
	aventurier_libre = false


func etage() -> ReglagesEtage:
	return reglages.etages[numero - 1]


func dernier_etage() -> bool:
	return numero >= reglages.etages.size()


func gagner(combien: int) -> void:
	argent += combien
	recolte += combien


# --- La facture de bois du feu

## La prochaine facture à payer.
func facture() -> int:
	var rang: int = ceili(float(numero) / reglages.manches_par_facture) - 1
	return reglages.factures[mini(rang, reglages.factures.size() - 1)]


## Combien de manches il reste à jouer avant de payer, celle-ci comprise.
func manches_avant_facture() -> int:
	return reglages.manches_par_facture - (numero - 1) % reglages.manches_par_facture


## Paie si possible. Renvoie faux si on n'a pas assez : l'expédition s'arrête.
func payer_facture() -> bool:
	if argent < facture():
		return false
	argent -= facture()
	return true


# --- Les cartes

## Tire des cartes différentes, sans celles qu'on a déjà au maximum.
func tirer_cartes() -> Array[ReglagesCarte]:
	var libres: Array[ReglagesCarte] = []
	for c: ReglagesCarte in reglages.cartes:
		if cartes.get(c, 0) < c.maximum:
			libres.append(c)
	libres.shuffle()
	return libres.slice(0, reglages.choix)


## Ce que coûte une carte maintenant.
func prix(carte: ReglagesCarte) -> int:
	return carte.prix + achats * reglages.hausse_par_achat


func prendre(carte: ReglagesCarte, gratuite: bool) -> bool:
	if not gratuite:
		if argent < prix(carte):
			return false
		argent -= prix(carte)
		achats += 1
	cartes[carte] = cartes.get(carte, 0) + 1
	return true


## La somme de toutes les cartes qui ont cet effet.
func total(effet: ReglagesCarte.Effet) -> float:
	var somme: float = 0.0
	for c: ReglagesCarte in cartes:
		if c.effet == effet:
			somme += c.valeur * cartes[c]
	return somme


# --- Ce que l'outil et les cartes donnent ensemble

func puissance() -> float:
	return outil.puissance + total(Effet.PUISSANCE)


## La puissance d'un coup, après « affilee » coups de suite sur le même bloc.
func puissance_coup(affilee: int) -> float:
	return puissance() + total(Effet.ACHARNEMENT) * mini(affilee, ACHARNEMENT_MAX)


func critique() -> float:
	return outil.critique + total(Effet.CRITIQUE)


func energie_max() -> float:
	return manche.energie + total(Effet.ENERGIE)


## Multiplie les pièces cachées dans les blocs.
func butin() -> float:
	return etage().butin * (1.0 + total(Effet.BUTIN))


## Aucun bloc ordinaire ne doit demander une trop grosse part de l'énergie.
func bloc_permis(bloc: ReglagesBloc) -> bool:
	return ceilf(bloc.vie * etage().solidite / puissance()) * manche.cout_coup * outil.effort <= energie_max() * manche.part_max
