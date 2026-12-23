class_name IconeCarte
extends Control
## Dessine le symbole d'une carte par le code, sans image.

var carte: ReglagesCarte:
	set(c):
		carte = c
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
