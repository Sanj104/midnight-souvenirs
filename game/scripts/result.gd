extends Control
const Look := preload("res://scripts/look.gd")
## After a boss: stars, coins, the special souvenir, and a page in the travel diary.
const Lore := preload("res://scripts/lore.gd")
const Hud := preload("res://scripts/hud2d.gd")
var cinzel: Font = load("res://assets/cinzel.woff2")
var spectral: Font = load("res://assets/spectral.woff2")
var L: Dictionary
var t := 0.0
var pic: Texture2D
var last := false
var ph: Texture2D

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Game.play_music("day")
	L = Game.data.last
	if L.is_empty():
		L = {"place": "maldives", "stars": 3, "coins": 200, "reward": ["crystal", "Ocean Crystal"], "falls": 0}
	last = L.place == "home"
	pic = Hud.icon("i_" + L.reward[0])
	var b := Hud.gold_button("Back to the map" if not last else "The end... and the next holiday", cinzel, 24, Color("2f8f56"))
	add_child(b)
	b.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 40)
	b.grow_horizontal = Control.GROW_DIRECTION_BOTH
	b.pressed.connect(func():
		Game.play("click")
		var i := Lore.ORDER.find(L.place)
		Game.data.place = Lore.ORDER[mini(i + 1, 9)]
		Game.save_game()
		Game.go("map"))
	b.grab_focus()
	await get_tree().create_timer(0.9).timeout
	for i in L.stars:
		Game.play("chime", 1 + i * 0.15)
		await get_tree().create_timer(0.45).timeout

func _process(dt: float) -> void:
	t += dt
	queue_redraw()

func mid(f: Font, s: String, y: float, k: int, c: Color) -> void:
	draw_string_outline(f, Vector2(0, y), s, HORIZONTAL_ALIGNMENT_CENTER, size.x, k, 10, Color(0, 0, 0, 0.6 * c.a))
	draw_string(f, Vector2(0, y), s, HORIZONTAL_ALIGNMENT_CENTER, size.x, k, c)

func _draw() -> void:
	if not ph:
		ph = load("res://art2d/photo_%s.jpg" % L.place)
	var k0 := maxf(size.x / 640.0, size.y / 360.0) * (1.04 + 0.02 * sin(t * 0.2))
	draw_texture_rect(ph, Rect2(size / 2 - Vector2(640, 360) * k0 / 2, Vector2(640, 360) * k0), false, Color(0.42, 0.44, 0.8))
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.07, 0.06, 0.26, 0.45))
	for i in 70:
		var p := Vector2(fmod(i * 191.7, size.x), fmod(i * 77.3, size.y * 0.6))
		draw_circle(p, 1.4 + (i % 3) * 0.5, Color(1, 1, 0.9, (0.4 + 0.4 * sin(t * 2 + i)) * (1 - p.y / (size.y * 0.62))))
	var c := size.x / 2
	mid(spectral, "%s is safe" % Lore.PLACES[L.place][0] if not last else "Everyone is home", 82, 28, Color("e0e8ff"))
	mid(cinzel, "THE NIGHT IS WON", 134, 50, Color("ffe7b0"))
	for i in 3:
		var a := clampf((t - 0.8 - i * 0.45) * 3, 0, 1)
		var on: bool = i < int(L.stars)
		var r := 34.0 * (0.4 + 0.6 * a) if on else 26.0
		var v := PackedVector2Array()
		for k in 10:
			v.append(Vector2(c - 90 + i * 90, 192) + Vector2.from_angle(-PI / 2 + k * PI / 5) * (r if k % 2 == 0 else r * 0.45))
		draw_colored_polygon(v, Color("ffd23f") if on and a > 0 else Color(0.08, 0.1, 0.25, 0.7))
	var g := smoothstep(1.6, 2.4, t)
	for k in 14:
		var a := k * TAU / 14 + t * 0.25
		var o := Vector2(c, 350)
		draw_colored_polygon(PackedVector2Array([o, o + Vector2.from_angle(a) * 150, o + Vector2.from_angle(a + 0.16) * 150]), Color(1, 0.92, 0.6, 0.16 * g))
	if pic and not last:
		var s := 150.0 * g
		draw_texture_rect(pic, Rect2(Vector2(c - s / 2, 350 - s / 2 + 6 * sin(t * 2)), Vector2(s, s)), false)
	elif last:
		var o := Vector2(c, 360 + 5 * absf(sin(t * 4)))
		Look.dot(self, o, 46, Color("120d20"))
		for s in [-1, 1]:
			draw_colored_polygon(PackedVector2Array([o + Vector2(20 * s, -34), o + Vector2(38 * s, -70), o + Vector2(42 * s, -22)]), Color("120d20"))
			Look.dot(self, o + Vector2(17 * s, -6), 10 if fmod(t, 3.4) > 0.14 else 2, Color("fff2a8"))
		draw_arc(o + Vector2(0, 14), 11, 0.3, PI - 0.3, 12, Color("fff2a8"), 3, true)
	mid(cinzel, String(L.reward[1]).to_upper(), 466, 30, Color("fff2d0", g))
	mid(spectral, "Coins collected here: %d     Times defeated: %d" % [L.coins, L.falls], 508, 23, Color("ffffff", g))
	if last:
		mid(spectral, "Ten places. Thirty levels. One very good reason to pack an extra toothbrush.", 548, 23, Color("ffe7b0", g))
	elif int(L.stars) < 3:
		mid(spectral, "For 3 stars: win without being defeated, and take 6 hits or fewer from the boss.", 548, 21, Color("ffe7b0", g))
