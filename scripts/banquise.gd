class_name Banquise
extends Node3D
## La plaque de glace qui flotte, avec tout ce qui est posé dessus : elle s'enfonce et penche là où un bloc casse, puis se balance et se calme.

const BORD: float = 4.5  ## À cette distance du milieu, en mètres, elle penche à fond.

## Les bords ne montent et ne descendent pas plus que ça par rapport à l'eau : au-delà, la mer recouvrirait la glace.
const PENCHE_SUR_L_EAU: float = 1.2  ## En degrés.
const HAUT_SUR_L_EAU: float = 0.08  ## En mètres.

@export var reglages: ReglagesBanquise
## La mer. Elle se soulève avec la glace quand le mouvement est fort.
@export var eau: Node3D

## Inclinaison en radians (x et z), et hauteur en mètres (y).
var _pose := Vector3.ZERO
var _vitesse := Vector3.ZERO
var _temps: float = 0.0

@onready var _eau_au_repos: Transform3D = eau.transform


## Quelque chose de lourd bouge à cet endroit. « ampleur » vaut 1 pour un gros bloc.
func pousser(point: Vector3, ampleur: float) -> void:
	var ici: Vector3 = to_local(point) / BORD
	var bras: Vector2 = Vector2(ici.x, ici.z).limit_length(1.0)
	var angle: float = deg_to_rad(reglages.inclinaison)
	# On donne une vitesse, pas une position : le mouvement part en douceur.
	_vitesse += Vector3(bras.y * angle, -reglages.enfoncement, -bras.x * angle) * _poids(ampleur) * _elan()


## La vague d'une casse : les autres blocs sautent, les plus proches d'abord et le plus haut.
func faire_sursauter(blocs: Array[Bloc], point: Vector3, ampleur: float) -> void:
	for b: Bloc in blocs:
		var loin: float = b.global_position.distance_to(point)
		var part: float = 1.0 - loin / reglages.portee_sursaut
		if part > 0.0:
			b.sursauter(reglages.sursaut * reglages.force * _poids(ampleur) * part, loin / reglages.vitesse_vague, point)


func _process(delta: float) -> void:
	_temps += delta
	var raideur: float = pow(TAU / reglages.duree, 2.0)
	var frein: float = 2.0 * reglages.calme * TAU / reglages.duree
	# Par petits pas, pour rester stable quand l'image saccade.
	var reste: float = minf(delta, 0.1)
	while reste > 0.0:
		var pas: float = minf(reste, 1.0 / 60.0)
		reste -= pas
		_vitesse += (-_pose * raideur - _vitesse * frein) * pas
		_pose += _vitesse * pas
	var penche: Vector2 = _adoucir(Vector2(_pose.x, _pose.z), deg_to_rad(reglages.inclinaison_max))
	var haut: float = _adoucir(Vector2(_pose.y, 0.0), reglages.enfoncement * 1.6).x
	penche += Vector2(sin(_temps * 0.9), sin(_temps * 0.63 + 1.0)) * deg_to_rad(reglages.houle)
	haut += sin(_temps * 0.75 + 2.0) * reglages.houle * 0.06
	penche *= reglages.force
	haut *= reglages.force
	transform = _incliner(penche, haut)
	eau.transform = _incliner(penche - _adoucir(penche, deg_to_rad(PENCHE_SUR_L_EAU)),
		haut - _adoucir(Vector2(haut, 0.0), HAUT_SUR_L_EAU).x) * _eau_au_repos


func _incliner(penche: Vector2, haut: float) -> Transform3D:
	return Transform3D(Basis.from_euler(Vector3(penche.x, 0.0, penche.y)), Vector3.UP * haut)


## Un petit bloc est deux fois moins haut qu'un gros, mais sa casse doit se voir aussi.
func _poids(ampleur: float) -> float:
	return pow(ampleur, 0.7)


## La vitesse de départ qui mène le ressort juste à l'inclinaison demandée.
func _elan() -> float:
	var c: float = minf(reglages.calme, 0.99)
	var amorti: float = sqrt(1.0 - c * c)
	return TAU / reglages.duree * exp(c / amorti * atan2(amorti, c))


## S'approche de la limite sans jamais la dépasser, ni s'arrêter net.
func _adoucir(v: Vector2, limite: float) -> Vector2:
	var l: float = v.length()
	return v / l * limite * tanh(l / limite) if l > 0.0 and limite > 0.0 else Vector2.ZERO
