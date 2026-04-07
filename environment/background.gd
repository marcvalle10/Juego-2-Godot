extends Node2D

func _draw() -> void:
	# cielo oscuro
	draw_rect(Rect2(-40, -40, 1360, 780), Color(0.09, 0.06, 0.15))
	draw_rect(Rect2(-40, 250, 1360, 500), Color(0.17, 0.12, 0.23))
	# luna
	draw_circle(Vector2(980, 120), 62.0, Color(0.86, 0.83, 0.95, 0.9))
	draw_circle(Vector2(1005, 105), 60.0, Color(0.12, 0.08, 0.17, 0.65))
	# montañas / siluetas
	var m1 := PackedVector2Array([Vector2(-40, 430), Vector2(110, 290), Vector2(250, 430)])
	var m2 := PackedVector2Array([Vector2(180, 430), Vector2(360, 240), Vector2(560, 430)])
	var m3 := PackedVector2Array([Vector2(500, 430), Vector2(760, 220), Vector2(1020, 430)])
	var m4 := PackedVector2Array([Vector2(900, 430), Vector2(1130, 250), Vector2(1320, 430)])
	draw_colored_polygon(m1, Color(0.18, 0.13, 0.23))
	draw_colored_polygon(m2, Color(0.16, 0.11, 0.21))
	draw_colored_polygon(m3, Color(0.14, 0.09, 0.19))
	draw_colored_polygon(m4, Color(0.16, 0.11, 0.21))
	# castillos
	_draw_tower(Vector2(180, 390), 0.8)
	_draw_tower(Vector2(330, 375), 1.0)
	_draw_tower(Vector2(920, 385), 0.95)
	_draw_tower(Vector2(1100, 370), 1.1)
	# suelo
	draw_rect(Rect2(-40, 560, 1360, 170), Color(0.22, 0.18, 0.24))
	draw_rect(Rect2(-40, 610, 1360, 110), Color(0.15, 0.12, 0.16))
	# niebla ligera
	for i in range(5):
		draw_rect(Rect2(-40, 500 + i * 18, 1360, 10), Color(0.85, 0.85, 0.95, 0.03))
	# brillos del piso
	for x in [120, 210, 388, 520, 760, 940, 1085]:
		draw_circle(Vector2(x, 590), 2.0, Color(1.0, 0.85, 0.45, 0.6))

func _draw_tower(pos: Vector2, scale: float) -> void:
	var w: float = 40.0 * scale
	var h: float = 120.0 * scale
	draw_rect(Rect2(pos.x, pos.y - h, w, h), Color(0.08, 0.06, 0.10))
	draw_colored_polygon(PackedVector2Array([
		Vector2(pos.x - 6.0 * scale, pos.y - h),
		Vector2(pos.x + w * 0.5, pos.y - h - 42.0 * scale),
		Vector2(pos.x + w + 6.0 * scale, pos.y - h)
	]), Color(0.08, 0.06, 0.10))
	# ventanas
	draw_rect(Rect2(pos.x + 10.0 * scale, pos.y - h + 25.0 * scale, 6.0 * scale, 12.0 * scale), Color(1.0, 0.78, 0.3, 0.8))
	draw_rect(Rect2(pos.x + 24.0 * scale, pos.y - h + 50.0 * scale, 6.0 * scale, 12.0 * scale), Color(1.0, 0.78, 0.3, 0.8))
