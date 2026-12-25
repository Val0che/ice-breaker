class_name ReglagesSpecial
extends Resource
## Un bloc qui sort de l'ordinaire : doré ou maudit. À modifier dans l'éditeur, dans reglages/blocs_speciaux/.

@export var nom: String = ""
## Premier étage où on peut en voir.
@export_range(1, 10) var des_etage: int = 4
## Chance qu'un bloc qui tombe soit de ce genre (0,05 = 5 %).
@export_range(0.0, 1.0) var chance: float = 0.05
## Multiplie la solidité du bloc.
@export_range(0.2, 10.0) var solidite: float = 1.0
## Multiplie ce que vaut chacune de ses pièces.
@export_range(1, 20) var valeur: int = 3
## Énergie perdue quand il casse.
@export_range(0.0, 30.0) var cout_energie: float = 0.0
@export var maudit: bool = false

@export_group("Aspect")
@export var couleur: Color = Color(1.0, 0.7, 0.2)
@export_range(0.0, 2.0) var opacite: float = 0.55
