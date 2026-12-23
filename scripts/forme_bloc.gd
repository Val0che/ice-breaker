class_name FormeBloc
extends RefCounted
## Découpe un gros glaçon en morceaux qui s'emboîtent parfaitement.
##
## Chaque morceau a une « graine » : il contient tous les points plus proches
## de sa graine que des autres. Le shader de la glace connaît les mêmes graines,
## donc les fissures dessinées sont exactement les futures cassures.

const MAX_PLANS: int = 16
const DEHORS: int = -1


class Face:
	var points: PackedVector3Array
	var normale: Vector3
	var voisin: int  ## Numéro du morceau de l'autre côté, ou DEHORS.


class Morceau:
	var graine: Vector3
	var centre: Vector3
	var faces: Array[Face] = []
	var present: bool = true

	func contient_dehors() -> bool:
		for f: Face in faces:
			if f.voisin == DEHORS:
				return true
		return false


var plans: Array[Plane] = []
var morceaux: Array[Morceau] = []


func _init(taille: Vector3, nombre: int, hasard: RandomNumberGenerator) -> void:
	_choisir_plans(taille, hasard)
	var base: Array[Face] = _boite(taille * 2.0)
	for p: Plane in plans:
		base = _couper(base, p, DEHORS)
	var graines: PackedVector3Array = _semer(taille, nombre, hasard)
	for i: int in graines.size():
		var m := Morceau.new()
		m.graine = graines[i]
		m.faces = _copier(base)
		var ordre: Array = range(graines.size())
		ordre.sort_custom(func(a: int, b: int) -> bool:
			return graines[a].distance_squared_to(graines[i]) < graines[b].distance_squared_to(graines[i]))
		for j: int in ordre:
			if j == i:
				continue
			# Les graines sont triées de la plus proche à la plus lointaine :
			# dès qu'une est trop loin pour couper le morceau, on peut s'arrêter.
			if graines[j].distance_to(graines[i]) * 0.5 > _rayon(m.faces, graines[i]):
				break
			var n: Vector3 = (graines[j] - graines[i]).normalized()
			m.faces = _couper(m.faces, Plane(n, n.dot((graines[i] + graines[j]) * 0.5)), j)
		m.centre = _milieu(m.faces)
		morceaux.append(m)


## Remet tous les morceaux en place, pour resservir.
func reparer() -> void:
	for m: Morceau in morceaux:
		m.present = true


## Premier point de glace touché par un rayon. Renvoie {} si on passe à côté.
func toucher(origine: Vector3, direction: Vector3) -> Dictionary:
	var mieux: float = INF
	var resultat: Dictionary = {}
	for i: int in morceaux.size():
		var m: Morceau = morceaux[i]
		if not m.present:
			continue
		var entree: float = 0.0
		var sortie: float = INF
		var normale := Vector3.ZERO
		for f: Face in m.faces:
			var vitesse: float = f.normale.dot(direction)
			var ecart: float = f.normale.dot(f.points[0] - origine)
			if absf(vitesse) < 0.00001:
				if ecart < 0.0:
					sortie = -1.0
				continue
			var t: float = ecart / vitesse
			if vitesse < 0.0:
				if t > entree:
					entree = t
					normale = f.normale
			else:
				sortie = minf(sortie, t)
		if entree < sortie and entree < mieux and normale != Vector3.ZERO:
			mieux = entree
			resultat = {"point": origine + direction * entree, "normale": normale, "morceau": i}
	return resultat


## Morceaux qui ne sont plus reliés au sol : ils doivent tomber.
func isoles() -> Array[int]:
	var relies: Dictionary[int, bool] = {}
	var file: Array[int] = []
	for i: int in morceaux.size():
		if not morceaux[i].present:
			continue
		for f: Face in morceaux[i].faces:
			if f.voisin == DEHORS and f.normale.y < -0.95:
				file.append(i)
				relies[i] = true
				break
	while not file.is_empty():
		var i: int = file.pop_back()
		for f: Face in morceaux[i].faces:
			if f.voisin != DEHORS and morceaux[f.voisin].present and not relies.has(f.voisin):
				relies[f.voisin] = true
				file.append(f.voisin)
	var perdus: Array[int] = []
	for i: int in morceaux.size():
		if morceaux[i].present and not relies.has(i):
			perdus.append(i)
	return perdus


func est_expose(i: int) -> bool:
	for f: Face in morceaux[i].faces:
		if f.voisin == DEHORS:
			if f.normale.y > -0.95:
				return true
		elif not morceaux[f.voisin].present:
			return true
	return false


## Maillage de toute la glace encore debout.
func maillage_debout() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in morceaux.size():
		if not morceaux[i].present:
			continue
		for f: Face in morceaux[i].faces:
			if f.voisin == DEHORS or not morceaux[f.voisin].present:
				_ajouter_face(st, f, Vector3.ZERO, float(i))
	return st.commit()


## Maillage d'un seul morceau, centré sur lui-même.
func maillage_morceau(i: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for f: Face in morceaux[i].faces:
		_ajouter_face(st, f, morceaux[i].centre, float(i))
	return st.commit()


func points_morceau(i: int) -> PackedVector3Array:
	var pts := PackedVector3Array()
	for f: Face in morceaux[i].faces:
		for p: Vector3 in f.points:
			pts.append(p - morceaux[i].centre)
	return pts


func _ajouter_face(st: SurfaceTool, f: Face, origine: Vector3, numero: float) -> void:
	st.set_normal(f.normale)
	st.set_uv(Vector2(numero, 0.0 if f.voisin == DEHORS else 1.0))
	# On part du milieu de la face. UV2.x dit à quelle distance on est du bord (0 = sur l'arête).
	var a := Vector3.ZERO
	for p: Vector3 in f.points:
		a += p
	a /= f.points.size()
	for k: int in f.points.size():
		var b: Vector3 = f.points[k]
		var c: Vector3 = f.points[(k + 1) % f.points.size()]
		var ecart: float = (b - a).cross(c - a).length() / maxf(b.distance_to(c), 0.001)
		# Godot attend les triangles dans le sens des aiguilles d'une montre.
		if (b - a).cross(c - a).dot(f.normale) > 0.0:
			var t: Vector3 = b
			b = c
			c = t
		st.set_uv2(Vector2(ecart, 0.0))
		st.add_vertex(a - origine)
		st.set_uv2(Vector2.ZERO)
		st.add_vertex(b - origine)
		st.add_vertex(c - origine)


func _choisir_plans(t: Vector3, h: RandomNumberGenerator) -> void:
	plans.append(Plane(Vector3.DOWN, 0.0))
	var milieu := Vector3(0.0, t.y * 0.5, 0.0)
	var murs: Array[Vector3] = [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD, Vector3.UP]
	for m: Vector3 in murs:
		var n: Vector3 = (m + Vector3(h.randf_range(-0.1, 0.1), h.randf_range(0.04, 0.2), h.randf_range(-0.1, 0.1))).normalized()
		plans.append(Plane(n, n.dot(milieu + m * t * 0.5)))
	# On rabote les coins et quelques arêtes pour éviter l'effet « cube ».
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var n: Vector3 = Vector3(sx, h.randf_range(-0.05, 0.35), sz * h.randf_range(0.7, 1.3)).normalized()
			var coin := Vector3(sx * t.x, 0.0, sz * t.z) * 0.5
			plans.append(Plane(n, n.dot(milieu + coin * h.randf_range(0.7, 0.86))))
			var haut: Vector3 = Vector3(sx * h.randf_range(0.4, 1.0), h.randf_range(0.8, 1.3), sz * h.randf_range(0.4, 1.0)).normalized()
			plans.append(Plane(haut, haut.dot(milieu + (coin + Vector3.UP * t.y * 0.5) * h.randf_range(0.7, 0.88))))
	assert(plans.size() <= MAX_PLANS)


func _semer(t: Vector3, nombre: int, h: RandomNumberGenerator) -> PackedVector3Array:
	var graines := PackedVector3Array()
	while graines.size() < nombre:
		var mieux := Vector3.ZERO
		var record: float = -1.0
		for essai: int in 14:
			var p := Vector3(h.randf_range(-0.46, 0.46) * t.x, h.randf_range(0.05, 0.93) * t.y, h.randf_range(-0.46, 0.46) * t.z)
			var dedans: bool = true
			for plan: Plane in plans:
				if plan.distance_to(p) > -0.03:
					dedans = false
			if not dedans:
				continue
			var d: float = 9.0
			for g: Vector3 in graines:
				d = minf(d, g.distance_to(p))
			if d > record:
				record = d
				mieux = p
		if record > 0.0:
			graines.append(mieux)
	return graines


func _boite(t: Vector3) -> Array[Face]:
	var faces: Array[Face] = []
	for axe: int in 3:
		for signe: float in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[axe] = signe
			var u := Vector3.ZERO
			u[(axe + 1) % 3] = 1.0
			var v: Vector3 = n.cross(u)
			var f := Face.new()
			f.normale = n
			f.voisin = DEHORS
			f.points = PackedVector3Array([(n + u + v) * t, (n - u + v) * t, (n - u - v) * t, (n + u - v) * t])
			faces.append(f)
	return faces


## Garde la partie des faces située derrière le plan, et bouche le trou.
func _couper(faces: Array[Face], plan: Plane, voisin: int) -> Array[Face]:
	var reste: Array[Face] = []
	var bord := PackedVector3Array()
	for f: Face in faces:
		var garde := PackedVector3Array()
		var n: int = f.points.size()
		for k: int in n:
			var a: Vector3 = f.points[k]
			var b: Vector3 = f.points[(k + 1) % n]
			var da: float = plan.distance_to(a)
			var db: float = plan.distance_to(b)
			if da <= 0.0:
				garde.append(a)
			if (da <= 0.0) != (db <= 0.0):
				var p: Vector3 = a.lerp(b, da / (da - db))
				garde.append(p)
				bord.append(p)
		if garde.size() >= 3:
			var g := Face.new()
			g.points = garde
			g.normale = f.normale
			g.voisin = f.voisin
			reste.append(g)
	if bord.size() < 3:
		return reste
	var milieu := Vector3.ZERO
	for p: Vector3 in bord:
		milieu += p
	milieu /= bord.size()
	var u: Vector3 = plan.normal.cross(Vector3.UP if absf(plan.normal.y) < 0.9 else Vector3.RIGHT).normalized()
	var v: Vector3 = plan.normal.cross(u)
	var tri: Array = Array(bord)
	tri.sort_custom(func(a: Vector3, b: Vector3) -> bool:
		return atan2((a - milieu).dot(v), (a - milieu).dot(u)) < atan2((b - milieu).dot(v), (b - milieu).dot(u)))
	var bouchon := Face.new()
	bouchon.normale = plan.normal
	bouchon.voisin = voisin
	for p: Vector3 in tri:
		if bouchon.points.is_empty() or bouchon.points[-1].distance_to(p) > 0.0005:
			bouchon.points.append(p)
	if bouchon.points.size() >= 3:
		reste.append(bouchon)
	return reste


func _rayon(faces: Array[Face], centre: Vector3) -> float:
	var r: float = 0.0
	for f: Face in faces:
		for p: Vector3 in f.points:
			r = maxf(r, p.distance_to(centre))
	return r


func _copier(faces: Array[Face]) -> Array[Face]:
	var copie: Array[Face] = []
	for f: Face in faces:
		var g := Face.new()
		g.points = f.points.duplicate()
		g.normale = f.normale
		g.voisin = f.voisin
		copie.append(g)
	return copie


func _milieu(faces: Array[Face]) -> Vector3:
	var somme := Vector3.ZERO
	var poids: float = 0.0
	for f: Face in faces:
		for k: int in range(1, f.points.size() - 1):
			var aire: float = (f.points[k] - f.points[0]).cross(f.points[k + 1] - f.points[0]).length()
			somme += (f.points[0] + f.points[k] + f.points[k + 1]) / 3.0 * aire
			poids += aire
	return somme / maxf(poids, 0.0001)
