extends Control
const Look := preload("res://scripts/look.gd")
## The travel map: a painted world with ten little landmarks, a ticket desk, travellers, upgrades and the souvenir shelf.
const Lore := preload("res://scripts/lore.gd")
const Hud := preload("res://scripts/hud2d.gd")
const Intro := preload("res://scripts/intro.gd")
const Hero3 := preload("res://scripts/hero3d.gd")
const INK := Color("3b2a1e")
const RED := Color("b8472f")
const BOSS_OF := {"maldives": "kraken", "norway": "giant", "brazil": "root", "egypt": "pharaoh", "baghdad": "sorcerer", "florence": "ink", "mexico": "jaguar", "japan": "conductor", "london": "phantom", "home": "keeper"}
const TINT := {"maldives": Color("16a3a8"), "norway": Color("4b86c9"), "brazil": Color("2f8f46"), "egypt": Color("d18a1f"), "baghdad": Color("8a4fc4"), "florence": Color("d1552f"), "mexico": Color("b5652a"), "japan": Color("d2517f"), "london": Color("44609f"), "home": Color("c2553f")}
var cinzel: Font = load("res://assets/cinzel.woff2")
var spectral: Font = load("res://assets/spectral.woff2")
var world: Texture2D = load("res://art2d/worldmap.jpg")
var at := {}
var land := {}
var t := 0.0
var pick := "maldives"
var plane_at := Vector2.ZERO
var side: PanelContainer
var box: BoxContainer
var bar: HBoxContainer
var tabs := {}
var tab := "map"
var stage: SubViewport
var doll: Node3D
var helper: Node3D
var trying := "kai"
var note := ""
var note_t := 0.0
var coin_t := Hud.icon("i_coin")
var gem_t := Hud.icon("i_gemc")
var pen := StyleBoxFlat.new()

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Game.play_music("day")
	Game.data.where = "map"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for s in Intro.STOPS:
		at[String(s[0]).to_lower()] = s[1]
	at["home"] = Intro.HOME
	for id in Lore.ORDER:
		land[id] = load("res://art2d/land_%s.png" % id)
	pick = Game.data.place
	plane_at = at[pick]
	bar = HBoxContainer.new()
	bar.add_theme_constant_override("separation", 10)
	bar.position = Vector2(20, 14)
	add_child(bar)
	for q in [["World map", "map", Color("2476b8")], ["Travellers", "heroes", Color("d1552f")], ["Upgrades", "up", Color("8a4fc4")], ["Souvenirs", "shelf", Color("2f8f56")], ["Title page", "menu", Color("7a6550")]]:
		var b := Hud.gold_button(q[0], cinzel, 18, q[2])
		b.pressed.connect(func():
			Game.play("click")
			if q[1] == "menu":
				Game.save_game()
				Game.go("menu")
			else:
				tab = q[1]
				show_tab())
		bar.add_child(b)
		tabs[q[1]] = b
	var mu := Hud.gold_button(Game.music_word(), cinzel, 18, Color("a8477e"))
	mu.pressed.connect(func():
		Game.play("click")
		Game.switch_music()
		mu.text = Game.music_word())
	bar.add_child(mu)
	show_tab()

# ------------------------------------------------------------ small building blocks

func words(s: String, size: int, c := INK, f: Font = null, w := 0.0, into: Control = null, mid := false) -> Label:
	var l := Hud.note(s, f if f else spectral, size, c, w, mid)
	(into if into else box).add_child(l)
	return l

func press(s: String, f: Callable, off := false, c := Color("2f8f56"), into: Control = null, z := 20) -> Button:
	var b := Hud.gold_button(s, cinzel, z, c)
	b.disabled = off
	b.pressed.connect(func(): Game.play("click"); f.call())
	(into if into else box).add_child(b)
	return b

func pile(gap := 4, into: Control = null) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	(into if into else box).add_child(v)
	return v

func row(gap := 12, into: Control = null) -> HBoxContainer:
	var v := HBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	(into if into else box).add_child(v)
	return v

func picture(tx: Texture2D, z: Vector2, into: Control, cover := false) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tx
	r.custom_minimum_size = z
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if cover else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	into.add_child(r)
	return r

## A coloured card with rounded corners.
func tile(bg: Color, edge: Color, into: Control, pad := 10) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := Hud.paper(pad, bg, edge)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(18)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(0, 3)
	p.add_theme_stylebox_override("panel", sb)
	into.add_child(p)
	return p

func say(s: String) -> void:
	note = s
	note_t = 3.0

func stop_doll() -> void:
	if stage:
		stage.get_parent().queue_free()
		stage = null
		doll = null

func open_to(id: String) -> bool:
	var i := Lore.ORDER.find(id)
	return i == 0 or Game.cleared(Lore.ORDER[i - 1])

func show_tab() -> void:
	stop_doll()
	if side:
		side.queue_free()
	for k in tabs:
		tabs[k].modulate = Color.WHITE if k == tab else Color(0.8, 0.84, 0.92)
	side = PanelContainer.new()
	side.add_theme_stylebox_override("panel", Hud.paper(16 if tab == "map" else 24))
	add_child(side)
	if tab == "map":
		side.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		side.offset_left = 18
		side.offset_right = -18
		side.offset_top = -172
		side.offset_bottom = -14
		box = HBoxContainer.new()
		box.add_theme_constant_override("separation", 20)
	else:
		side.set_anchors_preset(Control.PRESET_FULL_RECT)
		side.offset_left = 34
		side.offset_right = -34
		side.offset_top = 82
		side.offset_bottom = -22
		box = VBoxContainer.new()
		box.add_theme_constant_override("separation", 10)
	side.add_child(box)
	match tab:
		"map": show_place()
		"heroes": show_heroes()
		"up": show_ups()
		"shelf": show_shelf()

# ------------------------------------------------------------ the place card

func show_place() -> void:
	var L: Array = Lore.PLACES[pick]
	var i := Lore.ORDER.find(pick)
	var p := Game.place_data(pick)
	var open := open_to(pick)
	var frame := tile(Color.WHITE, TINT[pick], box, 4)
	var ph := picture(load("res://art2d/photo_%s.jpg" % pick), Vector2(212, 112), frame, true)
	if not open:
		ph.modulate = Color(0.45, 0.5, 0.65)
	var v := pile(1)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	words("Chapter %d of 10     Levels %d, %d and %d" % [i + 1, i * 3 + 1, i * 3 + 2, i * 3 + 3], 16, Color("8a6a48"), null, 0, v)
	words(L[0], 32, (TINT[pick] as Color).darkened(0.12), cinzel, 0, v)
	words(L[1], 20, INK, null, 0, v)
	var w := pile(4)
	w.custom_minimum_size.x = 330
	w.alignment = BoxContainer.ALIGNMENT_CENTER
	var B: Dictionary = Lore.BOSS[BOSS_OF[pick]]
	if not open:
		words("Locked. Win the night in %s first." % Lore.PLACES[Lore.ORDER[i - 1]][0], 21, RED, null, 330, w)
	elif p.cleared:
		words("Best night: %d of 3 stars" % p.stars, 21, Color("b5760f"), null, 330, w)
		words("You won: %s" % B.reward[1], 19, INK, null, 330, w)
		words("Secret place: %s" % ("found" if p.secret else "still hidden"), 19, INK, null, 330, w)
	else:
		words("Night boss: %s" % B.name.capitalize(), 21, RED, null, 330, w)
		if Game.waiting(pick):
			words("Saved exactly where you stopped.", 19, Color("2f7d46"), null, 330, w)
		elif pick in Game.data.tickets:
			words("Souvenirs found: %d of 3" % p.found.filter(func(f): return not f in Lore.WEAPONS[pick] and not f in ["secret", "treasure"]).size(), 19, INK, null, 330, w)
	if not open:
		return
	var z := pile(8)
	z.custom_minimum_size.x = 280
	z.alignment = BoxContainer.ALIGNMENT_CENTER
	var price: int = Lore.TICKETS[pick]
	if not pick in Game.data.tickets:
		var short: int = price - Game.data.coins
		press("Buy ticket: %d coins" % price, buy_ticket, short > 0, Color("d1552f"), z)
		if short > 0:
			words("%d more coins needed. Older places fill up with coins again." % short, 16, RED, null, 280, z)
			if Game.data.gems >= 1:
				press("Swap 1 gem for 15 coins", func(): Game.data.gems -= 1; Game.data.coins += 15; Game.save_game(); show_tab(), false, Color("2476b8"), z, 16)
		return
	if Game.waiting(pick):
		press("Continue", fly, false, Color("2f8f56"), z, 26)
	elif p.cleared and p.stage == 0:
		press("Play again", func(): Game.replay(pick); fly(), false, Color("2f8f56"), z, 24)
		words("Coins and souvenirs come back.", 16, INK, null, 280, z, true)
	else:
		press(["Start the day", "Start the night", "Face the boss"][p.stage] if p.found.size() == 0 or p.stage > 0 else "Continue the day", fly, false, Color("2f8f56"), z, 24)

func buy_ticket() -> void:
	Game.data.coins -= Lore.TICKETS[pick]
	Game.data.tickets.append(pick)
	Game.save_game()
	Game.play("win")
	say("Ticket to %s!" % Lore.PLACES[pick][0])
	show_tab()

func fly() -> void:
	Game.data.place = pick
	Game.data.started = true
	Game.data.where = "place"
	Game.save_game()
	Game.go("place")

# ------------------------------------------------------------ travellers

func show_heroes() -> void:
	trying = Game.data.hero if not Lore.HEROES.has(trying) else trying
	words("Choose your traveller", 30, RED, cinzel)
	var h := row(24)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var g := GridContainer.new()
	g.columns = 5
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(g)
	var hues := [Color("bfe3f5"), Color("ffd9c2"), Color("d5efc4"), Color("fbe6a4"), Color("e3d3f6")]
	var n := 0
	for k in Lore.HEROES:
		var Q: Dictionary = Lore.HEROES[k]
		var own: bool = k in Game.data.heroes
		var c := tile(hues[n % 5] if own else Color("d9d4ca"), Color("e08a1e") if k == trying else (hues[n % 5] as Color).darkened(0.3), g, 7)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		c.gui_input.connect(func(e):
			if e is InputEventMouseButton and e.pressed:
				Game.play("click")
				trying = k
				show_tab.call_deferred())
		var v := pile(0, c)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var im := picture(load("res://art2d/hero_%s.png" % k), Vector2(110, 140), v)
		if not own:
			im.modulate = Color(0.62, 0.62, 0.72)
		words(Q.name, 19, INK, cinzel, 0, v, true)
		words(("With you" if Game.data.hero == k else "Ready") if own else "\n".join(PackedStringArray(([] if Q.coins == 0 else ["%d coins" % Q.coins]) + ([] if Q.gems == 0 else ["%d gems" % Q.gems]))), 15, Color("2f7d46") if own else RED, null, 0, v, true)
		n += 1
	var r := tile(Color("dff0f7"), Color("5aa6c4"), h, 14)
	var side2 := pile(6, r)
	side2.custom_minimum_size.x = 330
	var vc := SubViewportContainer.new()
	vc.custom_minimum_size = Vector2(320, 236)
	vc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vc.stretch = true
	side2.add_child(vc)
	stage = SubViewport.new()
	stage.own_world_3d = true
	stage.transparent_bg = true
	stage.msaa_3d = Viewport.MSAA_4X
	vc.add_child(stage)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("a9b8e8")
	env.ambient_light_energy = 0.6
	var we := WorldEnvironment.new()
	we.environment = env
	stage.add_child(we)
	var s := DirectionalLight3D.new()
	s.rotation_degrees = Vector3(-38, 30, 0)
	s.light_energy = 0.85
	stage.add_child(s)
	var c := Camera3D.new()
	c.fov = 25
	c.position = Vector3(0, 0.78, 3.75)
	stage.add_child(c)
	c.make_current()
	set_doll()
	var H: Dictionary = Lore.HEROES[trying]
	words(H.name, 28, RED, cinzel, 0, side2, true)
	words("%s. %s." % [H.about, H.perk_text], 19, INK, null, 330, side2, true)
	if trying in Game.data.heroes:
		press("Travel as %s" % H.name if Game.data.hero != trying else "Travelling with you", func(): Game.data.hero = trying; Game.data.name = H.name; Game.save_game(); show_tab(), Game.data.hero == trying, Color("2f8f56"), side2)
	else:
		press("Unlock", func():
			Game.data.coins -= H.coins
			Game.data.gems -= H.gems
			Game.data.heroes.append(trying)
			Game.data.hero = trying
			Game.data.name = H.name
			Game.save_game()
			Game.play("win")
			say("%s joins the trip!" % H.name)
			show_tab(), Game.data.coins < H.coins or Game.data.gems < H.gems, Color("d1552f"), side2)

func set_doll() -> void:
	if not helper:
		helper = load("res://scripts/walk.gd").new()
		helper.lamp_img = Image.create(14, 2, false, Image.FORMAT_RGBAF)
		helper.lamp_tex = ImageTexture.create_from_image(helper.lamp_img)
		helper.make_shaders_only()
	doll = Hero3.new()
	stage.add_child(doll)
	doll.setup(trying, helper.person_mat(), false)
	doll.roam = true

func _exit_tree() -> void:
	if helper:
		helper.free()

# ------------------------------------------------------------ upgrades and shelf

func show_ups() -> void:
	words("Upgrades", 30, RED, cinzel)
	words("They travel with you to every place.", 20)
	var h := row(18)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var look := {"heart": [Color("ffd3cf"), Color("d8433b")], "power": [Color("ffe3b3"), Color("d17a1c")], "magic": [Color("e4d3fa"), Color("7d45c4")], "magnet": [Color("cdeaf6"), Color("2476b8")]}
	for k in Lore.UPGRADES:
		var n: int = Game.data.up[k]
		var c := tile(look[k][0], look[k][1], h, 18)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var v := pile(10, c)
		var pic := Control.new()
		pic.custom_minimum_size = Vector2(150, 140)
		pic.size_flags_vertical = Control.SIZE_EXPAND_FILL
		pic.draw.connect(func(): emblem(pic, k, look[k][1]))
		v.add_child(pic)
		words(Lore.UPGRADES[k][0], 27, look[k][1], cinzel, 0, v, true)
		words(Lore.UPGRADES[k][1] + " each step", 18, INK, null, 190, v, true).custom_minimum_size.y = 56
		var dots := Control.new()
		dots.custom_minimum_size = Vector2(150, 26)
		dots.draw.connect(func():
			for i in Lore.UP_GEMS.size():
				var o := Vector2(dots.size.x / 2 + (i - 1.5) * 34, 13)
				Look.dot(dots, o, 11, Color.WHITE)
				Look.dot(dots, o, 8, look[k][1] if i < n else Color(0, 0, 0, 0.12)))
		v.add_child(dots)
		if n >= Lore.UP_GEMS.size():
			press("Complete", func(): pass, true, look[k][1], v)
		else:
			var cost: int = Lore.UP_GEMS[n]
			press("%d gems" % cost, func():
				Game.data.gems -= cost
				Game.data.up[k] += 1
				Game.save_game()
				Game.play("win")
				show_tab(), Game.data.gems < cost, look[k][1], v)
	var b := press("Swap 1 gem for 15 coins", func(): Game.data.gems -= 1; Game.data.coins += 15; Game.save_game(); show_tab(), Game.data.gems < 1, Color("2476b8"), null, 17)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

func emblem(c: Control, k: String, col: Color) -> void:
	var o := c.size / 2
	Look.dot(c, o + Vector2(0, 4), 64, Color(col.darkened(0.4), 0.3))
	Look.dot(c, o, 64, Color.WHITE)
	Look.dot(c, o, 57, col)
	Look.dot(c, o + Vector2(-8, -10), 42, Color(1, 1, 1, 0.13))
	var w := Color("fffaf0")
	match k:
		"heart":
			var v := PackedVector2Array()
			for i in 40:
				var a := i * TAU / 40
				v.append(o + Vector2(16 * pow(sin(a), 3), -(13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a))) * 2.1)
			c.draw_colored_polygon(v, w)
		"power":
			for s in [-1, 1]:
				c.draw_set_transform(o, s * 0.7)
				c.draw_colored_polygon(PackedVector2Array([Vector2(-5, 14), Vector2(-5, -34), Vector2(0, -44), Vector2(5, -34), Vector2(5, 14)]), w)
				c.draw_rect(Rect2(-14, 14, 28, 6), Color("ffe08a"))
				c.draw_rect(Rect2(-3.5, 20, 7, 17), Color("7a4a20"))
			c.draw_set_transform(Vector2.ZERO)
		"magic":
			star(o + Vector2(-4, 4), 36, w, c)
			star(o + Vector2(28, -26), 13, Color("ffe08a"), c)
			star(o + Vector2(-32, -26), 9, Color("ffe08a"), c)
		"magnet":
			c.draw_arc(o + Vector2(0, 4), 24, 0, PI, 30, w, 17, true)
			for s in [-1, 1]:
				c.draw_rect(Rect2(o + Vector2(24 * s - 8.5, -18), Vector2(17, 23)), w)
				c.draw_rect(Rect2(o + Vector2(24 * s - 8.5, -32), Vector2(17, 14)), Color("e0483c"))

func show_shelf() -> void:
	words("Souvenir shelf", 30, RED, cinzel)
	var wood := tile(Color("a8703f"), Color("6b4122"), box, 16)
	wood.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var g := GridContainer.new()
	g.columns = 5
	g.add_theme_constant_override("h_separation", 14)
	g.add_theme_constant_override("v_separation", 14)
	wood.add_child(g)
	for id in Lore.ORDER:
		var b: Dictionary = Lore.BOSS[BOSS_OF[id]]
		var got: bool = b.reward[0] in Game.data.rewards
		var c := tile(Color("ffe9b8") if got else Color("7d5230"), Color("ffd27a") if got else Color("5c3a1f"), g, 8)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var v := pile(2, c)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		var im := picture(Hud.icon("i_" + b.reward[0]) if got or Hud.icon("i_" + b.reward[0]) else gem_t, Vector2(110, 110), v)
		if not got:
			im.modulate = Color(0.1, 0.06, 0.04, 0.45)
		words(b.reward[1] if got else "Hidden in %s" % Lore.PLACES[id][0], 17, INK if got else Color("e8cfa8"), null, 0, v, true)
	words("Every boss leaves you one special souvenir." if not "keeper" in Game.data.friends else "And one small friend, who sits by the window.", 19, INK, null, 0, null, true)

# ------------------------------------------------------------ drawing the map

func _process(dt: float) -> void:
	t += dt
	note_t -= dt
	plane_at = plane_at.lerp(at[pick], minf(1, dt * 3))
	if doll:
		doll.heading = -PI / 2 + sin(t * 0.7) * 0.5
		doll.pose("idle" if fmod(t, 7) < 5 else "win")
		doll.apply(dt)
	if Input.is_action_just_pressed("ui_cancel"):
		if tab != "map":
			tab = "map"
			show_tab()
		else:
			Game.go("menu")
			set_process(false)
	queue_redraw()

## The world always fits: by its height in a wide window, by its width in a narrow one, so that every place can be reached.
func view() -> Transform2D:
	if size.x / size.y < 1.62:
		var k := size.x / 1280.0
		return Transform2D(0, Vector2(k, k), 0, Vector2(0, maxf(56.0, (size.y - 130.0 - 720 * k) / 2)))
	var s := size.y / 720.0          # a very wide phone gets more sea at the sides
	return Transform2D(0, Vector2(s, s), 0, Vector2((size.x - 1280 * s) / 2, -16))

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and tab == "map":
		var m := view().affine_inverse() * e.position as Vector2
		for id in at:
			if m.distance_to(at[id] + Vector2(0, -12)) < 44:
				pick = id
				Game.play("click")
				show_tab()

func card(r: Rect2, bg: Color, edge: Color, rad := 12, w := 2) -> void:
	pen.bg_color = bg
	pen.border_color = edge
	pen.set_border_width_all(w)
	pen.set_corner_radius_all(rad)
	draw_style_box(pen, r)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("17508c"))
	var m := view()
	draw_set_transform_matrix(m)
	if m.origin.x > 0:          # more sea left and right
		var wide := m.origin.x / m.get_scale().x
		draw_texture_rect_region(world, Rect2(-wide, 0, wide + 1, 746), Rect2(2, 0, 4, world.get_height()))
		draw_texture_rect_region(world, Rect2(1279, 0, wide + 1, 746), Rect2(world.get_width() - 6, 0, 4, world.get_height()))
	if m.origin.y > 0:          # more sea above and below
		var far := size.y / m.get_scale().y
		draw_texture_rect_region(world, Rect2(0, -far, 1280, far + 1), Rect2(0, 2, world.get_width(), 4))
		draw_texture_rect_region(world, Rect2(0, 745, 1280, far), Rect2(0, world.get_height() - 6, world.get_width(), 4))
	draw_texture_rect(world, Rect2(0, 0, 1280, 746), false)
	# slow clouds and their shadows
	for i in 7:
		var p := Vector2(fmod(i * 233.0 + t * (6 + i % 3), 1500.0) - 110, 60 + fmod(i * 131.0, 560.0))
		for k in 5:
			Look.dot(self, p + Vector2(k * 19 + 24, 34 + 5 * sin(k * 2.0)), 17 - absf(k - 2) * 3, Color(0, 0.08, 0.2, 0.07))
		for k in 5:
			Look.dot(self, p + Vector2(k * 19, 5 * sin(k * 2.0)), 18 - absf(k - 2) * 3, Color(1, 1, 1, 0.34))
	for i in Lore.ORDER.size() - 1:
		var a: Vector2 = at[Lore.ORDER[i]]
		var b: Vector2 = at[Lore.ORDER[i + 1]]
		var c := (a + b) / 2 + Vector2(0, -0.2 * a.distance_to(b))
		var on := Game.cleared(Lore.ORDER[i])
		var num := int(a.distance_to(b) / 13.0) + 4
		for k in num:
			var u := (k + (fmod(t * 0.6, 1.0) if on else 0.0)) / num
			var q := a.lerp(c, u).lerp(c.lerp(b, u), u)
			Look.dot(self, q + Vector2(1, 2), 3.2, Color(0, 0.05, 0.15, 0.3))
			Look.dot(self, q, 3.0 if on else 2.4, Color("ffd23f") if on else Color(1, 1, 1, 0.55))
	for id in Lore.ORDER:
		var p: Vector2 = at[id]
		var ok := open_to(id)
		var got := Game.cleared(id)
		var on: bool = id == pick
		var k := 1.0 + (0.16 + 0.03 * sin(t * 3)) * float(on) + 0.05 * sin(t * 3.4) * float(ok and not got and not on)
		draw_set_transform_matrix(m * Transform2D(0, Vector2(k, k * 0.42), 0, p + Vector2(0, 16)))
		if on:
			Look.dot(self, Vector2.ZERO, 52, Color(1, 0.86, 0.35, 0.55 + 0.2 * sin(t * 4)))
		Look.dot(self, Vector2.ZERO, 38, Color(0, 0.05, 0.1, 0.3))
		draw_set_transform_matrix(m)
		var tx: Texture2D = land[id]
		var z := tx.get_size() * 74.0 / maxf(tx.get_width(), tx.get_height()) * k
		draw_texture_rect(tx, Rect2(p + Vector2(-z.x / 2, 22 - z.y), z), false, Color.WHITE if ok else Color(0.42, 0.48, 0.62))
		var nm := "%d  %s" % [Lore.ORDER.find(id) + 1, Lore.PLACES[id][0]]
		var w := cinzel.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 22
		card(Rect2(p + Vector2(-w / 2, 25), Vector2(w, 25)), TINT[id] if ok else Color("56627a"), Color("fff3d0") if ok else Color("93a0b5"), 12, 2)
		draw_string(cinzel, p + Vector2(-w / 2, 43), nm, HORIZONTAL_ALIGNMENT_CENTER, w, 15, Color.WHITE)
		if got:
			for j in 3:
				star(p + Vector2(-19 + j * 19, 14 - z.y - 2), 9, Color("7a4a10"))
				star(p + Vector2(-19 + j * 19, 14 - z.y - 2), 7, Color("ffd23f") if j < Game.data.places[id].stars else Color("cbb48a"))
		if not ok:
			var o := p + Vector2(0, -6)
			draw_arc(o + Vector2(0, -6), 7, PI, TAU, 12, Color("e8eef8"), 3.5, true)
			card(Rect2(o + Vector2(-11, -6), Vector2(22, 17)), Color("e8eef8"), Color("56627a"), 4, 1)
	# the little plane
	var q := plane_at + Vector2(46, -48 + 5 * sin(t * 2))
	draw_colored_polygon(PackedVector2Array([q + Vector2(2, -1), q + Vector2(-6, -15), q + Vector2(-12, -15), q + Vector2(-7, -1)]), Color("c23f2a"))
	draw_colored_polygon(PackedVector2Array([q + Vector2(-23, 0), q + Vector2(-16, -6), q + Vector2(14, -6), q + Vector2(25, -1), q + Vector2(15, 5), q + Vector2(-15, 4)]), Color.WHITE)
	draw_colored_polygon(PackedVector2Array([q + Vector2(4, 1), q + Vector2(-9, 18), q + Vector2(-15, 18), q + Vector2(-7, 1)]), Color("e8573c"))
	draw_colored_polygon(PackedVector2Array([q + Vector2(-15, -4), q + Vector2(-25, -17), q + Vector2(-18, -17), q + Vector2(-8, -5)]), Color("e8573c"))
	for k in 3:
		Look.dot(self, q + Vector2(-5 + k * 7, -2), 1.8, Color("2f86c4"))
	# two eyes that should not be on a map
	if fmod(t, 9) > 6.5 and not "keeper" in Game.data.friends:
		for s in [-1, 1]:
			Look.dot(self, Vector2(1000 + 20 * sin(t * 0.3) + 9 * s, 470), 4.5, Color(1, 0.95, 0.6))
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if tab != "map":
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.1, 0.25, 0.45))
	var x := size.x - 300
	for k in [[coin_t, Game.data.coins, Color("b5760f")], [gem_t, Game.data.gems, Color("1c78b5")]]:
		card(Rect2(x, 16, 134, 44), Color("fff5dc"), k[2], 22, 3)
		if k[0]:
			draw_texture_rect(k[0], Rect2(x + 9, 20, 36, 36), false)
		draw_string(cinzel, Vector2(x + 52, 46), str(k[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 23, k[2])
		x += 146
	if note_t > 0:
		var a := minf(1, note_t)
		var w := cinzel.get_string_size(note, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x + 70
		card(Rect2((size.x - w) / 2, 84, w, 56), Color(0.16, 0.5, 0.3, a), Color(1, 0.93, 0.7, a), 28, 3)
		draw_string(cinzel, Vector2(0, 122), note, HORIZONTAL_ALIGNMENT_CENTER, size.x, 28, Color(1, 1, 1, a))

func star(p: Vector2, r: float, c: Color, on: CanvasItem = self) -> void:
	var v := PackedVector2Array()
	for i in 10:
		v.append(p + Vector2.from_angle(-PI / 2 + i * PI / 5) * (r if i % 2 == 0 else r * 0.45))
	on.draw_colored_polygon(v, c)
