extends Control
## Front page: a painted view of the island behind, your traveller in front, gold buttons.
const Hud := preload("res://scripts/hud2d.gd")
const Hero3 := preload("res://scripts/hero3d.gd")
const Lore := preload("res://scripts/lore.gd")
var cinzel: Font = load("res://assets/cinzel.woff2")
var spectral: Font = load("res://assets/spectral.woff2")
var t := 0.0
var day: Texture2D = load("res://art2d/menu_day.jpg")
var dusk: Texture2D = load("res://art2d/menu_night.jpg")
var doll: Node3D
var helper: Node3D
var box: VBoxContainer
var help: Control
var sure := false
var sound: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Game.play_music("day")
	var vc := SubViewportContainer.new()
	vc.stretch = true
	vc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vc)
	vc.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	vc.offset_left = -640
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_4X if Game.light == 0 else (Viewport.MSAA_2X if Game.light == 1 else Viewport.MSAA_DISABLED)
	vc.add_child(vp)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("a9b8e8")
	env.ambient_light_energy = 0.6
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	var s := DirectionalLight3D.new()
	s.rotation_degrees = Vector3(-38, 30, 0)
	s.light_energy = 0.85
	vp.add_child(s)
	var c := Camera3D.new()
	c.fov = 24
	c.position = Vector3(0, 0.80, 4.35)
	vp.add_child(c)
	c.make_current()
	helper = load("res://scripts/walk.gd").new()
	helper.lamp_img = Image.create(14, 2, false, Image.FORMAT_RGBAF)
	helper.lamp_tex = ImageTexture.create_from_image(helper.lamp_img)
	helper.make_shaders_only()
	doll = Hero3.new()
	vp.add_child(doll)
	doll.setup(Game.data.hero, helper.person_mat(), true)
	doll.roam = true
	doll.heading = -PI / 2 - 0.25
	doll.rotation.y = doll.heading
	box = VBoxContainer.new()
	box.position = Vector2(84, 296)
	box.custom_minimum_size.x = 340
	box.add_theme_constant_override("separation", 16)
	add_child(box)
	var first := true
	for q in [["Continue", go_on], ["New Adventure", fresh], ["How to Play", show_help], ["Music", tune], ["Quit", func(): get_tree().quit()]]:
		if q[0] == "Continue" and not Game.data.started or q[0] == "Quit" and (OS.has_feature("mobile") or OS.has_feature("web")):
			continue
		var b := Hud.gold_button(q[0], cinzel, 25, {"Continue": Color("2f8f56"), "New Adventure": Color("d1552f"), "How to Play": Color("2476b8"), "Music": Color("8a4fc4"), "Quit": Color("7a6550")}[q[0]])
		b.pressed.connect(func(): Game.play("click"); q[1].call() if q[0] != "New Adventure" else fresh(b))
		if q[0] == "Music":
			b.text = Game.music_word()
			sound = b
		box.add_child(b)
		if first:
			b.grab_focus()
		first = false

func tune() -> void:
	Game.switch_music()
	sound.text = Game.music_word()

func go_on() -> void:
	if Game.data.where == "place" and Game.waiting(Game.data.place):
		Game.go("place")
	else:
		Game.go("map")

func fresh(b: Button) -> void:
	if Game.data.started and not sure:
		sure = true
		b.text = "Erase everything? Tap again"
		return
	Game.reset()
	Game.data.started = true
	Game.save_game()
	Game.go("intro")

func show_help() -> void:
	if help:
		help.queue_free()
		help = null
		return
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.08, 0.2, 0.55)
	help = shade
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cc := CenterContainer.new()
	shade.add_child(cc)
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", Hud.paper(26))
	cc.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	pc.add_child(v)
	var ink := Color("3b2a1e")
	v.add_child(Hud.note("How to play", cinzel, 36, Color("b8472f"), 1040, true))
	var two := HBoxContainer.new()
	two.add_theme_constant_override("separation", 26)
	v.add_child(two)
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 6)
	two.add_child(left)
	for q in [["i_shell", "By day: find 3 souvenirs", "They shine and sparkle. Pick them up with %s." % ("Use" if hands_() else "E")], ["i_teddy", "Help people", "They show you hidden things."], ["i_coin", "Collect coins and gems", "They buy tickets, friends and upgrades."], ["r_egypt", "Find the lost powers", "Go inside the great buildings."], ["i_nightlight", "Go to bed", "With 3 souvenirs, sleep. Night begins."], ["w_cutlass", "By night: 3 jobs, then the boss", "The right souvenir breaks its armour."]]:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		left.add_child(h)
		var im := TextureRect.new()
		im.texture = Hud.icon(q[0])
		im.custom_minimum_size = Vector2(62, 62)
		im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		h.add_child(im)
		var w := VBoxContainer.new()
		w.add_theme_constant_override("separation", 0)
		h.add_child(w)
		w.add_child(Hud.note(q[1], cinzel, 20, Color("7a3a20"), 400))
		w.add_child(Hud.note(q[2], spectral, 18, ink, 400))
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 7)
	two.add_child(g)
	var hands := hands_()
	var keys_ := [["W A S D", "Move, or arrows"], ["Mouse", "Look around"], ["Shift", "Run"], ["Space", "Jump, twice: higher"], ["Hold Space", "Float down"], ["Wheel", "Camera near, far"], ["E", "Talk, take, open"], ["H", "What do I do?"], ["Tab", "Diary"], ["M", "Map"], ["V", "Call your bike"], ["Esc", "Pause and save"], ["Left click", "Hit"], ["Right click", "Block"], ["C", "Roll"], ["1  2  3", "Souvenir magic"], ["F", "Eat food"], ["Q", "Change weapon"], ["R    T", "Lost power, change"], ["G", "Genie (Baghdad)"]]
	if hands:
		keys_ = [["Left thumb", "Walk"], ["Right thumb", "Look around"], ["Two fingers", "Camera near, far"], ["Jump", "Twice: higher"], ["Hold Jump", "Float down"], ["Use", "Talk, take, open"], ["Help", "What do I do?"], ["Diary", "Your clues"], ["Map", "Map"], ["Ride", "Call your bike"], ["Menu", "Pause and save"], ["Eat", "Eat food"], ["Strike", "Hit"], ["Block", "Block"], ["Roll", "Roll away"], ["Swap", "Change weapon"], ["Pictures", "Souvenir magic, lost power"], ["Lamp", "Genie (Baghdad)"]]
	for q in keys_:
		var k := PanelContainer.new()
		var sb := Hud.paper(4, Color("2b4f78"), Color("88b4dc"))
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(9)
		sb.shadow_size = 0
		k.add_theme_stylebox_override("panel", sb)
		k.add_child(Hud.note(q[0], cinzel, 15, Color.WHITE, 104, true))
		k.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		g.add_child(k)
		var tl := Hud.note(q[1], spectral, 18, ink, 138)
		tl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		g.add_child(tl)
	v.add_child(Hud.note("The game saves itself. You can stop at any time." if hands else "On a phone: left thumb moves, right thumb looks, buttons do the rest.", spectral, 17, Color("7a5a3a"), 1040, true))
	var b := Hud.gold_button("Close", cinzel, 22, Color("2f8f56"))
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func(): Game.play("click"); show_help())
	v.add_child(b)

func _exit_tree() -> void:
	if helper:
		helper.free()

func _process(dt: float) -> void:
	t += dt
	doll.pose("win" if fmod(t, 9) > 7.4 else "idle")
	doll.apply(dt)
	queue_redraw()

func _draw() -> void:
	var n := smoothstep(0.3, 0.7, sin(t * 0.22 - 0.9))
	var k := maxf(size.x / 1280.0, size.y / 720.0) * 1.06
	var r := Rect2(size / 2 - Vector2(1280, 720) * k / 2 + Vector2(sin(t * 0.13) * 14, cos(t * 0.1) * 8), Vector2(1280, 720) * k)
	draw_texture_rect(day, r, false)
	draw_texture_rect(dusk, r, false, Color(1, 1, 1, n))
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x * 0.55, 0), Vector2(size.x * 0.42, size.y), Vector2(0, size.y)]), PackedColorArray([Color(0.02, 0.05, 0.16, 0.5), Color(0.02, 0.05, 0.16, 0), Color(0.02, 0.05, 0.16, 0), Color(0.02, 0.05, 0.16, 0.55)]))
	draw_string_outline(cinzel, Vector2(80, 140), "MIDNIGHT", HORIZONTAL_ALIGNMENT_LEFT, -1, 86, 16, Color("3a1c4a"))
	draw_string(cinzel, Vector2(80, 140), "MIDNIGHT", HORIZONTAL_ALIGNMENT_LEFT, -1, 86, Color("ffe7b0"))
	draw_string_outline(cinzel, Vector2(80, 216), "SOUVENIRS", HORIZONTAL_ALIGNMENT_LEFT, -1, 76, 16, Color("3a1c4a"))
	draw_string(cinzel, Vector2(80, 216), "SOUVENIRS", HORIZONTAL_ALIGNMENT_LEFT, -1, 76, Color("ffe7b0"))
	draw_string_outline(spectral, Vector2(84, 260), "Collect by Day. Survive by Night.", HORIZONTAL_ALIGNMENT_LEFT, -1, 27, 8, Color(0, 0, 0, 0.6))
	draw_string(spectral, Vector2(84, 260), "Collect by Day. Survive by Night.", HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Color.WHITE)
	if n > 0.5:
		for s in [-1, 1]:
			draw_circle(Vector2(size.x * 0.56 + s * 8, size.y * 0.74), 4.5 if fmod(t, 3.1) > 0.12 else 1.0, Color(1, 0.95, 0.6, n), true, -1, true)

func hands_() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios") or "hands" in OS.get_cmdline_user_args()
