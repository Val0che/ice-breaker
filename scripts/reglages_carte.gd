class_name ReglagesCarte
extends Resource
## Une carte. À modifier dans l'éditeur, dans reglages/cartes/.

## Ajouter un effet à la fin seulement : les fichiers de cartes gardent son numéro.
enum Effet {
	PUISSANCE, ENERGIE, BUTIN, CRITIQUE, ACHARNEMENT, REACTION, SOUPE, TISON,
	RAPIDITE, LARGE, POINT_FAIBLE, DERNIER_SOUFFLE, EQUIPE, DYNAMITE,
	SANG_FROID, OUTIL_DORE, ECHO, SOLITAIRE, GROS_BLOCS, FILON,
}
enum Rarete { COMMUNE, RARE, LEGENDAIRE }

@export var nom: String = ""
## {v} est remplacé par la valeur, {p} par la valeur en pourcentage.
@export_multiline var texte: String = ""
@export var effet: Effet
@export var valeur: float = 1.0
@export var rarete: Rarete = Rarete.COMMUNE
## On ne la propose pas avant d'avoir atteint cet étage.
@export_range(1, 10) var des_etage: int = 1
## Prix quand la carte gratuite est déjà prise.
@export_range(0, 200) var prix: int = 12
## Combien de fois on peut l'avoir dans une expédition.
@export_range(1, 9) var maximum: int = 3


func texte_final() -> String:
	return texte.format({"v": String.num(valeur, 1).trim_suffix(".0").replace(".", ","), "p": roundi(valeur * 100.0)})


func couleur() -> Color:
	return [Color(0.5, 0.82, 1.0), Color(1.0, 0.62, 0.24), Color(1.0, 0.36, 0.42)][rarete]
