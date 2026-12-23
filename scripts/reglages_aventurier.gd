class_name ReglagesAventurier
extends Resource
## Un aventurier gelé, puis allié. À modifier dans l'éditeur, dans reglages/aventuriers/.

@export var nom: String = "Le chevalier"
@export var modele: PackedScene
## Agrandit ou réduit le personnage.
@export_range(0.2, 2.0) var echelle: float = 0.62

@export_group("Dans la glace")
## Le grand bloc qui l'enferme.
@export var bloc: ReglagesBloc
## Secondes sans coup avant que la glace se referme.
@export_range(0.2, 10.0) var attente_regel: float = 1.6
## Solidité regagnée par seconde.
@export_range(0.0, 200.0) var regel: float = 30.0
## Énergie qu'il te rend quand tu le libères.
@export_range(0.0, 50.0) var energie_rendue: float = 10.0

@export_group("Libre")
## Ce qu'un de ses coups enlève à un bloc.
@export_range(1.0, 200.0) var puissance: float = 30.0
## Secondes entre deux coups.
@export_range(0.3, 5.0) var cadence: float = 0.9
