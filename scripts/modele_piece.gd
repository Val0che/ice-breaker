@tool
class_name ModelePiece
extends ArrayMesh
## Dessine une pièce d'or : un disque avec un rebord et un losange en relief.

const RAYON: float = 0.095
const PROFIL: Array[Vector2] = [
	Vector2(0.0, 0.010), Vector2(0.066, 0.010), Vector2(0.073, 0.019), Vector2(0.088, 0.019), Vector2(0.095, 0.012),
	Vector2(0.095, -0.012), Vector2(0.088, -0.019), Vector2(0.073, -0.019), Vector2(0.066, -0.010), Vector2(0.0, -0.010)]


func _init() -> void:
	if get_surface_count() > 0:
		return
	const TOUR: int = 28
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s: int in PROFIL.size() - 1:
		var p: Vector2 = PROFIL[s]
		var q: Vector2 = PROFIL[s + 1]
		var pente := Vector2(p.y - q.y, q.x - p.x).normalized()
		for k: int in TOUR:
			var a: float = TAU * k / TOUR
			var b: float = TAU * (k + 1) / TOUR
			_quad(st, _tourne(p, a), _tourne(p, b), _tourne(q, b), _tourne(q, a), _tourne(pente, a), _tourne(pente, b))
	for cote: float in [1.0, -1.0]:
		var haut := Vector3(0, 0.02 * cote, 0)
		var l: Array[Vector3] = [Vector3(0.045, 0.01 * cote, 0), Vector3(0, 0.01 * cote, 0.03), Vector3(-0.045, 0.01 * cote, 0), Vector3(0, 0.01 * cote, -0.03)]
		for k: int in 4:
			var u: Vector3 = l[k]
			var v: Vector3 = l[(k + 1) % 4]
			var n: Vector3 = (u - haut).cross(v - haut).normalized()
			if n.y * cote < 0.0:
				n = -n
			_triangle(st, haut, u, v, n, n, n)
	st.commit(self)


func _tourne(p: Vector2, a: float) -> Vector3:
	return Vector3(p.x * cos(a), p.y, p.x * sin(a))


func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n1: Vector3, n2: Vector3) -> void:
	_triangle(st, a, b, c, n1, n2, n2)
	_triangle(st, a, c, d, n1, n2, n1)


func _triangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3) -> void:
	if (b - a).cross(c - a).length_squared() < 1e-12:
		return
	var points: Array[Vector3] = [a, b, c]
	var normales: Array[Vector3] = [na, nb, nc]
	if (b - a).cross(c - a).dot(na + nb + nc) > 0.0:
		points = [a, c, b]
		normales = [na, nc, nb]
	for i: int in 3:
		st.set_normal(normales[i])
		st.add_vertex(points[i])
