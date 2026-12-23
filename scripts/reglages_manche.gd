class_name ReglagesManche
extends Resource
## Les chiffres d'une manche. À modifier dans l'éditeur, dans reglages/manche.tres.

@export_group("Énergie")
## Énergie au début de la manche.
@export_range(5.0, 200.0) var energie: float = 34.0
## Énergie dépensée par coup de piolet.
@export_range(0.0, 10.0) var cout_coup: float = 1.0
## Énergie dépensée quand on tape par terre. 0 = gratuit.
@export_range(0.0, 10.0) var cout_sol: float = 1.0
## Énergie volée par le froid à chaque seconde, dès le premier coup.
@export_range(0.0, 5.0) var froid: float = 0.4
## Après ce nombre de secondes, le froid mord de plus en plus fort. Empêche une manche sans fin.
@export_range(0.0, 120.0) var froid_monte_apres: float = 12.0
## Ce que le froid gagne alors chaque seconde.
@export_range(0.0, 1.0) var froid_monte: float = 0.15

@export_group("Blocs")
## Un bloc qui demande plus que cette part de l'énergie n'apparaît pas (0,45 = 45 %).
@export_range(0.1, 1.0) var part_max: float = 0.45
## De la plus petite à la plus grosse.
@export var tailles: Array[ReglagesBloc] = []
