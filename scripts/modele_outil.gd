class_name ModeleOutil
extends Node3D
## La base de tous les modèles d'outils : de quoi sculpter une forme par le code, et une tête qui peut s'écraser comme du caoutchouc.

## Dessiné par-dessus la glace. À décocher pour le montrer seul, au magasin.
@export var toujours_devant: bool = true
## 0 = tête dure. 1 = elle s'écrase et tremblote à chaque coup.
@export_range(0.0, 1.0) var mollesse: float = 0.0

## Le point de la tête qui touche la glace.
var contact := Vector3.ZERO
## Le côté opposé à la frappe, et le sens où part le manche, une fois l'outil posé sur la glace.
var dessus := Vector3(0.0, 1.0, 0.25)
var vers_manche := Vector3(1.0, 0.25, 0.4)
## Le point autour duquel l'outil tourne : l'épaule de celui qui frappe, plus loin que le bout du manche.
var main := Vector3(0.0, -1.6, 0.14)
## De combien il s'écarte de la glace quand il est levé, en plus de tourner.
var recul := Vector3(0.0, 0.0, 0.12)

## Comment il est tourné quand il est accroché au mur du magasin.
var cap_mur: float = PI * 0.5

var _tete := Node3D.new()
var _ecrase: float = 0.0
var _vitesse: float = 0.0


func _ready() -> void:
	add_child(_tete)
	_sculpter()


## Chaque outil dessine sa forme ici. Le manche descend selon -Y, la tête frappe vers -Z.
func _sculpter() -> void:
	pass


## La tête s'aplatit d'un coup, puis reprend sa forme en tremblotant.
func ecraser(force: float) -> void:
	if mollesse > 0.0:
		_ecrase = minf(0.42 * force, 0.55) * mollesse
		_vitesse = 0.0


func _process(delta: float) -> void:
	if mollesse <= 0.0:
		return
	# Par petits pas, pour rester stable quand l'image saccade.
	var reste: float = minf(delta, 0.1)
	while reste > 0.0:
		var pas: float = minf(reste, 1.0 / 120.0)
		reste -= pas
		_vitesse += (-_ecrase * 1500.0 - _vitesse * 13.0) * pas
		_ecrase += _vitesse * pas
	var taille := Vector3(1.0 + _ecrase * 0.7, 1.0 + _ecrase * 0.7, 1.0 - _ecrase)
	# La face qui touche la glace ne bouge pas : c'est le reste qui s'écrase dessus.
	_tete.transform = Transform3D(Basis.from_scale(taille), contact - contact * taille)


## La boîte qui contient tout l'outil, pour bien le cadrer au magasin.
func boite() -> AABB:
	var tout := AABB()
	for m: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		var ici: AABB = (global_transform.affine_inverse() * m.global_transform) * m.get_aabb()
		tout = ici if tout.size == Vector3.ZERO else tout.merge(ici)
	return tout


func _ajouter(maillage: Mesh, matiere: Material, parent: Node3D) -> void:
	var m := MeshInstance3D.new()
	m.mesh = maillage
	m.material_override = matiere
	if not toujours_devant:
		var seul: StandardMaterial3D = matiere.duplicate()
		seul.use_z_clip_scale = false
		m.material_override = seul
	parent.add_child(m)


## Étire un ovale le long d'une ligne de points.
func _tuyau(points: Array[Vector3], tailles: Array[Vector2], matiere: Material, parent: Node3D = self) -> void:
	const TOUR: int = 28
	const FIN: int = 5
	var axes: Array[Vector3] = []
	var rayons: Array[Vector2] = []
	for i: int in points.size() - 1:
		for s: int in FIN:
			var t: float = float(s) / FIN
			var avant: Vector3 = points[maxi(i - 1, 0)]
			var apres: Vector3 = points[mini(i + 2, points.size() - 1)]
			axes.append(points[i].cubic_interpolate(points[i + 1], avant, apres, t))
			rayons.append(tailles[i].lerp(tailles[i + 1], t))
	axes.append(points[-1])
	rayons.append(tailles[-1])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in axes.size():
		var sens: Vector3 = (axes[mini(i + 1, axes.size() - 1)] - axes[maxi(i - 1, 0)]).normalized()
		# Là où la forme s'élargit ou se resserre, la lumière doit accrocher l'arête.
		var avance: float = axes[mini(i + 1, axes.size() - 1)].distance_to(axes[maxi(i - 1, 0)])
		var pente: float = (rayons[mini(i + 1, axes.size() - 1)].x - rayons[maxi(i - 1, 0)].x) / maxf(avance, 0.001)
		var cote := Vector3.RIGHT
		var haut: Vector3 = sens.cross(cote).normalized()
		for k: int in TOUR + 1:
			var a: float = TAU * k / TOUR
			st.set_uv(Vector2(float(k) / TOUR * 2.0, i * 0.12))
			var dehors: Vector3 = (cote * cos(a) / maxf(rayons[i].x, 0.01) + haut * sin(a) / maxf(rayons[i].y, 0.01)).normalized()
			st.set_normal((dehors - sens * pente).normalized())
			st.add_vertex(axes[i] + cote * cos(a) * rayons[i].x + haut * sin(a) * rayons[i].y)
	var bout: int = axes.size()
	for i: int in bout - 1:
		for k: int in TOUR:
			var a: int = i * (TOUR + 1) + k
			var b: int = a + TOUR + 1
			for v: int in [a, b, a + 1, a + 1, b, b + 1]:
				st.add_index(v)
	# Deux bouchons pour fermer les extrémités.
	for i: int in [0, bout - 1]:
		var sens: Vector3 = (axes[0] - axes[1]).normalized() if i == 0 else (axes[-1] - axes[-2]).normalized()
		st.set_normal(sens)
		st.add_vertex(axes[i])
		var milieu: int = bout * (TOUR + 1) + (0 if i == 0 else 1)
		for k: int in TOUR:
			var a: int = i * (TOUR + 1) + k
			for v: int in ([milieu, a, a + 1] if i == 0 else [milieu, a + 1, a]):
				st.add_index(v)
	_ajouter(st.commit(), matiere, parent)
