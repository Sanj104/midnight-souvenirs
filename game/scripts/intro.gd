extends Control
## The 19-second opening. Everything is drawn from one clock, `t`.
const UI := preload("res://scripts/ui.gd")
const LENGTH := 19.0
const HOME := Vector2(985, 345)
# name, position on map, label colour
const STOPS := [
	["Maldives", Vector2(905, 500), Color("22c1c3")], ["Norway", Vector2(690, 122), Color("8fd3ff")],
	["Brazil", Vector2(430, 500), Color("37b24d")], ["Egypt", Vector2(712, 348), Color("f2b544")],
	["Baghdad", Vector2(845, 262), Color("a56be0")], ["Florence", Vector2(655, 232), Color("ff7d6b")],
	["Mexico", Vector2(265, 345), Color("e8883a")], ["Japan", Vector2(1150, 250), Color("ff8fb3")],
	["London", Vector2(530, 172), Color("5b7bd5")]]
const LANDS := [
	[90,110, 190,75, 330,70, 420,110, 400,180, 350,215, 330,265, 285,290, 300,350, 350,390, 330,405, 250,365, 205,290, 150,240, 120,180],
	[350,400, 420,395, 500,440, 520,480, 480,550, 430,620, 400,665, 380,620, 375,540, 340,470],
	[570,290, 640,275, 740,300, 790,345, 830,400, 780,450, 755,540, 710,600, 665,560, 650,470, 580,440, 550,370],
	[585,225, 610,180, 640,150, 640,95, 700,70, 760,85, 860,60, 1010,55, 1150,80, 1200,120, 1130,170, 1110,240, 1070,300, 1060,370, 1020,350, 990,440, 950,380, 900,350, 860,375, 810,330, 780,290, 720,265, 660,275, 600,265],
	[505,150, 535,115, 560,150, 555,195, 515,200], [1130,215, 1160,190, 1185,225, 1165,285, 1140,275],
	[1040,520, 1110,490, 1180,520, 1195,580, 1130,610, 1050,590], [470,60, 540,45, 560,75, 510,100]]
var t := 0.0
var route: PackedVector2Array
var stop_at := []
var font: Font
var title: Label
var tag: Label
var done := false
var book := []
var world: Texture2D = load("res://art2d/worldmap.jpg")
var marks := []
var hm: Texture2D = load("res://art2d/land_home.png")
var photos := []
const Hud := preload("res://scripts/hud2d.gd")
const BOOK := 3.3
var sounds := {1.2: "click", 3.2: "chime", 8.2: "rumble", 12.3: "win"}

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	font = get_theme_default_font()
	Game.play_music("day")
	for i in 40:
		book.append(load("res://art2d/book/%03d.jpg" % i))
	for q in STOPS:
		marks.append(load("res://art2d/land_%s.png" % String(q[0]).to_lower()))
		photos.append(load("res://art2d/photo_%s.jpg" % String(q[0]).to_lower()))
	var pts := [HOME]
	for s in STOPS:
		pts.append(s[1])
	for i in pts.size() - 1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var m := (a + b) / 2 + Vector2(0, -0.22 * a.distance_to(b))
		for k in 20:
			var u := k / 20.0
			route.append(a.lerp(m, u).lerp(m.lerp(b, u), u))
		stop_at.append((i + 1) * 20)
	route.append(pts[-1])
	title = UI.label("MIDNIGHT SOUVENIRS", 88, Color("ffe7a8"), 26)
	tag = UI.label("Collect by Day. Survive by Night.", 36, Color.WHITE, 14)
	for l in [title, tag]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		l.modulate.a = 0
		add_child(l)
	tag.offset_top = 170
	title.add_theme_font_override("font", load("res://assets/cinzel.woff2"))
	tag.add_theme_font_override("font", load("res://assets/spectral.woff2"))
	var skip := Hud.gold_button("Skip", load("res://assets/cinzel.woff2"), 19, Color("7a6550"))
	add_child(skip)
	skip.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 24)
	skip.pressed.connect(finish)

func finish() -> void:
	if not done:
		done = true
		Game.go("map")

func _process(dt: float) -> void:
	t += dt
	for k in sounds.keys():
		if t >= k:
			Game.play(sounds[k])
			sounds.erase(k)
	var gone := 1 - smoothstep(15.0, 15.5, t)
	title.modulate.a = smoothstep(12.2, 12.9, t) * gone
	tag.modulate.a = smoothstep(12.8, 13.4, t) * gone
	title.pivot_offset = title.size / 2
	title.scale = Vector2.ONE * (0.6 + 0.4 * back(clampf((t - 12.2) / 0.7, 0, 1)))
	queue_redraw()
	if t >= LENGTH:
		finish()

func back(x: float) -> float:
	return 1 + 2.7 * pow(x - 1, 3) + 1.7 * pow(x - 1, 2)

func rrect(r: Rect2, c: Color, rad := 12, rot := 0.0, base := Transform2D.IDENTITY) -> void:
	draw_set_transform_matrix(base * Transform2D(rot, r.get_center()))
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(rad)
	draw_style_box(s, Rect2(-r.size / 2, r.size))
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw() -> void:
	var off := (size - Vector2(1280, 720)) / 2
	var fill := maxf(size.x / 1280.0, size.y / 720.0)
	var base := Transform2D(0, Vector2(fill, fill), 0, size / 2 - Vector2(640, 360) * fill)
	if t < BOOK:
		draw_book(1.0)
		return
	# --- the map fills the screen ---
	draw_rect(Rect2(Vector2.ZERO, size), Color("17508c"))
	var z := pow(smoothstep(15.6, 18.6, t), 2.0)
	var s := 1.0 + z * 9.0
	var focus := Vector2(640, 360).lerp(STOPS[0][1], minf(1, z * 6))
	draw_map(base * Transform2D(0, Vector2(s, s), 0, Vector2(640, 360) - focus * s))
	if t < BOOK + 0.6:
		draw_book(1 - (t - BOOK) / 0.6)
	draw_photo()
	# --- darkness and the shadow ---
	var dark := smoothstep(8.0, 8.8, t) * (1 - smoothstep(11.8, 12.4, t))
	if dark > 0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.03, 0.16, 0.76 * dark))
		var u := clampf((t - 8.4) / 2.7, 0, 1) * (route.size() - 1)
		for k in range(16, -1, -1):
			var r := (34 - k * 1.5) * (1 + 0.12 * sin(t * 9 + k))
			draw_circle(off + sample(u - k * 2.6), r, Color(0.02, 0.0, 0.06, dark * (0.95 - k * 0.045)), true, -1, true)
		var e := smoothstep(10.4, 10.7, t) * (1 - smoothstep(11.5, 11.8, t))
		if e > 0:
			var lid := 0.15 if (t > 11.05 and t < 11.15) else 1.0
			for cl in [Vector2(-190, 30), Vector2(-90, -30), Vector2(20, -45), Vector2(120, -20), Vector2(200, 35), Vector2(0, 50), Vector2(-100, 60), Vector2(105, 60)]:
				draw_circle(off + Vector2(640, 330) + cl, 105, Color(0.09, 0.06, 0.2, e), true, -1, true)
			for sd in [-1, 1]:
				var c: Vector2 = off + Vector2(640 + 78 * sd, 330)
				for g in 5:
					oval(c, Vector2(78 - g * 9, (66 - g * 8) * lid), Color(1, 0.85, 0.3, e * 0.09))
				oval(c, Vector2(40, 34 * lid), Color(1, 0.93, 0.5, e))
				oval(c + Vector2(6 * sin(t * 3), 0), Vector2(9, 27 * lid), Color(0.1, 0.03, 0.15, e))
	if t > 12.2 and t < 15.5:
		for i in 60:
			var a := i * 2.399
			var life := fmod(t - 12.2 + i * 0.037, 1.9) / 1.9
			star(size / 2 + Vector2(cos(a) * 1.7, sin(a)) * (90 + 300 * life), 9 * (1 - life) + 2, [Color("ffe27a"), Color("ff9ecb"), Color("9ff0ff")][i % 3])

## The real diary: forty filmed frames of an old leather book opening on a desk.
func draw_book(a: float) -> void:
	var u := clampf(t / BOOK, 0, 1) * 39.0
	var i := int(u)
	var k := maxf(size.x / 1280.0, size.y / 720.0)
	var r := Rect2(size / 2 - Vector2(1280, 720) * k / 2, Vector2(1280, 720) * k)
	draw_texture_rect(book[i], r, false, Color(1, 1, 1, a))
	if i < 39 and a >= 1.0:
		draw_texture_rect(book[i + 1], r, false, Color(1, 1, 1, smoothstep(0.55, 1.0, u - i)))
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.01, 0.03, 1 - smoothstep(0.0, 0.6, t)))

## A photo of each stop drops in as the plane arrives.
func draw_photo() -> void:
	if t < 3.6 or t > 8.4:
		return
	var u := clampf((t - 3.4) / 4.4, 0, 1) * (route.size() - 1)
	for i in STOPS.size():
		var k := clampf((u - stop_at[i] + 5) / 7.0, 0, 1)
		if k <= 0 or u - stop_at[i] > 44:
			continue
		var a := 1 - smoothstep(8.0, 8.4, t)
		var c := Vector2(size.x - 190 if (STOPS[i][1] as Vector2).x < 640 else 190.0, size.y - 160)
		var z := lerpf(1.5, 1.0, smoothstep(0, 1, k))
		draw_set_transform(c, [-0.09, 0.06, -0.05, 0.08][i % 4], Vector2(z, z))
		draw_rect(Rect2(-148, -96, 304, 208), Color(0, 0, 0, 0.25 * k * a))
		draw_rect(Rect2(-154, -104, 304, 208), Color(1, 0.98, 0.93, k * a))
		draw_texture_rect(photos[i], Rect2(-143, -94, 282, 159), false, Color(1, 1, 1, k * a))
		draw_string(title.get_theme_font("font"), Vector2(-143, 94), STOPS[i][0], HORIZONTAL_ALIGNMENT_CENTER, 282, 22, Color(0.25, 0.15, 0.1, k * a))
	draw_set_transform_matrix(Transform2D.IDENTITY)

func oval(c: Vector2, r: Vector2, col: Color) -> void:
	draw_set_transform(c, 0, r / 100.0)
	draw_circle(Vector2.ZERO, 100, col)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func star(c: Vector2, r: float, col: Color) -> void:
	var p := PackedVector2Array()
	for i in 8:
		p.append(c + Vector2.from_angle(i * PI / 4) * (r if i % 2 == 0 else r * 0.35))
	draw_colored_polygon(p, col)

func sample(u: float) -> Vector2:
	u = clampf(u, 0, route.size() - 1.001)
	return route[int(u)].lerp(route[int(u) + 1], u - int(u))

func draw_map(m: Transform2D) -> void:
	draw_set_transform_matrix(m)
	draw_texture_rect(world, Rect2(0, 0, 1280, 720), false)
	var u := clampf((t - 3.4) / 4.4, 0, 1) * (route.size() - 1)
	for i in range(0, int(u), 2):
		draw_circle(route[i] + Vector2(1, 2), 4, Color(0, 0, 0, 0.25), true, -1, true)
		draw_circle(route[i], 4, Color("e8402f"), true, -1, true)
	draw_texture_rect(hm, Rect2(HOME + Vector2(-32, -34), Vector2(64, 64) * hm.get_size() / hm.get_width()), false)
	for i in STOPS.size():
		var k := clampf((u - stop_at[i] + 8) / 11.0, 0, 1)
		if k <= 0:
			continue
		var sc := maxf(0.01, back(k))
		draw_set_transform_matrix(m * Transform2D(0, Vector2(sc, sc), 0, STOPS[i][1]))
		blob(Vector2(0, 16), Vector2(46, 14), Color(0, 0, 0, 0.18))
		var mk: Texture2D = marks[i]
		var mz := mk.get_size() * 78.0 / maxf(mk.get_width(), mk.get_height())
		draw_texture_rect(mk, Rect2(Vector2(-mz.x / 2, 20 - mz.y), mz), false)
		var nm: String = STOPS[i][0]
		var w := font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 20
		var sb := StyleBoxFlat.new()
		sb.bg_color = (STOPS[i][2] as Color).darkened(0.35)
		sb.set_corner_radius_all(12)
		draw_style_box(sb, Rect2(-w / 2, 24, w, 27))
		draw_string(font, Vector2(-w / 2 + 10, 44), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color.WHITE)
		draw_set_transform_matrix(m)
	if t > 3.1:
		var pos := sample(u)
		var dir := sample(u + 0.6) - sample(u - 0.6)
		if t > 12.0:
			var v := smoothstep(12.4, 15.6, t)
			pos = STOPS[8][1].lerp(STOPS[0][1] + Vector2(-34, -46), v) + Vector2(0, -90 * sin(v * PI))
			dir = Vector2(1, 1.6 * (v - 0.35))
		var ang := dir.angle()
		var fl := -1.0 if absf(ang) > PI / 2 else 1.0
		draw_set_transform_matrix(m * Transform2D(ang, Vector2(1, fl), 0, pos))
		plane_shape()
	draw_set_transform_matrix(Transform2D.IDENTITY)

func blob(c: Vector2, r: Vector2, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		pts.append(c + Vector2(cos(i * TAU / 24) * r.x, sin(i * TAU / 24) * r.y))
	draw_colored_polygon(pts, col)

func tri(a: Vector2, b: Vector2, c: Vector2, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array([a, b, c]), col)

func plane_shape() -> void:
	tri(Vector2(-22, 0), Vector2(-34, -22), Vector2(-10, -4), Color("ff5a4d"))
	blob(Vector2.ZERO, Vector2(32, 12), Color.WHITE)
	tri(Vector2(-8, 3), Vector2(-20, 24), Vector2(12, 4), Color("ff5a4d"))
	for i in 3:
		draw_circle(Vector2(-6 + i * 10, -3), 3, Color("3aa0d8"))
	blob(Vector2(24, -3), Vector2(5, 4), Color("3aa0d8"))
