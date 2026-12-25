class_name Expedition
extends Node
## L'expédition en cours : l'étage, la météo, l'argent en poche, l'équipe, les cartes, et ce qu'elles changent.

const Effet := ReglagesCarte.Effet
const ACHARNEMENT_MAX: int = 5  ## Au-delà, un coup de plus n'ajoute plus rien. Le texte de la carte le dit aussi.
const OUTIL_DORE_MAX: int = 15  ## Même chose pour Outil doré.
const DYNAMITE_TOUS_LES: int = 10  ## Et pour Dynamite.
const ESSOUFFLE: float = 0.3  ## Dernier souffle marche sous cette part d'énergie.
const PLUIE_ENERGIE: float = 0.8  ## Ce que Pluie de glace laisse d'énergie.

@export var reglages: ReglagesExpedition
@export var manche: ReglagesManche

var outil: ReglagesOutil
var numero: int = 1  ## L'étage, à partir de 1.
var argent: int = 0
var recolte: int = 0  ## Tout ce qu'on a gagné, même déjà dépensé.
var cartes: Dictionary[ReglagesCarte, int] = {}
var achats: int = 0  ## Cartes payées depuis la dernière facture. Chacune rend les suivantes plus chères.
var factures_payees: int = 0
var equipe: Array[ReglagesAventurier] = []  ## Les aventuriers libérés : ils restent jusqu'à la fin de l'expédition.
var coeur_brise: bool = false
var casses: int = 0  ## Blocs cassés depuis le départ.
var meteo: ReglagesMeteo  ## Vide = temps calme.
var prochaine_meteo: ReglagesMeteo  ## Tirée d'avance, pour l'annoncer pendant le choix des cartes.


func commencer(avec: ReglagesOutil) -> void:
	outil = avec
	numero = 1
	argent = 0
	recolte = 0
	cartes.clear()
	achats = 0
	factures_payees = 0
	equipe.clear()
	coeur_brise = false
	casses = 0
	meteo = null
	prochaine_meteo = _tirer_meteo()


func monter() -> void:
	numero += 1
	meteo = prochaine_meteo
	prochaine_meteo = _tirer_meteo()


func etage() -> ReglagesEtage:
	return reglages.etages[numero - 1]


## L'étage d'après. Au dernier, c'est encore lui.
func etage_suivant() -> ReglagesEtage:
	return reglages.etages[mini(numero, reglages.etages.size() - 1)]


func dernier_etage() -> bool:
	return numero >= reglages.etages.size()


func gagner(combien: int) -> void:
	argent += combien
	recolte += combien


## Le premier aventurier de l'expédition : c'est lui qu'on voit à l'accueil.
func premier_captif() -> ReglagesAventurier:
	for e: ReglagesEtage in reglages.etages:
		if e.captif != null:
			return e.captif
	return null


func _tirer_meteo() -> ReglagesMeteo:
	if reglages.meteos.is_empty() or randf() >= etage_suivant().chance_meteo:
		return null
	return reglages.meteos.pick_random()


# --- La facture de bois du feu

## Vrai quand toutes les factures sont payées : il ne reste que le glacier.
func plus_de_facture() -> bool:
	return factures_payees >= reglages.factures.size()


## La prochaine facture à payer.
func facture() -> int:
	return reglages.factures[mini(factures_payees, reglages.factures.size() - 1)]


## Combien de manches il reste à jouer avant de payer, celle-ci comprise.
func manches_avant_facture() -> int:
	return (factures_payees + 1) * reglages.manches_par_facture - numero + 1


## Vrai si on doit payer à la fin de cette manche.
func facture_due() -> bool:
	return not plus_de_facture() and manches_avant_facture() == 1


## Paie si possible. Renvoie faux si on n'a pas assez : l'expédition s'arrête.
func payer_facture() -> bool:
	if argent < facture():
		return false
	argent -= facture()
	factures_payees += 1
	achats = 0
	return true


# --- Les cartes

## Tire des cartes différentes, sans celles qu'on a déjà au maximum ni celles qui ne serviraient à rien.
func tirer_cartes() -> Array[ReglagesCarte]:
	var libres: Array[ReglagesCarte] = []
	for c: ReglagesCarte in reglages.cartes:
		if cartes.get(c, 0) < c.maximum and numero + 1 >= c.des_etage and _utile(c):
			libres.append(c)
	libres.shuffle()
	return libres.slice(0, reglages.choix)


func _utile(carte: ReglagesCarte) -> bool:
	match carte.effet:
		Effet.EQUIPE: return not equipe.is_empty()
		Effet.SOLITAIRE: return equipe.is_empty()
	return true


## Ce que coûte une carte maintenant.
func prix(carte: ReglagesCarte) -> int:
	return roundi((carte.prix + achats * reglages.hausse_par_achat) * etage_suivant().prix_cartes)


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
	return outil.puissance + total(Effet.PUISSANCE) + total(Effet.OUTIL_DORE) * mini(floori(argent / 100.0), OUTIL_DORE_MAX)


## La puissance d'un coup, après « affilee » coups de suite sur le même bloc.
## « intact » : le bloc n'a encore rien reçu. « part_energie » : ce qu'il nous reste, de 0 à 1.
func puissance_coup(affilee: int, intact: bool, part_energie: float) -> float:
	var p: float = puissance() + total(Effet.ACHARNEMENT) * mini(affilee, ACHARNEMENT_MAX)
	if intact:
		p *= 1.0 + total(Effet.POINT_FAIBLE)
	if part_energie < ESSOUFFLE:
		p *= 1.0 + total(Effet.DERNIER_SOUFFLE)
	if equipe.is_empty():
		p *= 1.0 + total(Effet.SOLITAIRE)
	return p


## La force d'un allié. Elle monte avec la glace, pour qu'il reste utile jusqu'au bout.
func puissance_allie(qui: ReglagesAventurier) -> float:
	return qui.puissance * etage().solidite * (1.0 + total(Effet.EQUIPE))


func critique() -> float:
	return outil.critique + total(Effet.CRITIQUE)


## Secondes entre deux coups.
func cadence() -> float:
	return outil.cadence / (1.0 + total(Effet.RAPIDITE))


func energie_max() -> float:
	var pluie: float = PLUIE_ENERGIE if total(Effet.GROS_BLOCS) > 0.0 else 1.0
	return (manche.energie + total(Effet.ENERGIE)) * pluie


# --- Ce que l'étage, la météo et les cartes changent aux blocs

func solidite() -> float:
	return etage().solidite * (meteo.solidite if meteo != null else 1.0)


## Multiplie l'énergie volée par le froid.
func froid() -> float:
	return etage().froid * (meteo.froid if meteo != null else 1.0)


## Multiplie les pièces cachées dans les blocs.
func butin() -> float:
	return etage().butin * (1.0 + total(Effet.BUTIN))


## Chance qu'un bloc qui tombe soit de ce genre.
func chance_special(genre: ReglagesSpecial) -> float:
	if numero < genre.des_etage:
		return 0.0
	if genre.maudit:
		return genre.chance * (meteo.maudits if meteo != null else 1.0)
	return genre.chance * (1.0 + total(Effet.FILON))


## Aucun bloc ordinaire ne doit demander une trop grosse part de l'énergie.
## « plus » : ce qu'un bloc doré ou maudit a de solidité en plus.
func bloc_permis(bloc: ReglagesBloc, plus: float = 1.0) -> bool:
	return ceilf(bloc.vie * solidite() * plus / puissance()) * manche.cout_coup * outil.effort <= energie_max() * manche.part_max
