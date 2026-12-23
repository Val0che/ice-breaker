class_name ReglagesEtage
extends Resource
## Un étage de l'expédition. À modifier dans l'éditeur, dans reglages/etages/.

## Ce qu'on demande au joueur, en quelques mots.
@export var but: String = "Récolte un maximum de pièces"
## Multiplie la solidité des blocs.
@export_range(0.5, 10.0) var solidite: float = 1.0
## Multiplie les pièces cachées dans les blocs.
@export_range(0.5, 10.0) var butin: float = 1.0
## L'aventurier gelé au milieu du lac. Vide = personne.
@export var captif: ReglagesAventurier
