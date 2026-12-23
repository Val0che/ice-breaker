class_name ReglagesExpedition
extends Resource
## Les chiffres d'une expédition. À modifier dans l'éditeur, dans reglages/expedition.tres.

@export var etages: Array[ReglagesEtage] = []

@export_group("Bois du feu")
## Prix du bois, à payer après chaque série de manches. Un prix par facture.
## C'est le chiffre à monter pour durcir, à baisser pour adoucir.
@export var factures: Array[int] = [200]
@export_range(1, 10) var manches_par_facture: int = 3

@export_group("Cartes")
@export var cartes: Array[ReglagesCarte] = []
## Combien de cartes on propose entre deux étages.
@export_range(1, 5) var choix: int = 3
## Jusqu'où une Réaction en chaîne touche les blocs voisins, en mètres.
@export_range(1.0, 6.0) var rayon_reaction: float = 2.9

@export_group("Magasin")
## Du premier outil au meilleur. Le premier est offert.
@export var outils: Array[ReglagesOutil] = []


## Le prix du bois pour cet outil, arrondi à la dizaine.
func facture_avec(outil: ReglagesOutil, rang: int = 0) -> int:
	return roundi(factures[mini(rang, factures.size() - 1)] * outil.prix_du_bois / 10.0) * 10
