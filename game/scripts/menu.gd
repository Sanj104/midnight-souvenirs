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
var help: PanelContainer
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
	vp.msaa_3d = Viewport.MSAA_4X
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
	c.position = Vector3(0, 0.98, 4.9)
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
	help = PanelContainer.new()
	help.add_theme_stylebox_override("panel", Hud.paper(24))
	add_child(help)
	help.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	help.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	help.grow_vertical = Control.GROW_DIRECTION_BOTH
	help.offset_right = -36
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 7)
	help.add_child(v)
	var ink := Color("3b2a1e")
	for q in [["By day", Color("c2701a"), "Talk to people, read old stones and explore. They tell you where souvenirs and weapons hide. Collect coins and gems, grab glowing charms, and look for a bike to ride. Found 3 souvenirs? Go to bed."], ["By night", Color("5a3fb0"), "Finish 3 trials, then face the boss. One of your souvenirs breaks its armour. Your diary (Tab) remembers every clue."]]:
		v.add_child(Hud.note(q[0], cinzel, 25, q[1], 700))
		v.add_child(Hud.note(q[2], spectral, 20, ink, 700))
	v.add_child(Hud.note("Keys", cinzel, 25, Color("2f7d46"), 700))
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 6)
	v.add_child(g)
	for q in [["W A S D", "Move"], ["Mouse", "Look around"], ["Space", "Jump"], ["E", "Talk, take, use"], ["Tab", "Diary"], ["M", "Map"], ["Esc", "Pause and save"], ["Left click", "Hit"], ["Right click", "Block"], ["C or Ctrl" if not OS.has_feature("web") else "C", "Roll"], ["1  2  3", "Souvenir magic"], ["F", "Eat a snack"], ["Q", "Change weapon"], ["V", "Call your bike"], ["Shift", "Run"]]:
		var k := PanelContainer.new()
		var sb := Hud.paper(4, Color("2b4f78"), Color("88b4dc"))
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(9)
		sb.shadow_size = 0
		k.add_theme_stylebox_override("panel", sb)
		k.add_child(Hud.note(q[0], cinzel, 16, Color.WHITE, 116, true))
		g.add_child(k)
		g.add_child(Hud.note(q[1], spectral, 19, ink, 198))
	v.add_child(Hud.note("On a phone: left thumb moves, right thumb looks, buttons do the rest.", spectral, 18, Color("7a5a3a"), 700))

func _exit_tree() -> void:
	if helper:
		helper.free()

func _process(dt: float) -> void:
	t += dt
	doll.visible = help == null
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
