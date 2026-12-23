class_name Emplacement
extends Marker3D
## Une place sur le lac où un bloc peut tomber. Déplace-la dans scenes/champ.tscn.

## La plus grosse taille acceptée ici : 0 petit, 1 moyen, 2 gros, 3 géant.
@export_range(0, 3) var taille_max: int = 3
## Réservée au grand bloc qui enferme un aventurier.
@export var pour_captif: bool = false
