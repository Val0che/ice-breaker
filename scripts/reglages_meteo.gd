class_name ReglagesMeteo
extends Resource
## Une météo : ce qui change pendant un étage. À modifier dans l'éditeur, dans reglages/meteos/.

@export var nom: String = ""
## Annoncé avant l'étage, et rappelé en haut de l'écran.
@export_multiline var texte: String = ""
## Multiplie l'énergie volée par le froid.
@export_range(0.5, 5.0) var froid: float = 1.0
## Multiplie la solidité des blocs.
@export_range(0.5, 5.0) var solidite: float = 1.0
## Multiplie la chance de voir un bloc maudit.
@export_range(0.0, 20.0) var maudits: float = 1.0

@export_group("Aspect")
## Lumière de tout le décor. 1 = normale.
@export_range(0.1, 1.5) var lumiere: float = 1.0
## Force du vent et de la neige. 1 = normale.
@export_range(0.5, 8.0) var vent: float = 1.0
