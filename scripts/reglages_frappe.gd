class_name ReglagesFrappe
extends Resource
## Les chiffres du coup de piolet. À modifier dans l'éditeur, dans reglages/frappe.tres.

@export_group("Coup")
@export_range(1, 20) var degats: int = 1
## Secondes entre deux coups.
@export_range(0.1, 1.0) var cadence: float = 0.38
## Secondes entre le clic et l'impact. Plus court = plus nerveux.
@export_range(0.03, 0.2) var descente: float = 0.075
## Chance de coup critique (0,07 = 7 %).
@export_range(0.0, 1.0) var critique: float = 0.07
@export_range(1, 10) var multiplicateur_critique: int = 3

@export_group("Sensation")
## Petit arrêt du temps à chaque impact, en secondes.
@export_range(0.0, 0.2) var arret_impact: float = 0.045
## Durée du ralenti quand le bloc casse, en secondes.
@export_range(0.0, 1.0) var ralenti_casse: float = 0.28
## Force des secousses de la caméra.
@export_range(0.0, 3.0) var secousse: float = 1.0
## Éclats de glace projetés à chaque coup.
@export_range(0, 60) var eclats_par_coup: int = 16
## Secondes avant qu'un nouveau bloc tombe.
@export_range(0.2, 3.0) var attente_nouveau_bloc: float = 0.9
