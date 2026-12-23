class_name ModelePiolet
extends Node3D
## Sculpte le piolet (manche en bois, tête en acier) par le code, sans fichier 3D.

@export var acier: Material
@export var bois: Material
@export var cuir: Material
## Dessiné par-dessus la glace. À décocher pour le montrer seul, au magasin.
@export var toujours_devant: bool = true

var _carrure: float = 1.0


func _ready() -> void:
	if get_child_count() == 0:
		_sculpter()


## Donne au piolet l'allure d'un outil du magasin.
func habiller(outil: ReglagesOutil) -> void:
	var tete: StandardMaterial3D = acier.duplicate()
	tete.albedo_color = outil.couleur_tete
	tete.metallic = outil.poli * 0.5
	tete.roughness = lerpf(0.95, 0.2, outil.poli)
	tete.emission_enabled = outil.lueur > 0.0
	tete.emission = outil.couleur_tete
	tete.emission_energy_multiplier = outil.lueur
	var manche: StandardMaterial3D = bois.duplicate()
	manche.albedo_color = outil.couleur_manche
	var bande: StandardMaterial3D = cuir.duplicate()
	bande.albedo_color = outil.couleur_cuir
	for m: StandardMaterial3D in [tete, manche, bande]:
		m.use_z_clip_scale = toujours_devant
	acier = tete
	bois = manche
	cuir = bande
	_carrure = outil.carrure
	for enfant: Node in get_children():
		remove_child(enfant)
		enfant.queue_free()
	_sculpter()


func _sculpter() -> void:
	# Le manche, légèrement courbé, un peu ovale.
	_tuyau([Vector3(0, -2.2, 0.2), Vector3(0, -0.4, 0.05), Vector3(0, 0.2, 0.0), Vector3(0, 0.8, 0.0), Vector3(0, 1.42, 0.02)],
		[Vector2(0.056, 0.07), Vector2(0.05, 0.064), Vector2(0.044, 0.056), Vector2(0.044, 0.058), Vector2(0.05, 0.066)], bois)
	# Trois tours de cuir sous la tête.
	for k: int in 5:
		_tuyau([Vector3(0, 1.0 + k * 0.045, 0.004), Vector3(0, 1.022 + k * 0.045, 0.004), Vector3(0, 1.044 + k * 0.045, 0.004)],
			[Vector2(0.05, 0.063), Vector2(0.058, 0.071), Vector2(0.05, 0.063)], cuir)
	# La tête : une longue pointe courbe d'un côté, une lame de l'autre.
	_tuyau([Vector3(0, 1.345, 0.1), Vector3(0, 1.35, 0.0), Vector3(0, 1.345, -0.12), Vector3(0, 1.315, -0.27), Vector3(0, 1.255, -0.42), Vector3(0, 1.185, -0.53), Piolet.POINTE],
		[Vector2(0.055, 0.075), Vector2(0.075, 0.1), Vector2(0.058, 0.075), Vector2(0.046, 0.062), Vector2(0.034, 0.047), Vector2(0.02, 0.027), Vector2(0.002, 0.002)], acier, _carrure)
	_tuyau([Vector3(0, 1.35, 0.08), Vector3(0, 1.35, 0.18), Vector3(0, 1.335, 0.3), Vector3(0, 1.3, 0.4), Vector3(0, 1.285, 0.43)],
		[Vector2(0.055, 0.072), Vector2(0.07, 0.045), Vector2(0.11, 0.028), Vector2(0.14, 0.012), Vector2(0.142, 0.002)], acier, _carrure)


## Étire un ovale le long d'une ligne de points.
func _tuyau(points: Array[Vector3], tailles: Array[Vector2], matiere: Material, epaisseur: float = 1.0) -> void:
	const TOUR: int = 16
	const FIN: int = 5
	var axes: Array[Vector3] = []
	var rayons: Array[Vector2] = []
	for i: int in points.size() - 1:
		for s: int in FIN:
			var t: float = float(s) / FIN
			var avant: Vector3 = points[maxi(i - 1, 0)]
			var apres: Vector3 = points[mini(i + 2, points.size() - 1)]
			axes.append(points[i].cubic_interpolate(points[i + 1], avant, apres, t))
			rayons.append(tailles[i].lerp(tailles[i + 1], t) * epaisseur)
	axes.append(points[-1])
	rayons.append(tailles[-1] * epaisseur)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in axes.size():
		var sens: Vector3 = (axes[mini(i + 1, axes.size() - 1)] - axes[maxi(i - 1, 0)]).normalized()
		var cote := Vector3.RIGHT
		var haut: Vector3 = sens.cross(cote).normalized()
		for k: int in TOUR + 1:
			var a: float = TAU * k / TOUR
			st.set_uv(Vector2(float(k) / TOUR * 2.0, i * 0.12))
			st.set_normal((cote * cos(a) / maxf(rayons[i].x, 0.01) + haut * sin(a) / maxf(rayons[i].y, 0.01)).normalized())
			st.add_vertex(axes[i] + cote * cos(a) * rayons[i].x + haut * sin(a) * rayons[i].y)
	var bout: int = axes.size()
	for i: int in bout - 1:
		for k: int in TOUR:
			var a: int = i * (TOUR + 1) + k
			var b: int = a + TOUR + 1
			for v: int in [a, a + 1, b, a + 1, b + 1, b]:
				st.add_index(v)
	# Deux bouchons pour fermer les extrémités.
	for i: int in [0, bout - 1]:
		var sens: Vector3 = (axes[0] - axes[1]).normalized() if i == 0 else (axes[-1] - axes[-2]).normalized()
		st.set_normal(sens)
		st.add_vertex(axes[i])
		var milieu: int = bout * (TOUR + 1) + (0 if i == 0 else 1)
		for k: int in TOUR:
			var a: int = i * (TOUR + 1) + k
			for v: int in ([milieu, a + 1, a] if i == 0 else [milieu, a, a + 1]):
				st.add_index(v)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = matiere
	add_child(m)
