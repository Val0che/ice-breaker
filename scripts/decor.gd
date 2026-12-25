class_name Decor
extends Node3D
## Le lieu : le sol (glace et neige de la banquise), les marques qu'on y laisse, et le feu de bois, qui faiblit avec l'énergie.

const MARQUES: int = 12  ## Autant que dans lac.gdshader.
const FLOCONS: int = 300
const DUREE_MARQUE: float = 6.0
const BORD_GLACE: float = 1.36  ## Sous la neige, la glace continue jusque-là.
const BORD_EAU: float = 1.42  ## Là où la banquise s'arrête.

@export var matiere_neige: Material
@export var matiere_lac: ShaderMaterial
## Demi-largeur et demi-profondeur de la glace, en mètres.
@export var lac: Vector2 = Vector2(5.9, 3.9)

## 1 = pleine énergie, le feu brûle fort. 0 = il ne reste que des braises.
var chaleur: float = 1.0

## Les derniers coups sur le lac : x, z, force (1 = neuve, 0 = effacée), hasard.
var _marques: Array[Vector4] = []
var _marque_suivante: int = 0
var _chaleur_douce: float = 1.0
var _bruit := FastNoiseLite.new()

@onready var _lampe: OmniLight3D = $Lampe
@onready var _feu: Feu = $Feu
@onready var _flocons: CPUParticles3D = $Neige
@onready var _air: Environment = ($Ciel as WorldEnvironment).environment
@onready var _exposition: float = _air.tonemap_exposure
@onready var _energie: float = _lampe.light_energy


func _ready() -> void:
	_bruit.seed = 11
	_bruit.frequency = 0.22
	_bruit.fractal_octaves = 4
	_marques.resize(MARQUES)
	_former_banquise()
	# Le feu est posé sur la neige, là où elle est.
	_feu.position.y = maxf(_hauteur(_feu.position.x, _feu.position.z), 0.0)
	RenderingServer.global_shader_parameter_set("position_lampe", _lampe.global_position)


func _process(delta: float) -> void:
	var t: float = Time.get_ticks_msec() * 0.001
	var v: float = 1.0 + _bruit.get_noise_1d(t * 22.0) * 0.16 + _bruit.get_noise_1d(t * 6.0 + 50.0) * 0.12
	_chaleur_douce = lerpf(_chaleur_douce, chaleur, 1.0 - exp(-delta * 4.0))
	var vive: float = lerpf(0.3, 1.0, smoothstep(0.0, 0.6, _chaleur_douce))
	_lampe.light_energy = _energie * v * vive
	_feu.force = sqrt(_chaleur_douce)
	RenderingServer.global_shader_parameter_set("chaleur_lampe", vive)
	for i: int in MARQUES:
		_marques[i].z = maxf(_marques[i].z - delta / DUREE_MARQUE, 0.0)
	matiere_lac.set_shader_parameter("marques", _marques)


## Change la lumière et le vent. Vide = temps calme.
func meteo(m: ReglagesMeteo) -> void:
	var lumiere: float = m.lumiere if m != null else 1.0
	var vent: float = m.vent if m != null else 1.0
	create_tween().tween_property(_air, "tonemap_exposure", _exposition * lumiere, 0.8)
	_flocons.speed_scale = vent
	_flocons.direction = Vector3(-0.4 * vent, -1.0, 0.0)
	var nombre: int = roundi(FLOCONS * minf(vent, 3.0))
	if _flocons.amount != nombre:
		_flocons.amount = nombre


## Où le regard touche le sol : {"point", "normale", "neige"}, ou {} s'il part trop loin.
func viser_sol(origine: Vector3, direction: Vector3) -> Dictionary:
	if direction.y > -0.05:
		return {}
	# La banquise penche : on cherche comme si elle était à plat.
	origine = to_local(origine)
	direction = global_basis.inverse() * direction
	var point := Vector3.ZERO
	# La neige est bosselée : on corrige la hauteur en quelques essais.
	var hauteur: float = 0.0
	for essai: int in 6:
		point = origine + direction * ((hauteur - origine.y) / direction.y)
		hauteur = maxf(_hauteur(point.x, point.z), 0.0)
	if _eloignement(point.x, point.z) > BORD_EAU:
		return {}  # dans l'eau
	var neige: bool = hauteur > 0.0 or Vector2(point.x / lac.x, point.z / lac.y).length() > 1.05
	return {"point": to_global(point), "normale": Vector3.UP, "neige": neige}


## Un éclat en étoile reste un moment dans la glace du lac.
func marquer(point: Vector3) -> void:
	var ici: Vector3 = to_local(point)
	_marques[_marque_suivante] = Vector4(ici.x, ici.z, 1.0, randf())
	_marque_suivante = (_marque_suivante + 1) % MARQUES


## La plaque de glace, puis la neige posée dessus jusqu'au bord, où elle plonge dans l'eau.
func _former_banquise() -> void:
	($Lac as MeshInstance3D).mesh = _former_nappe(func(x: float, z: float) -> float: return 0.0 if _eloignement(x, z) < BORD_GLACE else NAN)
	var neige := MeshInstance3D.new()
	neige.mesh = _former_nappe(func(x: float, z: float) -> float: return _hauteur(x, z) if _eloignement(x, z) < BORD_EAU + 0.35 else NAN)
	neige.material_override = matiere_neige
	add_child(neige)


## Un tapis de petits carrés à la hauteur demandée. Pas de carré là où la hauteur vaut NAN.
func _former_nappe(hauteur: Callable) -> ArrayMesh:
	const PAS_X: int = 180
	const PAS_Z: int = 130
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var present: Array[bool] = []
	for j: int in PAS_Z + 1:
		for i: int in PAS_X + 1:
			var x: float = lerpf(-13.5, 13.5, float(i) / PAS_X)
			var z: float = lerpf(-9.5, 9.5, float(j) / PAS_Z)
			var y: float = hauteur.call(x, z)
			present.append(not is_nan(y))
			st.set_uv(Vector2(x, z) * 0.4)
			st.add_vertex(Vector3(x, y if present[-1] else 0.0, z))
	for j: int in PAS_Z:
		for i: int in PAS_X:
			var a: int = j * (PAS_X + 1) + i
			if present[a] and present[a + 1] and present[a + PAS_X + 1] and present[a + PAS_X + 2]:
				for v: int in [a, a + 1, a + PAS_X + 1, a + 1, a + PAS_X + 2, a + PAS_X + 1]:
					st.add_index(v)
	st.generate_normals()
	return st.commit()


## 0 au milieu de la banquise, 1 au bord de la glace nue, puis la neige, puis l'eau.
func _eloignement(x: float, z: float) -> float:
	return Vector2(x / lac.x, (z - 0.1) / lac.y).length() + _bruit.get_noise_2d(x, z) * 0.55


## Plat au milieu, puis la neige monte, et tombe dans l'eau.
func _hauteur(x: float, z: float) -> float:
	var d: float = _eloignement(x, z)
	var neige: float = smoothstep(0.95, 1.4, d) * (0.36 + 0.22 * _bruit.get_noise_2d(x * 1.6, z * 1.6 + 20.0))
	return -0.12 + neige - smoothstep(BORD_EAU, BORD_EAU + 0.12, d) * 1.1
