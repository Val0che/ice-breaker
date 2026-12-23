class_name ReglagesOutil
extends Resource
## Un outil du magasin. À modifier dans l'éditeur, dans reglages/outils/.

## Sert à la sauvegarde : ne pas le changer une fois le jeu sorti.
@export var id: StringName
@export var nom: String = ""
@export_multiline var texte: String = ""
## Pris dans la cagnotte. 0 = on l'a dès le début.
@export_range(0, 5000) var prix: int = 0

## Multiplie le prix du bois : un meilleur piolet va plus loin, là où le bois est plus cher.
@export_range(0.5, 20.0, 0.1) var prix_du_bois: float = 1.0

@export_group("Coup")
## Ce qu'un coup enlève à un bloc. Un petit bloc a 20 de solidité, un gros 120.
@export_range(1.0, 100.0) var puissance: float = 8.0
## Chance de coup critique (0,07 = 7 %).
@export_range(0.0, 1.0) var critique: float = 0.07

@export_group("Aspect")
@export var couleur_tete: Color = Color(0.78, 0.82, 0.88)
@export var couleur_manche: Color = Color(0.5, 0.26, 0.12)
@export var couleur_cuir: Color = Color(0.62, 0.13, 0.08)
## 0 = mat et rouillé, 1 = poli.
@export_range(0.0, 1.0) var poli: float = 0.7
## Fait briller la tête dans le noir.
@export_range(0.0, 3.0) var lueur: float = 0.0
## Épaisseur de la tête. 1 = normale.
@export_range(0.5, 2.0) var carrure: float = 1.0
