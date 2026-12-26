extends CanvasLayer
## Dark fantasy interface: gold frames, health and energy, boss bar, souvenir buttons, titles, results.
const GOLD := Color("d9b46a")
const DARK := Color(0.03, 0.04, 0.09, 0.78)
signal chosen(i: int)
var cinzel: Font = load("res://assets/cinzel.woff2")
var spectral: Font = load("res://assets/spectral.woff2")
var paint := Control.new()
var hp := 1.0
var hp_slow := 1.0
var energy := 1.0
var boss := 1.0
var boss_slow := 1.0
var show_boss := 0.0
var show_play := 0.0
var explore := false            # the island walk: no fighting buttons
var bars := 0.0                 # letterbox
var bars_goal := 0.0
var cool := [0.0, 0.0, 0.0]     # 0 ready .. 1 just used
var ready_net := false
var goal := ""
var hint := ""
var t := 0.0
var banner := {"big": "", "small": "", "t": 99.0, "life": 0.0}
var line := {"text": "", "who": "", "t": 99.0, "life": 0.0}
var pen := StyleBoxFlat.new()
const INK := Color("3b2a1e")
const PAPER := Color("fff5dc")
var flash := 0.0
var vignette := 0.5
var red := 0.0
var tex := []
var touch := false
var stick := Vector2.ZERO
var stick_id := -1
var stick_from := Vector2.ZERO
var held := {}
var look := Vector2.ZERO
var look_id := -1
var big_map := false
var tapped := {}
var powers := []
var locked := [false, false, false]
var relic := {}               # the lost power in use: name, colour, picture
var relic_cool := 0.0
var plan_low := 0.0
var zoom := 0.0
var pinch_id := -1
var pinch := [Vector2.ZERO, Vector2.ZERO]
var wishes := -1              # wishes left in the lamp, -1 when there is no lamp
var boss_name := ""
var weapon := ""
var asking := false
var snacks := 0
var food := 1.0
var gifts := []               # charms at work: [kind, seconds left, full time, colour]
var can_ride := false
var todo := []                # the little list: [picture, words, done]
var pop := 0.0
var coin_t: Texture2D
var gem_t: Texture2D
var wtex := {}
signal wrote(s: String)

static func icon(n: String) -> Texture2D:
	var f := "res://art2d/icons/%s.png" % n
	return load(f) if ResourceLoader.exists(f) else null
var grade: ColorRect

func _ready() -> void:
	touch = OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios") or "hands" in OS.get_cmdline_user_args()
	for p in powers:
		tex.append(icon("i_" + p.item))
	coin_t = icon("i_coin")
	gem_t = icon("i_gemc")
	grade = ColorRect.new()
	grade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(grade)
	grade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = "
shader_type canvas_item;
uniform float dark = .5; uniform float red = 0.;
void fragment(){ float d = length((UV-.5)*vec2(1.,.9)); float v = smoothstep(.34,.78,d); COLOR = vec4(mix(vec3(.01,.012,.04), vec3(.5,.02,.03), red), v*(dark+red*.6)); }"
	grade.material = m
	paint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(paint)
	paint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	paint.draw.connect(on_draw)

func _process(dt: float) -> void:
	t += dt
	hp_slow = move_toward(hp_slow, hp, dt * 0.35) if hp_slow > hp else hp
	boss_slow = move_toward(boss_slow, boss, dt * 0.25) if boss_slow > boss else boss
	bars = move_toward(bars, bars_goal, dt * 1.6)
	banner.t += dt
	line.t += dt
	flash = maxf(0, flash - dt * 3.2)
	pop = maxf(0, pop - dt * 3)
	red = maxf(0, red - dt * 1.8)
	grade.material.set_shader_parameter("dark", vignette)
	grade.material.set_shader_parameter("red", red + (0.25 + 0.15 * sin(t * 5) if hp < 0.25 and show_play > 0 else 0.0))
	paint.queue_redraw()

func title(big: String, small: String, life := 3.0) -> void:
	banner = {"big": big, "small": small, "t": 0.0, "life": life}

## On phones and tablets the texts speak of thumbs and buttons instead of keys.
const HANDS := [["Walk with W A S D or the arrow keys. Look around with the mouse.", "Your left thumb walks. Your right thumb looks around."], ["Left click hits. Right click blocks.", "Strike hits. Block protects you."], ["C rolls away. Q changes your weapon.", "Roll jumps away. Swap changes your weapon."], ["R uses your lost power. T changes it.", "The round picture button uses your lost power."], ["F eats food. It fills", "Eat takes food. It fills"], ["Press R to use it", "Tap its round button to use it"], ["Press R!", "Tap its button!"], ["Press Tab", "Tap Diary"], ["Press E", "Tap Use"], ["press E", "tap Use"], ["Hold E", "Hold Use"], ["Press F", "Tap Eat"], ["Press V", "Tap Ride"], ["Press G", "Tap the lamp"], ["with E.", "with Use."]]
func hand(s: String) -> String:
	if touch:
		for q in HANDS:
			s = s.replace(q[0], q[1])
	return s

func say(s: String, life := 3.0, who := "") -> void:
	if who == "" and s.begins_with("The genie: "):
		who = "The genie"
		s = s.trim_prefix("The genie: ").trim_prefix("\"").trim_suffix("\"")
	line = {"text": hand(s), "who": who, "t": 0.0, "life": life}

## A rounded card, used for every box on the screen.
func card(r: Rect2, bg: Color, edge: Color, rad := 16, wide := 3) -> void:
	pen.bg_color = bg
	pen.border_color = edge
	pen.set_border_width_all(wide)
	pen.set_corner_radius_all(rad)
	pen.shadow_color = Color(0, 0, 0, 0.35 * bg.a)
	pen.shadow_size = 8
	pen.shadow_offset = Vector2(0, 4)
	paint.draw_style_box(pen, r)

static func tone(who: String) -> Color:
	return [Color("d9573c"), Color("1f8a8c"), Color("7a4fc0"), Color("2f7d46"), Color("c2447d"), Color("2b68b8")][absi(who.hash()) % 6]

## What people say: a paper card with the whole text wrapped inside it, never wider than the screen.
func speech(s: Vector2, al: float, floor_y: float) -> void:
	var fs := 25
	var who: String = line.who
	var w := clampf(s.x - (720.0 if touch else 90.0), 420.0, 880.0)
	var z := spectral.get_multiline_string_size(line.text, HORIZONTAL_ALIGNMENT_LEFT, w - 60, fs)
	var bw := maxf(minf(w, z.x + 64), 320.0 if who != "" else 120.0)
	var bh := z.y + (44.0 if who != "" else 26.0)
	var r := Rect2(Vector2((s.x - bw) / 2, floor_y - bh), Vector2(bw, bh))
	card(r, Color(PAPER, al), Color("c98f3c", al), 18, 4)
	paint.draw_multiline_string(spectral, r.position + Vector2(32, (30 if who != "" else 13) + spectral.get_ascent(fs) - 2), line.text, HORIZONTAL_ALIGNMENT_LEFT if who != "" else HORIZONTAL_ALIGNMENT_CENTER, bw - 60, fs, -1, Color(INK, al))
	if who != "":
		var nw := cinzel.get_string_size(who, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 36
		var c := tone(who)
		card(Rect2(r.position + Vector2(24, -20), Vector2(nw, 38)), Color(c, al), Color(PAPER, al), 14, 3)
		paint.draw_string(cinzel, r.position + Vector2(42, 6), who, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 1, 1, al))
		if line.life > 20 and not touch:
			var k := r.end + Vector2(-46, -12 + 2 * sin(t * 5))
			card(Rect2(k, Vector2(30, 28)), Color(c, al), Color(PAPER, al), 8, 2)
			paint.draw_string(cinzel, k + Vector2(0, 20), "E", HORIZONTAL_ALIGNMENT_CENTER, 30, 16, Color(1, 1, 1, al))

## One line that is always made small enough to fit.
func fit(f: Font, s: String, size: int, room: float) -> int:
	while size > 14 and f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > room:
		size -= 1
	return size

func center(f: Font, s: String, y: float, size: int, c: Color, sp := 0.0) -> void:
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + sp * s.length()
	var x := (paint.size.x - w) / 2
	paint.draw_string_outline(f, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 10, Color(0, 0, 0.03, c.a * 0.75))
	paint.draw_string(f, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, c)

func frame(r: Rect2, a: float) -> void:
	paint.draw_rect(r, Color(DARK, DARK.a * a))
	paint.draw_rect(r, Color(GOLD.darkened(0.35), a), false, 4)
	paint.draw_rect(r, Color(GOLD, a), false, 1.6)
	for p in [r.position, r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y)]:
		gem(p, 7, a)

func gem(p: Vector2, s: float, a: float, c := GOLD) -> void:
	paint.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -s), p + Vector2(s, 0), p + Vector2(0, s), p + Vector2(-s, 0)]), Color(c, a))
	paint.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -s * 0.5), p + Vector2(s * 0.5, 0), p + Vector2(0, s * 0.5), p + Vector2(-s * 0.5, 0)]), Color(c.darkened(0.55), a))

func bar(r: Rect2, v: float, slow: float, c: Color, a: float, flip := false) -> void:
	frame(r.grow(4), a)
	var seg := func(k: float, col: Color):
		if k <= 0.002:
			return
		var w := r.size.x * clampf(k, 0, 1)
		var q := Rect2(r.position + Vector2(r.size.x - w if flip else 0.0, 0), Vector2(w, r.size.y))
		paint.draw_rect(q, Color(col.darkened(0.45), a))
		paint.draw_rect(Rect2(q.position, Vector2(w, r.size.y * 0.62)), Color(col, a))
		paint.draw_rect(Rect2(q.position + Vector2(0, 2), Vector2(w, 2)), Color(1, 1, 1, 0.35 * a))
	seg.call(slow, Color(0.95, 0.85, 0.6))
	seg.call(v, c)
	var x := r.position.x + fmod(t * 130, r.size.x + 80) - 40
	if x > r.position.x and x < r.position.x + r.size.x * v - 30 and not flip:
		paint.draw_rect(Rect2(x, r.position.y, 26, r.size.y), Color(1, 1, 1, 0.1 * a))

func slot(i: int) -> Vector2:
	var s := paint.size
	return Vector2(s.x - 330 + i * 100, s.y - 235 - (90 if i == 3 else 0)) - Vector2(100 if i == 3 else 0, 0) if touch else Vector2(s.x / 2 - 100 + i * 100, s.y - 66)

func pads() -> Dictionary:
	var s := paint.size
	var d := pads_()
	if wishes >= 0:
		d["genie"] = [lamp_spot(), 36, ""]
	return d

func pads_() -> Dictionary:
	var s := paint.size
	var d := {"jump": [Vector2(s.x - 70, s.y - 150), 44, "Jump"], "hit": [Vector2(s.x - 165, s.y - 90), 54, "Strike"], "roll": [Vector2(s.x - 280, s.y - 62), 40, "Roll"], "block": [Vector2(s.x - 62, s.y - 52), 38, "Block"], "use": [Vector2(s.x - 280, s.y - 148), 36, "Use"]}
	d["map"] = [Vector2(s.x - 110, 210), 26, "Map"]
	d["esc"] = [Vector2(44, 170), 26, "Menu"]
	d["diary"] = [Vector2(110, 170), 28, "Diary"]
	d["help"] = [Vector2(176, 170), 26, "Help"]
	if can_ride:
		d["ride"] = [Vector2(s.x - 190, s.y - 215) if show_play < 0.5 else Vector2(s.x - 474, s.y - 100), 34, "Ride"]
	d["snack"] = [Vector2(s.x - 380, s.y - 140), 30, "Eat"] if show_play > 0.5 else [Vector2(s.x - 190, s.y - 300), 32, "Eat"]
	if show_play > 0.5:
		d["swap"] = [Vector2(s.x - 380, s.y - 60), 30, "Swap"]
		if not relic.is_empty():
			d["relic"] = [slot(3), 44, ""]
			if relic.many:
				d["relic2"] = [Vector2(s.x - 470, s.y - 60), 28, "Power"]
	if show_play < 0.5:
		var e := {"jump": [Vector2(s.x - 80, s.y - 100), 54, "Jump"], "use": [Vector2(s.x - 205, s.y - 80), 50, "Use"], "roll": [Vector2(s.x - 100, s.y - 215), 36, "Roll"], "map": d["map"], "esc": d["esc"], "diary": d["diary"], "help": d["help"], "snack": d["snack"]}
		if can_ride:
			e["ride"] = d["ride"]
		return e
	if explore:
		return {"jump": [Vector2(s.x - 80, s.y - 90), 54, "Jump"], "use": [Vector2(s.x - 200, s.y - 74), 48, "Use"]}
	for i in 3:
		d["s%d" % i] = [slot(i), 38, ""]
	return d

func on_draw() -> void:
	var s := paint.size
	var a := show_play
	if a > 0.01:
		paint.draw_string_outline(cinzel, Vector2(34, 40), str(Game.data.name).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 8, Color(0, 0, 0, a * 0.8))
		paint.draw_string(cinzel, Vector2(34, 40), str(Game.data.name).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(GOLD, a))
		bar(Rect2(36, 54, 330, 18), hp, hp_slow, Color("c2293a"), a)
		bar(Rect2(36, 88, 230, 9), energy, energy, Color("35b9e6"), a)
		for i in 3:
			ability(i, a)
		relic_dial(a)
		if bars < 0.3:
			food_bar(Vector2(36, 107), 230, a)
	if a < 0.99 and bars < 0.3 and not big_map:
		bar(Rect2(60, 60, 190, 12), hp, hp_slow, Color("c2293a"), 1.0 - a)
		heart(Vector2(42, 65), 1.0 - a)
		food_bar(Vector2(60, 84), 190, 1.0 - a)
	if show_boss > 0.01:
		var w := minf(560, s.x * 0.42)
		var nm := boss_name
		var nw := cinzel.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		paint.draw_string_outline(cinzel, Vector2(s.x - 36 - nw, 40), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 8, Color(0, 0, 0, show_boss * 0.8))
		paint.draw_string(cinzel, Vector2(s.x - 36 - nw, 40), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("ff9a86", show_boss))
		bar(Rect2(s.x - 36 - w, 54, w, 18), boss, boss_slow, Color("8e2bc4"), show_boss, true)
		for k in [0.66, 0.33]:
			gem(Vector2(s.x - 36 - w * k, 63), 8, show_boss)
	if goal != "" and bars < 0.1:
		var free := s.x - (880.0 if a > 0.5 else 460.0)
		var gs := fit(spectral, goal, 22, free)
		var gw := spectral.get_string_size(goal, HORIZONTAL_ALIGNMENT_LEFT, -1, gs).x + 52
		var gr := Rect2((s.x - gw) / 2, 16, gw, 42)
		card(gr, Color("173a5e", 0.88), Color("ffd27a"), 21, 2)
		paint.draw_string(spectral, gr.position + Vector2(0, 28), goal, HORIZONTAL_ALIGNMENT_CENTER, gw, gs, Color("fff6dc"))
	var low := s.y - (24.0 if a < 0.5 else (122.0 if not touch else 24.0))
	if hint != "" and bars < 0.1:
		var hs := fit(spectral, hint, 22, s.x - (700.0 if touch else 120.0))
		var w2 := spectral.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, hs).x + 52
		var r := Rect2((s.x - w2) / 2, low - 44, w2, 44)
		card(r, Color("b8472f", 0.95), Color("ffe3a6"), 22, 2)
		paint.draw_string(spectral, r.position + Vector2(0, 29), hint, HORIZONTAL_ALIGNMENT_CENTER, w2, hs, Color.WHITE)
		low -= 56
	if bars > 0.01:
		var h := s.y * 0.11 * smoothstep(0, 1, bars)
		paint.draw_rect(Rect2(0, 0, s.x, h), Color.BLACK)
		paint.draw_rect(Rect2(0, s.y - h, s.x, h), Color.BLACK)
	if line.t < line.life:
		var al: float = minf(1, line.t * 3) * clampf((line.life - line.t) * 2, 0, 1)
		speech(s, al, minf(low, s.y - s.y * 0.11 * smoothstep(0, 1, bars) - 14) if bars > 0.01 else low)
	if banner.t < banner.life:
		var al: float = smoothstep(0, 0.35, banner.t) * smoothstep(0, 0.6, banner.life - banner.t)
		var y := s.y * 0.44
		var grow := lerpf(1.35, 1.0, smoothstep(0, 0.5, banner.t))
		var sz := int(84 * grow)
		var bw := cinzel.get_string_size(banner.big, HORIZONTAL_ALIGNMENT_LEFT, -1, 84).x
		var bs := fit(cinzel, banner.big, 84, s.x * 0.9)
		sz = int(bs * grow)
		bw = minf(bw, s.x * 0.9)
		var st := s.x - 160
		var sh := spectral.get_multiline_string_size(banner.small, HORIZONTAL_ALIGNMENT_CENTER, st, 25).y
		paint.draw_rect(Rect2(0, y - 92, s.x, 134 + sh), Color(0.01, 0.01, 0.04, 0.6 * al))
		var lw := minf(s.x * 0.42, bw * 0.62) * smoothstep(0.1, 0.8, banner.t)
		for yy in [y - 92, y + 42 + sh]:
			paint.draw_line(Vector2(s.x / 2 - lw, yy), Vector2(s.x / 2 + lw, yy), Color(GOLD, al), 2)
			gem(Vector2(s.x / 2, yy), 8, al)
		center(cinzel, banner.big, y + 18, sz, Color("ffe7b0", al))
		paint.draw_multiline_string(spectral, Vector2(80, y + 30 + spectral.get_ascent(25)), banner.small, HORIZONTAL_ALIGNMENT_CENTER, st, 25, -1, Color(0.86, 0.91, 1.0, al))
	if bars < 0.1:
		charms(s)
		if not big_map and not asking:
			todo_card(s)
	purse(s)
	lamp_dial(s)
	if touch and bars < 0.1 and not asking:
		var o := stick_from if stick_id >= 0 else Vector2(130, s.y - 125)
		paint.draw_circle(o, 74, Color(0.04, 0.06, 0.12, 0.4), true, -1, true)
		paint.draw_arc(o, 74, 0, TAU, 48, Color(GOLD, 0.6), 2, true)
		paint.draw_circle(o + stick * 50, 32, Color(GOLD, 0.6), true, -1, true)
		var p := pads()
		for k in p:
			if p[k][2] == "":
				continue
			var on: bool = k in held.values()
			paint.draw_circle(p[k][0], p[k][1], Color(0.05, 0.08, 0.16, 0.65 if not on else 0.95), true, -1, true)
			paint.draw_arc(p[k][0], p[k][1], 0, TAU, 40, Color(GOLD, 0.9), 2.5, true)
			paint.draw_string(spectral, p[k][0] + Vector2(-50, 7), p[k][2], HORIZONTAL_ALIGNMENT_CENTER, 100, 19, Color("fff2d0"))
	if flash > 0:
		paint.draw_rect(Rect2(Vector2.ZERO, s), Color(0.85, 0.94, 1, flash * 0.75))

## The food bar: green, then orange, then blinking red. Beside it an apple and how much food is in the bag.
func food_bar(o: Vector2, w: float, a: float) -> void:
	var low := food < 0.35
	var c := Color("6cc04a") if not low else (Color("f0952f") if food > 0.12 else Color("e8402f"))
	if low:
		c = c.lerp(Color("ffe9a0"), 0.35 + 0.35 * sin(t * (4.0 if food > 0.12 else 8.0)))
	bar(Rect2(o, Vector2(w, 10 if show_play > 0.5 else 12)), food, food, c, a)
	var p := o + Vector2(w + 24, 6) if show_play > 0.5 else Vector2(42, o.y + 7)
	var r := 8.5 + (1.6 * absf(sin(t * 4)) if low else 0.0)
	for q in [[1.5, Color(0, 0, 0, 0.55)], [0.0, Color("e2483d")]]:
		for d in [-3.2, 3.2]:
			paint.draw_circle(p + Vector2(d, 0), r + q[0] - 2.0, Color(q[1], q[1].a * a), true, -1, true)
	paint.draw_line(p + Vector2(0, -5), p + Vector2(2, -11), Color("6b4526", a), 2.5, true)
	paint.draw_circle(p + Vector2(6, -10), 3.2, Color("6cc04a", a), true, -1, true)
	var n := "x%d%s" % [snacks, "" if touch else "   F = eat"]
	var at := p + Vector2(16, 7) if show_play > 0.5 else o + Vector2(w + 12, 13)
	paint.draw_string_outline(spectral, at, n, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, 6, Color(0, 0, 0, 0.8 * a))
	paint.draw_string(spectral, at, n, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("fff2d0", a) if snacks > 0 else Color("ff9a86", a))

func heart(p: Vector2, a: float) -> void:
	for q in [[1.6, Color(0, 0, 0, 0.55 * a)], [0.0, Color("e0314a", a)]]:
		var k: float = q[0]
		for d in [-4.0, 4.0]:
			paint.draw_circle(p + Vector2(d, -1.5), 5.0 + k, q[1], true, -1, true)
		paint.draw_colored_polygon(PackedVector2Array([p + Vector2(-8.6 - k, 0.6), p + Vector2(8.6 + k, 0.6), p + Vector2(0, 10.5 + k)]), q[1])

func todo_card(s: Vector2) -> void:
	if todo.is_empty() or s.y < 480:
		return
	var h := 34.0
	var w := 236.0
	var o := Vector2(22, 124 if show_play < 0.5 else 164)
	if touch:
		o.y = 220.0 if show_play < 0.5 else 294.0
	card(Rect2(o, Vector2(w, 34 + h * todo.size())), Color("fff5dc", 0.90), Color("d59a3e"), 16, 3)
	card(Rect2(o + Vector2(10, -13), Vector2(108, 28)), Color("b8472f"), Color("ffe3a6"), 13, 2)
	paint.draw_string(cinzel, o + Vector2(10, 7), "To do", HORIZONTAL_ALIGNMENT_CENTER, 108, 16, Color.WHITE)
	if not touch:
		paint.draw_string(spectral, o + Vector2(w - 86, 16), "H = help", HORIZONTAL_ALIGNMENT_RIGHT, 74, 14, Color("8a6a48"))
	var y := o.y + 24
	for q in todo:
		if q[0]:
			paint.draw_texture_rect(q[0], Rect2(o.x + 10, y, 30, 30), false, Color.WHITE if q[2] else Color(1, 1, 1, 0.92))
		var fs := fit(spectral, q[1], 17, w - 82)
		paint.draw_string(spectral, Vector2(o.x + 46, y + 21), q[1], HORIZONTAL_ALIGNMENT_LEFT, w - 80, fs, Color("2f7d46") if q[2] else INK)
		var c := Vector2(o.x + w - 20, y + 15)
		paint.draw_circle(c, 9, Color("2f9a56") if q[2] else Color(1, 1, 1, 0.8), true, -1, true)
		paint.draw_arc(c, 9, 0, TAU, 24, Color("a87a3c"), 1.5, true)
		if q[2]:
			paint.draw_polyline(PackedVector2Array([c + Vector2(-4, 0), c + Vector2(-1, 4), c + Vector2(5, -4)]), Color.WHITE, 2.5, true)
		y += h

## Each charm shows a dial that empties, with the seconds left inside.
func charms(s: Vector2) -> void:
	var x := s.x / 2 - (gifts.size() - 1) * 48.0
	for q in gifts:
		var o := Vector2(x, 112 if show_boss < 0.5 else 170)
		var col := Color(q[3])
		var k: float = clampf(q[1] / q[2], 0, 1)
		var last: bool = q[1] < 5.0
		var r := 34.0 + (3.0 * absf(sin(t * 6)) if last else 0.0)
		paint.draw_circle(o + Vector2(0, 3), r + 4, Color(0, 0, 0, 0.3), true, -1, true)
		paint.draw_circle(o, r + 3, Color("fff5dc"), true, -1, true)
		paint.draw_circle(o, r - 1, Color("22344f"), true, -1, true)
		var pts := PackedVector2Array([o])
		for i in 33:
			pts.append(o + Vector2.from_angle(-PI / 2 + TAU * k * i / 32.0) * (r - 1))
		if k > 0.01:
			paint.draw_colored_polygon(pts, col if not last else col.lerp(Color.WHITE, 0.5 + 0.5 * sin(t * 12)))
		paint.draw_circle(o, r - 10, Color("22344f"), true, -1, true)
		paint.draw_string(cinzel, o + Vector2(-30, 9), str(ceili(q[1])), HORIZONTAL_ALIGNMENT_CENTER, 60, 25, Color.WHITE)
		var nm: String = q[0]
		var w := spectral.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 18
		card(Rect2(o + Vector2(-w / 2, r + 5), Vector2(w, 22)), col.darkened(0.35), Color("fff5dc"), 10, 1)
		paint.draw_string(spectral, o + Vector2(-w / 2, r + 21), nm, HORIZONTAL_ALIGNMENT_CENTER, w, 15, Color.WHITE)
		x += 96

## Coins and gems, always in sight; the weapon in your hand at night.
func purse(s: Vector2) -> void:
	if bars > 0.3:
		return
	var y := 132.0 if show_play > 0.5 else 34.0
	var x := 36.0
	for q in [[coin_t, str(Game.data.coins)], [gem_t, str(Game.data.gems)]]:
		var k := 30.0 + 6 * pop * float(q[0] == coin_t)
		if q[0]:
			paint.draw_texture_rect(q[0], Rect2(Vector2(x, y) - Vector2(k, k) / 2, Vector2(k, k)), false)
		paint.draw_string_outline(cinzel, Vector2(x + 20, y + 8), q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 8, Color(0, 0, 0, 0.8))
		paint.draw_string(cinzel, Vector2(x + 20, y + 8), q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("ffe7b0"))
		x += 44 + cinzel.get_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 14
	if weapon != "" and show_play > 0.5:
		if not wtex.has(weapon):
			wtex[weapon] = icon("w_" + weapon)
		var p := Vector2(436, 116)
		frame(Rect2(p - Vector2(26, 26), Vector2(52, 52)), 0.9)
		if wtex[weapon]:
			paint.draw_texture_rect(wtex[weapon], Rect2(p - Vector2(24, 24), Vector2(48, 48)), false)
		if not touch:
			paint.draw_string(spectral, p + Vector2(32, 8), "Q", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("fff2d0", 0.7))

func sheet(q: String, wide := 600) -> VBoxContainer:
	asking = true
	stick = Vector2.ZERO
	line.t = 99.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var root := Control.new()
	root.name = "sheet"
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.04, 0.12, 0.55)
	root.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cc := CenterContainer.new()
	root.add_child(cc)
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", paper(28))
	cc.add_child(pc)
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = wide
	v.add_theme_constant_override("separation", 12)
	v.set_meta("root", root)
	pc.add_child(v)
	if q != "":
		v.add_child(note(q, spectral, 26, INK, wide))
	return v

## The cream paper with a gold edge that every window is made of.
static func paper(pad := 24, bg := PAPER, edge := Color("d59a3e")) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = edge
	sb.set_border_width_all(5)
	sb.set_corner_radius_all(24)
	sb.set_content_margin_all(pad)
	sb.shadow_color = Color(0, 0, 0.05, 0.45)
	sb.shadow_size = 18
	sb.shadow_offset = Vector2(0, 8)
	return sb

## Text that always wraps inside the given width.
static func note(s: String, f: Font, z: int, c: Color, w: float, mid := false) -> Label:
	var l := Label.new()
	l.text = s
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = w
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", z)
	l.add_theme_color_override("font_color", c)
	if mid:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

func shut(v: Control) -> void:
	(v.get_meta("root") as Control).queue_free()
	asking = false
	line.t = 99
	if DisplayServer.get_name() != "headless" and not touch:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

static func gold_button(s: String, f: Font, size := 22, c := Color("2476b8")) -> Button:
	var b := Button.new()
	b.text = s
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", f)
	b.add_theme_font_size_override("font_size", size)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color("f3ead6"))
	b.add_theme_color_override("font_outline_color", Color(c.darkened(0.6), 0.55))
	b.add_theme_constant_override("outline_size", 5)
	for q in [["normal", c], ["hover", c.lightened(0.16)], ["pressed", c.darkened(0.18)], ["focus", c], ["disabled", Color("a59c8c")]]:
		var x := StyleBoxFlat.new()
		x.bg_color = q[1]
		x.draw_center = q[0] != "focus"
		x.border_color = Color("fff2c4") if q[0] == "focus" else Color(q[1]).lightened(0.38)
		x.set_border_width_all(3)
		x.set_corner_radius_all(15)
		x.set_content_margin_all(9)
		x.content_margin_left = 22
		x.content_margin_right = 22
		if q[0] != "focus":
			x.shadow_color = Color(q[1]).darkened(0.55)
			x.shadow_size = 1
			x.shadow_offset = Vector2(0, 2 if q[0] == "pressed" else 5)
		b.add_theme_stylebox_override(q[0], x)
	return b

var robot := []               # tests answer from this list

const HUES := [Color("2476b8"), Color("d1552f"), Color("2f8f56"), Color("8a4fc4"), Color("b5832a"), Color("b83f6e")]

func choose(q: String, opts: Array, who := "") -> int:
	if robot.size() > 0:
		return robot.pop_front()
	var v := sheet("")
	if who != "":
		v.add_child(note(who, cinzel, 27, tone(who), 600))
	v.add_child(note(q, spectral, 26, INK, 600))
	for i in opts.size():
		var b := gold_button(opts[i], spectral, 24, HUES[i % 6])
		b.pressed.connect(func(): Game.play("click"); chosen.emit(i))
		v.add_child(b)
		if i == 0:
			b.grab_focus.call_deferred()
	var n: int = await chosen
	shut(v)
	return n

## The to-do guide: every step is always listed on the left, and one step at a time is explained on the right.
func steps(head: String, rows: Array, last := "Let's go!") -> void:
	var W := minf(1130.0, paint.size.x - 70)
	var lw := 372.0
	var rw := W - lw - 24
	var v := sheet("", W)
	v.add_child(note(head, cinzel, 34, Color("b8472f"), W, true))
	var two := HBoxContainer.new()
	two.add_theme_constant_override("separation", 24)
	v.add_child(two)
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = lw
	left.add_theme_constant_override("separation", 8)
	two.add_child(left)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(rw, 372)
	var cs := paper(20, Color("fffaf0"), Color("e0b45c"))
	cs.set_border_width_all(3)
	cs.shadow_size = 0
	card.add_theme_stylebox_override("panel", cs)
	two.add_child(card)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 18)
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(bar)
	var back := gold_button("Back", cinzel, 21, HUES[0])
	var next := gold_button("Next", cinzel, 21, HUES[2])
	var skip := gold_button("Close", cinzel, 21, HUES[1])
	for b in [back, next, skip]:
		b.custom_minimum_size.x = 190
		bar.add_child(b)
	back.pressed.connect(func(): Game.play("click"); chosen.emit(2))
	next.pressed.connect(func(): Game.play("click"); chosen.emit(1))
	skip.pressed.connect(func(): Game.play("click"); chosen.emit(0))
	var tabs := []
	var at := 0
	while at < rows.size() - 1 and rows[at].done:
		at += 1
	for i in rows.size():
		var b := Button.new()
		b.text = rows[i].head
		b.clip_text = true
		b.focus_mode = Control.FOCUS_NONE
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(lw, minf(68.0, 364.0 / rows.size() - 8))
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.add_theme_font_override("font", cinzel)
		b.add_theme_font_size_override("font_size", 19)
		b.pressed.connect(func(): Game.play("click"); chosen.emit(100 + i))
		b.draw.connect(func():
			var c := Vector2(33, b.size.y * 0.5)
			var on: bool = rows[i].done
			b.draw_circle(c, 19, Color("2f9a56") if on else Color("c4692f"), true, -1, true)
			if on:
				b.draw_polyline(PackedVector2Array([c + Vector2(-8, 0), c + Vector2(-2, 7), c + Vector2(9, -7)]), Color.WHITE, 4, true)
			else:
				b.draw_string(cinzel, c + Vector2(-19, 8), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 38, 22, Color.WHITE))
		left.add_child(b)
		tabs.append(b)
	next.grab_focus.call_deferred()
	while true:
		for i in rows.size():
			var on := i == at
			for k in ["normal", "hover", "pressed"]:
				var x := StyleBoxFlat.new()
				x.bg_color = Color("ffd98a") if on else (Color("dff0dc") if rows[i].done else Color("e3f3f7"))
				if k == "hover" and not on:
					x.bg_color = x.bg_color.lightened(0.4)
				x.border_color = Color("c4692f") if on else Color("8fbccb")
				x.set_border_width_all(3 if on else 2)
				x.set_corner_radius_all(14)
				x.content_margin_left = 64
				x.content_margin_right = 8
				tabs[i].add_theme_stylebox_override(k, x)
			for k in ["font_color", "font_hover_color", "font_pressed_color"]:
				tabs[i].add_theme_color_override(k, Color("5a2a14"))
		for c in card.get_children():
			c.queue_free()
		var q: Dictionary = rows[at]
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 6)
		card.add_child(box)
		var g := HBoxContainer.new()
		g.alignment = BoxContainer.ALIGNMENT_CENTER
		g.add_theme_constant_override("separation", 16)
		box.add_child(g)
		for p in q.pics:
			var pt := TextureRect.new()
			pt.texture = p[0]
			pt.custom_minimum_size = Vector2(92, 92)
			pt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			pt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			g.add_child(pt)
			if p[1]:
				pt.draw.connect(func():
					var c := Vector2(pt.size.x - 14, pt.size.y - 14)
					pt.draw_circle(c, 14, Color("2f9a56"), true, -1, true)
					pt.draw_polyline(PackedVector2Array([c + Vector2(-7, 0), c + Vector2(-2, 5), c + Vector2(7, -6)]), Color.WHITE, 3, true))
		box.add_child(note("Step %d of %d" % [at + 1, rows.size()] + ("  -  done!" if q.done else ""), spectral, 19, Color("2f7d46") if q.done else Color("8a6a4a"), rw - 50, true))
		box.add_child(note(q.head, cinzel, 27, Color("7a3a20"), rw - 50, true))
		for l in q.lines:
			var h := HBoxContainer.new()
			h.add_theme_constant_override("separation", 10)
			box.add_child(h)
			var dot := note("\u2022", cinzel, 22, Color("c4692f"), 16)
			dot.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			h.add_child(dot)
			h.add_child(note(hand(l), spectral, 22, INK, rw - 80))
		back.disabled = at == 0
		back.focus_mode = Control.FOCUS_NONE if at == 0 else Control.FOCUS_ALL
		next.text = last if at == rows.size() - 1 else "Next"
		var n: int = await chosen
		if n >= 100:
			at = n - 100
		elif n == 2:
			at = maxi(0, at - 1)
		elif n == 1 and at < rows.size() - 1:
			at += 1
		else:
			break
	shut(v)

## The travel diary: what you were told, in words. No arrows, no distances.
func diary(head: String, rows: Array, close := "Close the diary") -> void:
	var v := sheet("", 860)
	v.add_child(note(head, cinzel, 34, Color("b8472f"), 860, true))
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.custom_minimum_size = Vector2(860, minf(paint.size.y - 212, 96.0 * rows.size() + 10))
	v.add_child(sc)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	sc.add_child(list)
	for q in rows:
		var pc := PanelContainer.new()
		var sb := paper(7, Color("ffe9b8") if q.done else (Color("e3f3f7") if q.known else Color("efe6d2")), Color("e0b45c") if q.done else (Color("6fb3c8") if q.known else Color("cbbfa4")))
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(14)
		sb.shadow_size = 0
		pc.add_theme_stylebox_override("panel", sb)
		list.add_child(pc)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		pc.add_child(h)
		if q.has("pics"):
			var g := HBoxContainer.new()
			g.custom_minimum_size.x = 176
			g.alignment = BoxContainer.ALIGNMENT_CENTER
			g.add_theme_constant_override("separation", 4)
			h.add_child(g)
			for p in q.pics:
				var pt := TextureRect.new()
				pt.texture = p[0]
				pt.custom_minimum_size = Vector2(54, 54) if q.pics.size() > 1 else Vector2(66, 66)
				pt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				pt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				g.add_child(pt)
				if p[1]:
					pt.draw.connect(func():
						var c := Vector2(pt.size.x - 9, pt.size.y - 9)
						pt.draw_circle(c, 10, Color("2f9a56"), true, -1, true)
						pt.draw_polyline(PackedVector2Array([c + Vector2(-5, 0), c + Vector2(-1, 4), c + Vector2(5, -4)]), Color.WHITE, 3, true))
			var w3 := VBoxContainer.new()
			w3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			w3.add_theme_constant_override("separation", 0)
			h.add_child(w3)
			w3.add_child(note(q.head, cinzel, 21, Color("2f7d46") if q.done else Color("7a3a20"), 600))
			w3.add_child(note(hand(q.text), spectral, 19, INK, 600))
			continue
		var im := TextureRect.new()
		im.texture = q.pic
		im.custom_minimum_size = Vector2(62, 62)
		im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if not q.known and not q.done:
			im.modulate = Color(0.25, 0.2, 0.2, 0.5)
		h.add_child(im)
		var w := VBoxContainer.new()
		w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		w.add_theme_constant_override("separation", 0)
		h.add_child(w)
		w.add_child(note(q.head, cinzel, 21, Color("2f7d46") if q.done else Color("7a3a20"), 720))
		w.add_child(note(hand(q.text), spectral, 20, INK, 720))
	var b := gold_button(close, cinzel, 21, HUES[2])
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func(): Game.play("click"); chosen.emit(0))
	v.add_child(b)
	b.grab_focus.call_deferred()
	await chosen
	shut(v)

func write(q: String, hint_: String) -> String:
	if robot.size() > 0:
		return robot.pop_front()
	var v := sheet(q)
	var e := LineEdit.new()
	e.placeholder_text = hint_
	e.max_length = 80
	e.add_theme_font_size_override("font_size", 24)
	e.add_theme_color_override("font_color", INK)
	e.add_theme_color_override("font_placeholder_color", Color(INK, 0.5))
	e.add_theme_color_override("caret_color", INK)
	for q2 in ["normal", "focus"]:
		var x := paper(12, Color.WHITE, Color("8a4fc4"))
		x.set_border_width_all(3)
		x.set_corner_radius_all(12)
		x.shadow_size = 0
		e.add_theme_stylebox_override(q2, x)
	v.add_child(e)
	var b := gold_button("Make the wish", cinzel, 24, HUES[3])
	v.add_child(b)
	b.pressed.connect(func(): wrote.emit(e.text))
	e.text_submitted.connect(func(s): wrote.emit(s))
	e.grab_focus.call_deferred()
	var s: String = await wrote
	Game.play("magic")
	shut(v)
	return s

func lamp_spot() -> Vector2:
	return Vector2(paint.size.x - 62, 262)

func lamp_dial(s: Vector2) -> void:
	if wishes < 0 or bars > 0.1 or big_map or asking:
		return
	var p := lamp_spot()
	if wishes > 0:
		for k in 4:
			paint.draw_circle(p, 36 + k * 3, Color(0.7, 0.45, 1.0, 0.08 * (0.6 + 0.4 * sin(t * 2.4))), true, -1, true)
	paint.draw_circle(p, 35, Color(0.12, 0.06, 0.24, 0.9), true, -1, true)
	paint.draw_texture_rect(icon("i_lamp"), Rect2(p - Vector2(28, 30), Vector2(56, 56)), false, Color.WHITE if wishes > 0 else Color(0.4, 0.4, 0.5))
	paint.draw_arc(p, 35, 0, TAU, 40, Color("d9a8ff") if wishes > 0 else Color("6a5a80"), 3, true)
	for k in 3:
		paint.draw_circle(p + Vector2((k - 1) * 16, 26), 5.5, Color("ffd86a") if k < wishes else Color(0.25, 0.2, 0.35), true, -1, true)
	if not touch:
		gem(p + Vector2(0, 42), 12, 1.0, Color("d9a8ff"))
		paint.draw_string(cinzel, p + Vector2(-20, 48), "G", HORIZONTAL_ALIGNMENT_CENTER, 40, 15, Color(0.1, 0.05, 0.2))

func relic_dial(a: float) -> void:
	if relic.is_empty():
		return
	var p := slot(3) + Vector2(14 if not touch else 0, -4)
	var col := Color(relic.color)
	var ok := relic_cool <= 0
	if ok:
		for k in 5:
			paint.draw_circle(p, 45 + k * 3, Color(col, a * 0.10 * (0.6 + 0.4 * sin(t * 3))), true, -1, true)
	paint.draw_circle(p, 44, Color(0.03, 0.05, 0.11, 0.88 * a), true, -1, true)
	if relic.tex:
		paint.draw_texture_rect(relic.tex, Rect2(p - Vector2(38, 38), Vector2(76, 76)), false, Color(1, 1, 1, a) if ok else Color(0.45, 0.47, 0.55, a))
	if relic_cool > 0.02:
		var pts := PackedVector2Array([p])
		for k in 25:
			pts.append(p + Vector2.from_angle(-PI / 2 + TAU * relic_cool * k / 24.0) * 42)
		paint.draw_colored_polygon(pts, Color(0, 0, 0.03, 0.6 * a))
	paint.draw_arc(p, 44, 0, TAU, 48, Color(col if ok else col.darkened(0.5), a), 4, true)
	if not touch:
		gem(p + Vector2(0, 44), 14, a, col)
		paint.draw_string(cinzel, p + Vector2(-20, 50), "R", HORIZONTAL_ALIGNMENT_CENTER, 40, 16, Color(0.05, 0.05, 0.1, a))

func ability(i: int, a: float) -> void:
	var p := slot(i)
	var col: Color = Color(powers[i].color)
	var ok: bool = cool[i] <= 0 and not locked[i]
	if locked[i]:
		a *= 0.45
	var pulse := 0.5 + 0.5 * sin(t * 3)
	if ok:
		for k in 4:
			paint.draw_circle(p, 40 + k * 3, Color(col, a * 0.09 * (0.5 + pulse)), true, -1, true)
	paint.draw_circle(p, 38, Color(0.03, 0.05, 0.11, 0.85 * a), true, -1, true)
	if tex[i]:
		paint.draw_texture_rect(tex[i], Rect2(p - Vector2(30, 30), Vector2(60, 60)), false, Color(1, 1, 1, a) if ok else Color(0.4, 0.42, 0.5, a))
	if not ok:
		var pts := PackedVector2Array([p])
		for k in 25:
			pts.append(p + Vector2.from_angle(-PI / 2 + TAU * cool[i] * k / 24.0) * 36)
		if cool[i] > 0.02:
			paint.draw_colored_polygon(pts, Color(0, 0, 0.03, 0.6 * a))
	paint.draw_arc(p, 38, 0, TAU, 48, Color(GOLD.darkened(0.4), a), 5, true)
	paint.draw_arc(p, 38, 0, TAU, 48, Color(GOLD if ok else GOLD.darkened(0.3), a), 2, true)
	if not touch:
		gem(p + Vector2(0, 38), 13, a)
		paint.draw_string(cinzel, p + Vector2(-20, 44), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 40, 15, Color(1, 0.95, 0.8, a))

func sprinting() -> bool:
	return touch and stick.length() > 0.96

func take(k: String) -> bool:
	return tapped.erase(k)

func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and touch and not asking:      # a laptop or tablet with a keyboard: keys take over
		touch = false
	if e is InputEventScreenTouch:
		if not touch and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		touch = true
		if e.pressed:
			var p := pads()
			for k in p:
				if e.position.distance_to(p[k][0]) < p[k][1] * 1.15:
					held[e.index] = k
					tapped[k] = true
					return
			if e.position.x < paint.size.x * 0.45 and stick_id < 0:
				stick_id = e.index
				stick_from = e.position
			else:
				if look_id >= 0 and pinch_id < 0:
					pinch_id = e.index
					pinch[1] = e.position
				else:
					look_id = e.index
					pinch[0] = e.position
		else:
			held.erase(e.index)
			if e.index == stick_id:
				stick_id = -1
				stick = Vector2.ZERO
			if e.index == look_id or e.index == pinch_id:
				look_id = -1
				pinch_id = -1
	elif e is InputEventScreenDrag and e.index in [look_id, pinch_id] and pinch_id >= 0:      # two fingers: zoom
		var was: float = pinch[0].distance_to(pinch[1])
		pinch[0 if e.index == look_id else 1] = e.position
		zoom -= log(maxf(pinch[0].distance_to(pinch[1]), 20.0) / maxf(was, 20.0)) * 1.2
	elif e is InputEventScreenDrag and e.index == look_id:
		look += e.relative
		pinch[0] = e.position
	elif e is InputEventMouseButton and e.pressed and not asking and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		zoom += 0.12 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -0.12
	elif e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		look += e.relative
	elif e is InputEventScreenDrag and e.index == stick_id:
		stick = ((e.position - stick_from) / 65.0).limit_length(1)

