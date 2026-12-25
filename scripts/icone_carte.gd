class_name IconeCarte
extends Control
## Dessine le symbole d'une carte par le code, sans image.

var carte: ReglagesCarte:
	set(c):
		carte = c
		queue_redraw()


## Combien on en a. Écrit dans le coin à partir de 2.
var nombre: int = 1:
	set(n):
		nombre = n
		queue_redraw()


func _draw() -> void:
	if carte == null:
		return
	const Effet := ReglagesCarte.Effet
	# On dessine dans un carré de 100 × 100, agrandi à la taille voulue.
	var k: float = minf(size.x, size.y) / 100.0
	draw_set_transform(size * 0.5 - Vector2(50, 50) * k, 0.0, Vector2(k, k))
	var c: Color = carte.couleur()
	var clair: Color = c.lerp(Color.WHITE, 0.65)
	draw_circle(Vector2(50, 50), 48, Color(0.02, 0.05, 0.12, 0.85))
	draw_arc(Vector2(50, 50), 46, 0, TAU, 48, c, 5, true)
	match carte.effet:
		Effet.PUISSANCE:
			draw_line(Vector2(36, 78), Vector2(56, 30), Color(0.72, 0.42, 0.22), 9, true)
			draw_colored_polygon([Vector2(18, 48), Vector2(38, 24), Vector2(64, 20), Vector2(82, 30), Vector2(80, 40), Vector2(60, 36), Vector2(42, 38)], clair)
		Effet.ENERGIE:
			draw_style_box(_rond(c, 14), Rect2(30, 34, 40, 46))
			draw_rect(Rect2(42, 20, 16, 14), clair)
			_flamme(Vector2(50, 60), 0.42, clair)
		Effet.BUTIN:
			for i: int in 3:
				draw_circle(Vector2(50, 66 - i * 15), 21, Color(0.55, 0.3, 0.05))
				draw_circle(Vector2(50, 62 - i * 15), 21, Color(1.0, 0.79, 0.36))
			draw_circle(Vector2(50, 32), 13, Color(1.0, 0.9, 0.6))
		Effet.CRITIQUE:
			_etoile(Vector2(50, 50), 34, 13, 8, c)
			_etoile(Vector2(50, 50), 20, 8, 8, clair)
		Effet.ACHARNEMENT:
			for i: int in 3:
				var y: float = 72.0 - i * 18.0
				draw_polyline([Vector2(28 + i * 3, y), Vector2(50, y - 18), Vector2(72 - i * 3, y)], c.lerp(clair, i * 0.5), 8, true)
		Effet.REACTION:
			for i: int in 5:
				var v := Vector2.from_angle(TAU * i / 5.0 - PI * 0.5)
				draw_line(Vector2(50, 50), Vector2(50, 50) + v * 28, c, 5, true)
				draw_circle(Vector2(50, 50) + v * 29, 8, clair)
			draw_circle(Vector2(50, 50), 13, c)
		Effet.SOUPE:
			for i: int in 3:
				var x: float = 36.0 + i * 14.0
				draw_polyline([Vector2(x, 42), Vector2(x + 4, 34), Vector2(x - 3, 27), Vector2(x + 2, 19)], clair, 4, true)
			var bol := PackedVector2Array()
			for i: int in 17:
				bol.append(Vector2(50, 50) + Vector2.from_angle(PI * i / 16.0) * Vector2(31, 28))
			draw_colored_polygon(bol, c)
			draw_line(Vector2(17, 50), Vector2(83, 50), clair, 6, true)
		Effet.TISON:
			_flamme(Vector2(50, 52), 1.0, c)
			_flamme(Vector2(50, 62), 0.55, Color(1.0, 0.85, 0.45))
		Effet.RAPIDITE:
			for i: int in 3:
				var x: float = 24.0 + i * 17.0
				draw_polyline([Vector2(x, 30), Vector2(x + 18, 50), Vector2(x, 70)], c.lerp(clair, i * 0.5), 8, true)
		Effet.LARGE:
			draw_circle(Vector2(50, 50), 13, clair)
			for a: float in [0.0, PI]:
				draw_arc(Vector2(50, 50), 23, a - 0.9, a + 0.9, 16, c, 6, true)
				draw_arc(Vector2(50, 50), 34, a - 0.7, a + 0.7, 16, c, 6, true)
		Effet.POINT_FAIBLE:
			draw_arc(Vector2(50, 50), 27, 0, TAU, 40, c, 6, true)
			for i: int in 4:
				var v := Vector2.from_angle(PI * 0.5 * i)
				draw_line(Vector2(50, 50) + v * 18, Vector2(50, 50) + v * 37, clair, 6, true)
			draw_circle(Vector2(50, 50), 7, clair)
		Effet.DERNIER_SOUFFLE:
			for i: int in 3:
				var y: float = 36.0 + i * 15.0
				var fin: float = 72.0 - i * 9.0
				draw_line(Vector2(22, y), Vector2(fin, y), c.lerp(clair, i * 0.5), 6, true)
				draw_arc(Vector2(fin, y - 7), 7, -PI * 0.7, PI * 0.5, 12, c.lerp(clair, i * 0.5), 6, true)
		Effet.EQUIPE:
			for x: float in [32.0, 68.0, 50.0]:
				var devant: bool = x == 50.0
				var t: Color = clair if devant else c
				var y: float = 40.0 if devant else 36.0
				draw_circle(Vector2(x, y), 11, t)
				draw_style_box(_rond(t, 10), Rect2(x - 14, y + 14, 28, 24))
		Effet.DYNAMITE:
			draw_style_box(_rond(c, 5), Rect2(38, 36, 24, 46))
			draw_rect(Rect2(38, 50, 24, 7), clair)
			draw_polyline([Vector2(50, 36), Vector2(54, 27), Vector2(64, 25)], clair, 4, true)
			_etoile(Vector2(68, 24), 12, 5, 6, Color(1.0, 0.85, 0.45))
		Effet.SANG_FROID:
			for i: int in 3:
				var v := Vector2.from_angle(PI * i / 3.0 + PI * 0.5) * 33
				draw_line(Vector2(50, 50) - v, Vector2(50, 50) + v, clair, 6, true)
				for s: float in [-1.0, 1.0]:
					var bout: Vector2 = Vector2(50, 50) + v * s * 0.62
					draw_line(bout, bout + (v * s).normalized().rotated(0.8) * 13, c, 5, true)
					draw_line(bout, bout + (v * s).normalized().rotated(-0.8) * 13, c, 5, true)
		Effet.OUTIL_DORE:
			draw_line(Vector2(30, 80), Vector2(56, 40), Color(0.72, 0.42, 0.22), 9, true)
			draw_colored_polygon([Vector2(38, 26), Vector2(50, 16), Vector2(80, 38), Vector2(70, 52)], Color(1.0, 0.79, 0.36))
			_etoile(Vector2(74, 70), 10, 4, 4, clair)
		Effet.ECHO:
			for i: int in 3:
				draw_arc(Vector2(28, 50), 14.0 + i * 15.0, -0.8, 0.8, 20, clair.lerp(c, i * 0.5), 7, true)
			draw_circle(Vector2(28, 50), 7, clair)
		Effet.SOLITAIRE:
			draw_colored_polygon([Vector2(24, 24), Vector2(40, 36), Vector2(60, 36), Vector2(76, 24), Vector2(74, 54), Vector2(50, 82), Vector2(26, 54)], c)
			draw_circle(Vector2(40, 52), 4, clair)
			draw_circle(Vector2(60, 52), 4, clair)
			draw_circle(Vector2(50, 74), 5, clair)
		Effet.GROS_BLOCS:
			draw_style_box(_rond(c, 6), Rect2(26, 42, 38, 38))
			draw_style_box(_rond(clair, 4), Rect2(56, 20, 22, 22))
			draw_line(Vector2(32, 18), Vector2(32, 34), clair, 5, true)
			draw_line(Vector2(45, 14), Vector2(45, 32), clair, 5, true)
		Effet.FILON:
			draw_colored_polygon([Vector2(50, 18), Vector2(78, 42), Vector2(50, 82), Vector2(22, 42)], Color(1.0, 0.79, 0.36))
			draw_polyline([Vector2(22, 42), Vector2(78, 42)], Color(0.55, 0.3, 0.05), 4, true)
			draw_polyline([Vector2(50, 82), Vector2(38, 42), Vector2(50, 18), Vector2(62, 42), Vector2(50, 82)], Color(0.55, 0.3, 0.05), 4, true)
	if nombre > 1:
		draw_circle(Vector2(82, 82), 19, Color(0.02, 0.05, 0.12))
		draw_string(get_theme_default_font(), Vector2(66, 94), str(nombre), HORIZONTAL_ALIGNMENT_CENTER, 32, 34, Color.WHITE)


func _rond(c: Color, rayon: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(rayon)
	return s


func _flamme(centre: Vector2, taille: float, c: Color) -> void:
	var pts := PackedVector2Array()
	for p: Vector2 in [Vector2(2, -36), Vector2(12, -18), Vector2(17, -22), Vector2(25, 2), Vector2(22, 18), Vector2(10, 28), Vector2(-10, 28), Vector2(-22, 18), Vector2(-25, 2), Vector2(-14, -12)]:
		pts.append(centre + p * taille)
	draw_colored_polygon(pts, c)


func _etoile(centre: Vector2, dehors: float, dedans: float, branches: int, c: Color) -> void:
	var pts := PackedVector2Array()
	for i: int in branches * 2:
		pts.append(centre + Vector2.from_angle(PI * i / branches - PI * 0.5) * (dehors if i % 2 == 0 else dedans))
	draw_colored_polygon(pts, c)
