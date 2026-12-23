class_name ReglagesBloc
extends Resource
## Les chiffres d'une taille de bloc. À modifier dans l'éditeur, dans reglages/blocs/.

@export_group("Apparition")
## Plus c'est haut par rapport aux autres tailles, plus on voit ce bloc.
@export_range(0.0, 100.0) var chance: float = 25.0

@export_group("Solidité et butin")
## Solidité. Le vieux piolet enlève 8 par coup, le piolet d'acier 11.
@export_range(1, 5000) var vie: int = 120
## Pièces cachées dans la glace.
@export_range(0, 80) var pieces: int = 17
## Range les pièces au bord du bloc, pour laisser voir ce qu'il y a au milieu.
@export var pieces_au_bord: bool = false

@export_group("Forme")
## Largeur, hauteur, profondeur, en mètres.
@export var taille: Vector3 = Vector3(1.6, 1.7, 1.4)
## En combien de morceaux le bloc se brise.
@export_range(6, 28) var morceaux: int = 26
## Part des morceaux qui tombent avant le coup final (0,4 = 40 %).
@export_range(0.0, 0.8) var part_avant_casse: float = 0.42

@export_group("Aspect")
## Couleur de la glace là où elle est épaisse.
@export var couleur: Color = Color(0.2, 0.6, 0.92)
## Plus c'est haut, moins on voit les pièces à travers.
@export_range(0.0, 2.0) var opacite: float = 0.55


## 1 pour le gros bloc de l'étape 1, moins pour les petits. Règle la force des effets et des sons.
func ampleur() -> float:
	return taille.y / 1.7
