class_name ReglagesFrappe
extends Resource
## Ce qui est commun à tous les outils (puissance, rythme et impact de chacun : reglages/outils/). À modifier dans l'éditeur, dans reglages/frappe.tres.

@export_group("Coup")
## Un critique frappe autant de fois plus fort. Sa chance dépend de l'outil et des cartes.
@export_range(1, 10) var multiplicateur_critique: int = 3

@export_group("Sensation")
## Durée du ralenti quand le bloc casse, en secondes.
@export_range(0.0, 1.0) var ralenti_casse: float = 0.28
## Force des secousses de la caméra, tous outils confondus.
@export_range(0.0, 3.0) var secousse: float = 1.0
## Éclats de glace projetés à chaque coup.
@export_range(0, 60) var eclats_par_coup: int = 16
## Secondes avant qu'un nouveau bloc tombe.
@export_range(0.2, 3.0) var attente_nouveau_bloc: float = 0.9
