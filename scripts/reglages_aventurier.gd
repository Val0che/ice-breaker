class_name ReglagesAventurier
extends Resource
## Un aventurier gelé, puis allié. À modifier dans l'éditeur, dans reglages/aventuriers/.

## EPEE : frappe un bloc. SEISME : frappe aussi tous les blocs autour. ECLAIR : foudroie de loin plusieurs blocs.
## AUCUNE : ce n'est pas un aventurier, c'est le cœur du glacier.
enum Arme { EPEE, SEISME, ECLAIR, AUCUNE }

@export var nom: String = "Le chevalier"
@export var modele: PackedScene
## Agrandit ou réduit le personnage.
@export_range(0.2, 2.0) var echelle: float = 0.62
@export var arme: Arme = Arme.EPEE
## Son geste d'attaque, dans le modèle.
@export var geste: String = "1H_Melee_Attack_Chop"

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
## Ce qu'un de ses coups enlève à un bloc. Multiplié par la solidité de l'étage : il reste utile jusqu'au bout.
@export_range(1.0, 200.0) var puissance: float = 30.0
## Secondes entre deux coups.
@export_range(0.3, 5.0) var cadence: float = 0.9
## Séisme : jusqu'où ça tremble, en mètres. Éclair : combien de blocs il touche.
@export_range(1.0, 10.0) var portee: float = 3.0
