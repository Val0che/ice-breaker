class_name ReglagesBanquise
extends Resource
## Comment la banquise bouge sur l'eau. À modifier dans l'éditeur, dans reglages/banquise.tres.

## Force du mouvement quand un bloc casse. 0 = la banquise ne bouge plus du tout.
@export_range(0.0, 3.0, 0.05) var force: float = 1.0

@export_group("Quand un bloc casse")
## Degrés d'inclinaison pour un gros bloc cassé au bord. Un petit bloc fait beaucoup moins.
@export_range(0.0, 6.0, 0.1) var inclinaison: float = 2.2
## Mètres dont elle s'enfonce pour un gros bloc.
@export_range(0.0, 0.5, 0.01) var enfoncement: float = 0.12
## Même quand plusieurs blocs cassent d'un coup, elle ne penche jamais plus que ça, en degrés.
@export_range(0.5, 8.0, 0.1) var inclinaison_max: float = 3.5
## Quand un bloc tombe du ciel : part du mouvement d'une casse.
@export_range(0.0, 1.0, 0.05) var arrivee: float = 0.3

@export_group("Balancement")
## Secondes pour un aller-retour. Plus long = plus lourd et plus calme.
@export_range(0.6, 5.0, 0.1) var duree: float = 1.7
## Plus c'est haut, plus vite elle se calme.
@export_range(0.05, 1.0, 0.05) var calme: float = 0.25
## Degrés de la houle, tout le temps, même quand rien ne casse.
@export_range(0.0, 1.0, 0.05) var houle: float = 0.25
