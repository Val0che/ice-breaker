class_name ReglagesEtage
extends Resource
## Un étage de l'expédition. À modifier dans l'éditeur, dans reglages/etages/.

## Ce qu'on demande au joueur, en quelques mots.
@export var but: String = "Récolte un maximum de pièces"
## Multiplie la solidité des blocs.
@export_range(0.5, 20.0) var solidite: float = 1.0
## Multiplie l'énergie volée par le froid : plus on monte, plus il mord.
@export_range(0.5, 5.0) var froid: float = 1.0
## Multiplie le nombre de pièces cachées dans les blocs.
@export_range(0.5, 10.0) var butin: float = 1.0
## Ce que vaut chaque pièce, en $. Monte avec les étages, pour ne pas remplir l'écran de pièces.
@export_range(1, 50) var valeur_piece: int = 1
## Multiplie le prix des cartes proposées juste avant cet étage.
@export_range(0.5, 20.0) var prix_cartes: float = 1.0
## L'aventurier gelé au milieu du lac, ou le cœur du glacier. Vide = personne.
@export var captif: ReglagesAventurier
## Chance d'avoir une météo spéciale (0,6 = 60 %).
@export_range(0.0, 1.0) var chance_meteo: float = 0.0
