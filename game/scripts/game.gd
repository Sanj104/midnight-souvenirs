extends Node
## Shared by every scene: saved progress, coins and gems, sounds, scene changes.
const MAIN_SAVE := "user://journey_main.json"
const TEST_SAVE := "user://journey_test.json"      # the test page has its own save, the real journey is never touched
var testing := false      # opened with ?test : every level is open
const OLD_SAVE := "user://journey.json"      # shared with the second version of the game: only read once

var data := {}
var light := 0      # 0 laptop, 1 phone or tablet, 2 a phone that ran out of graphics memory before
var sfx := {}
var music: AudioStreamPlayer
var fade: ColorRect

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a in ["light1", "light2"]:
			light = int(a.right(1))
		elif a == "test":
			testing = true
		elif a == "collect":
			add_child.call_deferred(load("res://scripts/tour.gd").new())
	if light > 0:
		get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	note("title")
	load("res://scripts/hero3d.gd").start_bones(light > 0)
	RenderingServer.global_shader_parameter_set("lamps_g", ImageTexture.create_from_image(Image.create(14, 2, false, Image.FORMAT_RGBAF)))
	AudioServer.add_bus()
	AudioServer.set_bus_name(AudioServer.bus_count - 1, "Music")
	reset()
	load_game()
	hush()
	for n in ["pickup", "jump", "win", "hurt", "pulse", "click", "rumble", "chime", "shutter", "roar", "slash", "thud", "thunder", "magic"]:
		var p := AudioStreamPlayer.new()
		p.stream = load("res://assets/%s.wav" % n)
		p.volume_db = -4
		add_child(p)
		sfx[n] = p
	music = AudioStreamPlayer.new()
	music.volume_db = -6
	music.bus = "Music"
	add_child(music)
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	fade = ColorRect.new()
	fade.color = Color(0.03, 0.03, 0.1, 0)
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(fade)

## Music on or off, remembered between games. Other sounds stay.
func hush() -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Music"), bool(data.no_music))

func switch_music() -> void:
	data.no_music = not bool(data.no_music)
	hush()
	save_game()

func music_word() -> String:
	return "Music: Off" if data.no_music else "Music: On"

func reset() -> void:
	var quiet: bool = data.get("no_music", false)
	data = {"started": false, "place": "maldives", "coins": 0, "gems": 0, "hero": "kai", "heroes": ["kai", "mira"], "name": "Kai",
		"up": {"heart": 0, "power": 0, "magic": 0, "magnet": 0}, "tickets": ["maldives"], "places": {}, "rewards": [], "relics": [], "relic": "", "stones": {"life": 0, "might": 0, "spirit": 0}, "met": [], "friends": [], "last": {}, "touch_seen": false, "where": "map", "people": 1, "turn": 1, "pic": -1, "pic_auto": 0, "no_music": quiet}

## Progress in one place: what was found, which trials are done, best stars.
func place_data(id: String) -> Dictionary:
	if not data.places.has(id):
		data.places[id] = {"found": [], "told": [], "gems": [], "trials": [], "stage": 0, "stars": 0, "cleared": false, "secret": false}
	return data.places[id]

func cleared(id: String) -> bool:
	return data.places.has(id) and data.places[id].cleared

## A new day in a place you already finished: souvenirs hide again, coins return.
func replay(id: String) -> void:
	var p := place_data(id)
	p.found = p.found.filter(func(f): return f == "secret")
	p.told = []
	p.trials = []
	p.erase("wishes")
	p.erase("fed")
	p.stage = 0
	if p.has("delve"):      # the monsters come back, but what you found inside stays yours
		p.delve.dead = []
		p.delve.open = []
		p.delve.got = p.delve.got.filter(func(q): return q in ["relic", "stone"])
	p.erase("now")

## Test page: open one level directly, with everything you need for it. 0 day, 1 night, 2 boss.
func jump_to(id: String, stage: int) -> void:
	var p := place_data(id)
	var L := preload("res://scripts/lore.gd")
	replay(id)
	p.stage = stage
	p.gems = []
	p.erase("hall")
	p.delve = {"open": [], "got": [], "dead": []}
	p.tries = 0
	data.relics.erase(id)
	if data.relic == id:
		data.relic = data.relics[-1] if data.relics.size() > 0 else ""
	if stage > 0:
		for f in JSON.parse_string(FileAccess.get_file_as_string("res://world/%s/place.json" % id)).finds:
			if int(f.slot) < 3 or f.id == L.WEAPONS[id][0]:
				p.found.append(f.id)
	if stage == 2:
		p.trials = [0, 1, 2]
		p.delve.got = ["relic"]
		data.relics.append(id)
		data.relic = id
	save_game()

## Is there an unfinished visit to step straight back into?
func waiting(id: String) -> bool:
	return data.places.has(id) and data.places[id].has("now")

func save_game() -> void:
	var f := FileAccess.open(TEST_SAVE if testing else MAIN_SAVE, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))

func load_game() -> void:
	var from := MAIN_SAVE if FileAccess.file_exists(MAIN_SAVE) else OLD_SAVE
	if testing:
		from = TEST_SAVE
	if not FileAccess.file_exists(from):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(from))
	if d is Dictionary:
		for k in d:
			if data.has(k):
				data[k] = tidy(d[k]) if not data[k] is int else int(d[k])

func play(n: String, pitch := 1.0) -> void:
	sfx[n].pitch_scale = pitch
	sfx[n].play()

## Changes the music with a soft crossfade.
func play_music(n: String) -> void:
	var s: AudioStreamOggVorbis = load("res://assets/%s.ogg" % n)
	s.loop = true
	if music.stream == s and music.playing:
		return
	if music.playing:
		var old := AudioStreamPlayer.new()
		old.stream = music.stream
		old.bus = "Music"
		old.volume_db = music.volume_db
		add_child(old)
		old.play(music.get_playback_position())
		var tw := create_tween()
		tw.tween_property(old, "volume_db", -60.0, 1.6)
		tw.tween_callback(old.queue_free)
	music.stream = s
	music.volume_db = -6
	music.play()

func fade_to(a: float, time := 0.5) -> void:
	var tw := create_tween()
	tw.tween_property(fade, "color:a", a, time)
	await tw.finished

func tidy(v):
	if v is float and v == floorf(v):
		return int(v)
	if v is Array:
		return v.map(tidy)
	if v is Dictionary:
		var o := {}
		for k in v:
			o[k] = tidy(v[k])
		return o
	return v

## Tells the web page where the player is, so that a crash can be traced.
func note(what: String) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.STAGE='%s'" % what)

func go(scene: String) -> void:
	note("opening " + (String(data.place) if scene == "place" else scene))
	await fade_to(1.0)
	music.volume_db = -6
	if scene == "place":
		var l := Label.new()
		l.text = "Flying to %s..." % String(data.place).capitalize() if data.place != "home" else "Going home..."
		l.add_theme_font_size_override("font_size", 30)
		fade.add_child(l)
		l.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		get_tree().create_timer(0.6).timeout.connect(l.queue_free)
		await get_tree().process_frame
		await get_tree().process_frame
	get_tree().change_scene_to_file("res://scenes/%s.tscn" % scene)
	await get_tree().process_frame
	await get_tree().process_frame
	fade_to(0.0, 0.8)
	note("in " + (String(data.place) if scene == "place" else scene))
