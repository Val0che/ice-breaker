class_name ModeleHache
extends ModeleOutil
## Sculpte une hache. Les mêmes lignes font les trois : simple ou double, avec des cristaux ou des flammes.

@export var fer: Material
@export var tranchant: Material
@export var bois: Material
@export var poignee: Material
## Une deuxième lame de l'autre côté.
@export var double: bool = false
## Grandeur de la lame. 1 = normale.
@export_range(0.5, 2.0) var ampleur: float = 1.0
## Longueur du manche sous la tête.
@export_range(1.5, 3.5) var longueur: float = 2.35
## Taillée à facettes, comme de la glace.
@export var facettes: bool = false
@export var cristaux: bool = false
## Des flammes sur la lame. Laisser vide pour une hache froide.
@export var flamme: ShaderMaterial

const Y: float = 1.3
const DEPART: float = 0.05


func _sculpter() -> void:
	var avancee: float = 0.52 * ampleur
	contact = Vector3(0.0, Y, -DEPART - avancee)
	var bas: float = Y - longueur
	main.y = bas - 0.5
	# Le manche, un peu galbé, avec un talon plus large.
	_tuyau([Vector3(0, bas, 0.07), Vector3(0, bas + 0.03, 0.07), Vector3(0, bas + 0.14, 0.05), Vector3(0, bas + 0.7, 0.0), Vector3(0, Y - 0.4, 0.02), Vector3(0, Y + 0.24, 0.0)],
		[Vector2(0.03, 0.045), Vector2(0.048, 0.075), Vector2(0.046, 0.07), Vector2(0.038, 0.052), Vector2(0.038, 0.05), Vector2(0.045, 0.062)], bois)
	for k: int in 7:
		var y: float = bas + 0.24 + k * 0.062
		var z: float = lerpf(0.045, 0.004, k / 6.0)
		_tuyau([Vector3(0, y, z), Vector3(0, y + 0.03, z), Vector3(0, y + 0.06, z)],
			[Vector2(0.043, 0.06), Vector2(0.052, 0.07), Vector2(0.043, 0.06)], poignee)
	# La douille qui tient la lame.
	_tuyau([Vector3(0, Y - 0.17, 0), Vector3(0, Y - 0.15, 0), Vector3(0, Y + 0.15, 0), Vector3(0, Y + 0.17, 0)],
		[Vector2(0.06, 0.08), Vector2(0.078, 0.1), Vector2(0.078, 0.1), Vector2(0.06, 0.08)], fer, _tete)
	_lame(-1.0, avancee)
	if double:
		_lame(1.0, avancee)
		_tuyau([Vector3(0, Y + 0.16, 0), Vector3(0, Y + 0.26, 0), Vector3(0, Y + 0.48, 0)],
			[Vector2(0.06, 0.06), Vector2(0.05, 0.05), Vector2(0.003, 0.003)], tranchant, _tete)
	else:
		_tuyau([Vector3(0, Y, 0.06), Vector3(0, Y, 0.2), Vector3(0, Y, 0.23)],
			[Vector2(0.07, 0.11), Vector2(0.06, 0.085), Vector2(0.045, 0.065)], fer, _tete)
	if cristaux:
		_pousser_cristaux()
	if flamme != null:
		_allumer(avancee)


## Une lame évasée au tranchant arrondi. « sens » : -1 vers la glace, 1 vers l'arrière.
func _lame(sens: float, avancee: float) -> void:
	const LIGNES: int = 14
	const COLONNES: int = 12
	const BORD: int = 9  # À partir de cette colonne, c'est le tranchant.
	for partie: int in 2:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var pas: int = 3 if facettes else 1
		var debut: int = 0 if partie == 0 else BORD
		var fin: int = BORD if partie == 0 else COLONNES
		for cote: float in [-1.0, 1.0]:
			for i: int in range(debut, fin, pas):
				for j: int in range(0, LIGNES, 2 if facettes else 1):
					var saut: int = 2 if facettes else 1
					var a: Vector3 = _point(float(i) / COLONNES, float(j) / LIGNES, cote, sens, avancee)
					var b: Vector3 = _point(float(i + pas) / COLONNES, float(j) / LIGNES, cote, sens, avancee)
					var c: Vector3 = _point(float(i + pas) / COLONNES, float(j + saut) / LIGNES, cote, sens, avancee)
					var d: Vector3 = _point(float(i) / COLONNES, float(j + saut) / LIGNES, cote, sens, avancee)
					st.set_smooth_group(0xFFFFFFFF if facettes else 0)
					for v: Vector3 in ([a, b, c, a, c, d] if cote * sens > 0.0 else [a, c, b, a, d, c]):
						st.add_vertex(v)
		st.generate_normals()
		_ajouter(st.commit(), fer if partie == 0 else tranchant, _tete)


## u : du manche (0) au tranchant (1). v : du bas (0) au haut (1) de la lame.
func _point(u: float, v: float, cote: float, sens: float, avancee: float) -> Vector3:
	var h: float = v * 2.0 - 1.0
	var evase: float = pow(u, 1.7)
	# La barbe de la hache descend plus bas que le haut ne monte.
	var demi: float = lerpf(0.13, (0.36 if h > 0.0 else 0.5) * ampleur, evase)
	var z: float = DEPART + u * avancee * (1.0 - 0.24 * h * h * u)
	var epais: float = lerpf(0.07, 0.003, pow(u, 0.8)) * (1.0 - pow(absf(h), 5.0))
	return Vector3(epais * cote, Y + h * demi, z * sens)


## Des pointes de glace poussent sur la tête.
func _pousser_cristaux() -> void:
	for c: Array in [[0.12, 0.36, 0.34, 0.06], [0.02, 0.2, 0.42, 0.055], [-0.13, 0.36, 0.26, 0.045], [-0.02, -0.28, 0.24, 0.045]]:
		var pied := Vector3(0, Y + c[0], 0.08)
		var bout: Vector3 = pied + Vector3(0.0, c[1], 1.0).normalized() * (c[2] as float)
		var r: float = c[3]
		_tuyau([pied, pied.lerp(bout, 0.6), bout], [Vector2(r, r), Vector2(r * 0.8, r * 0.8), Vector2(0.002, 0.002)], tranchant, _tete)


func _allumer(avancee: float) -> void:
	var image := QuadMesh.new()
	image.size = Vector2(0.95, 1.15)
	image.center_offset = Vector3(0, 0.45, 0)
	for k: int in 2:
		var feu := MeshInstance3D.new()
		feu.mesh = image
		var matiere: ShaderMaterial = flamme.duplicate()
		matiere.set_shader_parameter("decalage", k * 3.7)
		if not toujours_devant:
			matiere.shader = preload("res://shaders/flamme.gdshader")
		feu.material_override = matiere
		feu.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		feu.custom_aabb = AABB(Vector3.ONE * -1.2, Vector3.ONE * 2.4)
		feu.position = Vector3(0, Y - 0.12 + k * 0.2, -DEPART - avancee * (0.75 - 0.45 * k))
		feu.scale = Vector3.ONE * (0.85 - 0.2 * k)
		_tete.add_child(feu)
