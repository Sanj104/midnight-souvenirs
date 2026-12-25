import re
p='/home/claude/MidnightSouvenirs/scripts/hud2d.gd'; s=open(p).read()
def r(a,b,c=1):
    global s
    assert a in s,a[:70]; s=s.replace(a,b,c)
def fn(name,new):
    global s
    m=re.search(r'(?ms)^(static )?func '+name+r'\(.*?(?=^(?:static )?func |^var |^signal |^## |\Z)',s); assert m,name; s=s[:m.start()]+new.strip('\n')+'\n\n'+s[m.end():]
r('var line := {"text": "", "t": 99.0, "life": 0.0}','var line := {"text": "", "who": "", "t": 99.0, "life": 0.0}\nvar pen := StyleBoxFlat.new()\nconst INK := Color("3b2a1e")\nconst PAPER := Color("fff5dc")')
fn('say','''
func say(s: String, life := 3.0, who := "") -> void:
	if who == "" and s.begins_with("The genie: "):
		who = "The genie"
		s = s.trim_prefix("The genie: ").trim_prefix("\\"").trim_suffix("\\"")
	line = {"text": s, "who": who, "t": 0.0, "life": life}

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
''')
a=s.index('	if goal != "" and bars < 0.1:'); b=s.index('	if bars > 0.01:'); s=s[:a]+'''	if goal != "" and bars < 0.1:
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
'''+s[b:]
a=s.index('		center(spectral, line.text, s.y'); b=s.index('	if banner.t < banner.life:'); s=s[:a]+'''		if line.life < 20 or bars > 0.01:
			low -= 0.0
		speech(s, al, minf(low, s.y - s.y * 0.11 * smoothstep(0, 1, bars) - 14) if bars > 0.01 else low)
'''+s[b:]
s=s.replace('''		if line.life < 20 or bars > 0.01:
			low -= 0.0
''','')
r('''		paint.draw_rect(Rect2(0, y - 92, s.x, 158), Color(0.01, 0.01, 0.04, 0.55 * al))''','''		var bs := fit(cinzel, banner.big, 84, s.x * 0.9)
		sz = int(bs * grow)
		bw = minf(bw, s.x * 0.9)
		var st := s.x - 160
		var sh := spectral.get_multiline_string_size(banner.small, HORIZONTAL_ALIGNMENT_CENTER, st, 25).y
		paint.draw_rect(Rect2(0, y - 92, s.x, 134 + sh), Color(0.01, 0.01, 0.04, 0.6 * al))''')
r('for yy in [y - 92, y + 66]:','for yy in [y - 92, y + 42 + sh]:')
r('		center(spectral, banner.small, y + 52, 25, Color(0.82, 0.88, 0.96, al))','		paint.draw_multiline_string(spectral, Vector2(80, y + 30 + spectral.get_ascent(25)), banner.small, HORIZONTAL_ALIGNMENT_CENTER, st, 25, -1, Color(0.86, 0.91, 1.0, al))')
r('d["esc"] = [Vector2(44, 160), 26, "Exit"]','d["esc"] = [Vector2(44, 170), 26, "Menu"]\n	d["diary"] = [Vector2(110, 170), 28, "Diary"]')
r('"map": d["map"], "esc": d["esc"]}','"map": d["map"], "esc": d["esc"], "diary": d["diary"]}')
fn('sheet','''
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
''')
fn('shut','''
func shut(v: Control) -> void:
	(v.get_meta("root") as Control).queue_free()
	asking = false
	line.t = 99
	if DisplayServer.get_name() != "headless" and not touch:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
''')
fn('gold_button','''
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
''')
a=s.index('func choose('); b=s.index('func write('); s=s[:a]+'''const HUES := [Color("2476b8"), Color("d1552f"), Color("2f8f56"), Color("8a4fc4"), Color("b5832a"), Color("b83f6e")]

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

## The travel diary: what you were told, in words. No arrows, no distances.
func diary(head: String, rows: Array) -> void:
	var v := sheet("", 860)
	v.add_child(note(head, cinzel, 34, Color("b8472f"), 860, true))
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.custom_minimum_size = Vector2(860, minf(paint.size.y - 260, 96.0 * rows.size() + 10))
	v.add_child(sc)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	sc.add_child(list)
	for q in rows:
		var pc := PanelContainer.new()
		var sb := paper(10, Color("ffe9b8") if q.done else (Color("e3f3f7") if q.known else Color("efe6d2")), Color("e0b45c") if q.done else (Color("6fb3c8") if q.known else Color("cbbfa4")))
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(14)
		sb.shadow_size = 0
		pc.add_theme_stylebox_override("panel", sb)
		list.add_child(pc)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		pc.add_child(h)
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
		w.add_child(note(q.text, spectral, 20, INK, 720))
	var b := gold_button("Close the diary", cinzel, 21, HUES[2])
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func(): Game.play("click"); chosen.emit(0))
	v.add_child(b)
	b.grab_focus.call_deferred()
	await chosen
	shut(v)

'''+s[b:]
r('gold_button("Make the wish", cinzel)','gold_button("Make the wish", cinzel, 24, HUES[3])')
s=s[:s.index('func results(')]
open(p,'w').write(s)
w='/home/claude/MidnightSouvenirs/scripts/walk.gd'; s=open(w).read()
r('if(c.a < .01) continue;','if(c.a < .01) break;')
print('sea loop', 'for(int i=0;i<14;i++){ vec4 p=texelFetch(lamps,ivec2(i,0),0); vec4 k=texelFetch(lamps,ivec2(i,1),0);' in s)
r('	hud.say("%s:  %s" % [who, s], 60.0)','	hud.say(s, 60.0, who)'); r('1.2 + s.length() * 0.055','1.8 + s.length() * 0.065')
r('if tap(KEY_E, "use") or tap(KEY_SPACE, "jump"):','if not hud.asking and (tap(KEY_E, "use") or tap(KEY_SPACE, "jump")):')
r('''	for m in mats:
		m.set_shader_parameter("night", night)
		m.set_shader_parameter("midnight", ending)
''','''	if night != was_night or ending != was_end:
		was_night = night
		was_end = ending
		for m in mats:
			m.set_shader_parameter("night", night)
			m.set_shader_parameter("midnight", ending)
''')
r('''		g[0].set_shader_parameter("on", g[2] * smoothstep(g[1], g[1] + 0.012, tod))''','''		var v: float = g[2] * smoothstep(g[1], g[1] + 0.012, tod)
		if g.size() < 4:
			g.append(-1.0)
		if absf(g[3] - v) > 0.001:
			g[3] = v
			g[0].set_shader_parameter("on", v)''')
r('func keep(m: ShaderMaterial) -> ShaderMaterial:\n','var was_night := -1.0\nvar was_end := -1.0\n\nfunc keep(m: ShaderMaterial) -> ShaderMaterial:\n	m.set_shader_parameter("night", maxf(was_night, 0.0))\n	m.set_shader_parameter("midnight", maxf(was_end, 0.0))\n')
open(w,'w').write(s)
g='/home/claude/MidnightSouvenirs/scripts/game.gd'; s=open(g).read()
r('"last": {}, "touch_seen": false}','"last": {}, "touch_seen": false, "where": "map", "pic": -1, "pic_auto": 0}')
r('	p.trials = []\n	p.stage = 0\n','	p.trials = []\n	p.stage = 0\n	p.erase("now")\n\n## Is there an unfinished visit to step straight back into?\nfunc waiting(id: String) -> bool:\n	return data.places.has(id) and data.places[id].has("now")\n')
open(g,'w').write(s)
h='/home/claude/MidnightSouvenirs/scripts/hero3d.gd'; s=open(h).read()
r('func setup(n: String, m: ShaderMaterial, wear := false) -> void:','''static var known := {}

## The sculpted parts of one character, read from disk only once.
static func shapes(n: String) -> Dictionary:
	if known.has(n):
		return known[n]
	var file := "res://world/ppl/%s.glb" % n
	if not ResourceLoader.exists(file):
		file = "res://world/mon/%s.glb" % n
	if not ResourceLoader.exists(file):
		file = "res://world/%s.glb" % n
	var src: Node = load(file).instantiate()
	var found := {}
	for q in src.find_children("*", "MeshInstance3D", true, false):
		found[String(q.name).to_lower()] = q.mesh
	src.free()
	known[n] = found
	return found

func setup(n: String, m: ShaderMaterial, wear := false) -> void:''')
a=s.index('	var file := "res://world/ppl/%s.glb" % n',s.index('func setup(')); b=s.index('	src.free()\n',a)+len('	src.free()\n'); s=s[:a]+'	var found := shapes(n)\n'+s[b:]
open(h,'w').write(s)
