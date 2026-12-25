class_name ReglagesOutil
extends Resource
## Un outil du magasin. À modifier dans l'éditeur, dans reglages/outils/.

## Sert à la sauvegarde : ne pas le changer une fois le jeu sorti.
@export var id: StringName
@export var nom: String = ""
@export_multiline var texte: String = ""
## Pris dans la cagnotte. 0 = on l'a dès le début.
@export_range(0, 50000) var prix: int = 0

@export_group("Coup")
## Ce qu'un coup enlève à un bloc. Un petit bloc a 20 de solidité, un gros 120.
@export_range(1.0, 100.0) var puissance: float = 8.0
## Chance de coup critique (0,07 = 7 %).
@export_range(0.0, 1.0) var critique: float = 0.07

## Énergie d'un coup, comparée à un coup normal. 0,25 = quatre fois moins.
@export_range(0.05, 3.0) var effort: float = 1.0

@export_group("Geste")
## Secondes entre deux coups. Plus l'outil est lourd, plus c'est long.
@export_range(0.05, 2.0) var cadence: float = 0.38
## Secondes entre le clic et l'impact. Plus court = plus nerveux.
@export_range(0.03, 0.4) var descente: float = 0.075
## Secondes où la tête reste collée à la glace.
@export_range(0.0, 0.3) var contact: float = 0.05
## Jusqu'où on le lève, en degrés.
@export_range(0.0, 45.0) var levee: float = 16.0
## 0 = il remonte tout droit. 1 = il rebondit et se balance.
@export_range(0.0, 1.0) var rebond: float = 0.0

@export_group("Impact")
## Petit arrêt du temps à l'impact, en secondes.
@export_range(0.0, 0.2) var arret_impact: float = 0.045
## Force des secousses de la caméra. 1 = normale.
@export_range(0.0, 3.0) var secousse: float = 1.0
## Quantité d'éclats de glace. 1 = normale.
@export_range(0.0, 3.0) var eclats: float = 1.0
## Combien le bloc tremble sous le coup. 1 = normal.
@export_range(0.0, 4.0) var tremblement: float = 1.0
## Combien la glace se fissure sous le coup (pour l'œil seulement). 1 = normal.
@export_range(0.0, 3.0) var fissures: float = 1.0

@export_group("Aspect et son")
@export var modele: PackedScene
## Un son est tiré au hasard à chaque coup.
@export var sons: Array[AudioStream] = []
