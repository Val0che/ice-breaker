class_name ReglagesBloc
extends Resource
## Les chiffres d'un bloc de glace. À modifier dans l'éditeur, dans reglages/bloc.tres.

@export_group("Solidité et butin")
## Nombre de coups normaux pour casser le bloc.
@export_range(1, 60) var vie: int = 12
## Pièces cachées dans la glace.
@export_range(0, 40) var pieces: int = 17

@export_group("Forme")
## Largeur, hauteur, profondeur, en mètres.
@export var taille: Vector3 = Vector3(1.6, 1.7, 1.4)
## En combien de morceaux le bloc se brise.
@export_range(8, 28) var morceaux: int = 26
## Part des morceaux qui tombent avant le coup final (0,4 = 40 %).
@export_range(0.0, 0.8) var part_avant_casse: float = 0.42

@export_group("Aspect")
## Couleur de la glace là où elle est épaisse.
@export var couleur: Color = Color(0.2, 0.6, 0.92)
## Plus c'est haut, moins on voit les pièces à travers.
@export_range(0.0, 2.0) var opacite: float = 0.55
