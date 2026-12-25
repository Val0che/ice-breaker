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
## Chaque carte payée ajoute autant de $ au prix des suivantes. Payer le bois remet la hausse à zéro.
@export_range(0, 50) var hausse_par_achat: int = 0
## Jusqu'où une Réaction en chaîne touche les blocs voisins, en mètres.
@export_range(1.0, 6.0) var rayon_reaction: float = 2.9

@export_group("Surprises")
## Une seule à la fois, tirée au hasard selon la « chance_meteo » de l'étage.
@export var meteos: Array[ReglagesMeteo] = []
## Les blocs dorés et maudits.
@export var speciaux: Array[ReglagesSpecial] = []

@export_group("Magasin")
## Du premier outil au meilleur. Le premier est offert.
@export var outils: Array[ReglagesOutil] = []
