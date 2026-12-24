class_name Atelier
extends Node3D
## La boutique en 3D : les outils accrochés au mur, celui qu'on regarde qui avance et tourne, et les pièces de la cagnotte sur le comptoir.

const HAUT: float = 1.32  ## Hauteur du haut des outils.
const PLACES: Array[float] = [-3.15, -2.12, -1.09, -0.06, 0.97]
## Longueur de chaque outil au mur : on sent la lignée grandir.
const LONGUEURS: Array[float] = [1.85, 2.2, 2.3, 1.6, 2.2]
const VALEUR_PIECE: int = 20  ## Une pièce sur le comptoir pour autant de $.
const PILES: int = 30
const PAR_PILE: int = 7

var _supports: Array[Node3D] = []  ## Avance et recule.
var _pivots: Array[Node3D] = []  ## Tourne.
var _caps: Array[float] = []  ## Comment chacun est tourné au mur.
var _choisi: int = 0
var _survole: int = -1
var _bruit := FastNoiseLite.new()
var _chaleur: float = 0.0

@onready var _camera: Camera3D = $Camera
@onready var _foyer: OmniLight3D = $Foyer
@onready var _projecteur: OmniLight3D = $Projecteur
@onready var _tas: MultiMeshInstance3D = $Tas
@onready var _cheville: MeshInstance3D = $Cheville


func _ready() -> void:
	_chaleur = _foyer.light_energy
	_bruit.frequency = 0.2
	hide()


func accrocher(outils: Array[ReglagesOutil]) -> void:
	for i: int in outils.size():
		var support := Node3D.new()
		var pivot := Node3D.new()
		var modele: ModeleOutil = outils[i].modele.instantiate()
		modele.toujours_devant = false
		add_child(support)
		support.add_child(pivot)
		pivot.add_child(modele)
		var boite: AABB = modele.boite()
		var taille: float = LONGUEURS[i] / boite.size.y
		modele.scale = Vector3.ONE * taille
		# L'outil tourne autour de son milieu, et pend par le haut.
		modele.position = -boite.get_center() * taille
		support.position = Vector3(PLACES[i], HAUT - LONGUEURS[i] * 0.5, 0.0)
		pivot.rotation.y = modele.cap_mur
		_caps.append(modele.cap_mur)
		_supports.append(support)
		_pivots.append(pivot)
		if i > 0:
			var cheville: MeshInstance3D = _cheville.duplicate()
			add_child(cheville)
			cheville.position.x = PLACES[i]


func montrer() -> void:
	show()
	_camera.make_current()


func choisir(i: int) -> void:
	_choisi = i


## -1 : aucun.
func survoler(i: int) -> void:
	_survole = i


## La place d'un outil à l'écran, du haut de sa tête jusqu'à son étiquette.
func cadre(i: int) -> Rect2:
	var a: Vector2 = _camera.unproject_position(Vector3(PLACES[i] - 0.5, HAUT + 0.12, 0.0))
	var b: Vector2 = _camera.unproject_position(Vector3(PLACES[i] + 0.5, -1.45, 0.0))
	return Rect2(a, b - a)


## Des piles de pièces, d'autant plus que la cagnotte est pleine.
func empiler(cagnotte: int) -> void:
	var nombre: int = mini(ceili(float(cagnotte) / VALEUR_PIECE), PILES * PAR_PILE)
	var hasard := RandomNumberGenerator.new()
	hasard.seed = 7
	var hauteurs: Array[int] = []
	hauteurs.resize(PILES)
	hauteurs.fill(0)
	if _tas.multimesh.instance_count != PILES * PAR_PILE:
		_tas.multimesh.instance_count = PILES * PAR_PILE
	for n: int in nombre:
		# Les premières piles montent d'abord, chacune à sa hauteur.
		var pile: int = hasard.randi_range(0, mini(PILES - 1, 2 + n / 5))
		while hauteurs[pile] >= PAR_PILE:
			pile = (pile + 1) % PILES
		var rangee: int = pile % 2
		var x: float = -0.62 + 0.235 * (pile / 2) + rangee * 0.12
		var decale := Vector3(hasard.randf_range(-0.012, 0.012), hauteurs[pile] * 0.036, hasard.randf_range(-0.012, 0.012))
		var tourne := Basis(Vector3.UP, hasard.randf() * TAU)
		_tas.multimesh.set_instance_transform(n, Transform3D(tourne, Vector3(x, 0.02, -0.16 + rangee * 0.24) + decale))
		hauteurs[pile] += 1
	_tas.multimesh.visible_instance_count = nombre


func _process(delta: float) -> void:
	if not visible:
		return
	var t: float = Time.get_ticks_msec() * 0.001
	_foyer.light_energy = _chaleur * (1.0 + _bruit.get_noise_1d(t * 22.0) * 0.14 + _bruit.get_noise_1d(t * 6.0 + 50.0) * 0.12)
	var doux: float = 1.0 - exp(-delta * 9.0)
	for i: int in _supports.size():
		var avance: float = 1.3 if i == _choisi else (0.22 if i == _survole else 0.0)
		_supports[i].position.z = lerpf(_supports[i].position.z, avance, doux)
		# En s'approchant, il s'écarterait du milieu de l'image : on le ramène à sa place.
		var oeil: Vector3 = _camera.position
		_supports[i].position.x = lerpf(PLACES[i], oeil.x, _supports[i].position.z / oeil.z)
		if i == _choisi:
			_pivots[i].rotation.y = wrapf(_pivots[i].rotation.y + delta * 0.8, -PI, PI)
		else:
			_pivots[i].rotation.y = lerp_angle(_pivots[i].rotation.y, _caps[i], doux)
	_projecteur.position.x = lerpf(_projecteur.position.x, PLACES[_choisi] + 0.5, doux)
	# Sur un écran étroit, on garde toute la largeur du mur.
	var ecran: Vector2 = get_viewport().get_visible_rect().size
	_camera.keep_aspect = Camera3D.KEEP_WIDTH if ecran.x / ecran.y < 1280.0 / 720.0 else Camera3D.KEEP_HEIGHT
	_camera.fov = 50.94 if _camera.keep_aspect == Camera3D.KEEP_WIDTH else 30.0
	# Sur un écran très large, le mur reste à gauche et la fiche à droite.
	_camera.position.x = maxf(ecran.x / ecran.y - 1280.0 / 720.0, 0.0) * 0.6
