extends Node
## Shared by every scene: saved progress, coins and gems, sounds, scene changes.
const SAVE_PATH := "user://journey.json"

var data := {}
var sfx := {}
var music: AudioStreamPlayer
var fade: ColorRect
var fingers := false          # someone touched the screen: show the big round buttons

func _ready() -> void:
	get_tree().quit_on_go_back = false
	if "collect" in OS.get_cmdline_user_args():
		add_child(load("res://scripts/tour.gd").new())
	if OS.has_feature("web"):
		Engine.max_fps = 0          # the browser sets the pace; a second clock would only burn the free time of every frame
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

## The Back button of a phone: a pause inside a place, one page back elsewhere, and out from the title page.
func _notification(what: int) -> void:
	if what != NOTIFICATION_WM_GO_BACK_REQUEST:
		return
	var s := get_tree().current_scene
	if s and s.has_method("go_back"):
		s.go_back()
	elif s and s.name.to_lower() != "menu":
		go("menu")
	else:
		get_tree().quit()

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		fingers = true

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
		"up": {"heart": 0, "power": 0, "magic": 0, "magnet": 0}, "tickets": ["maldives"], "places": {}, "rewards": [], "friends": [], "last": {}, "touch_seen": false, "where": "map", "pic": -1, "pic_auto": 1 if OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios") else 0, "people": 1, "turn": 1, "no_music": quiet}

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
	p.stage = 0
	p.erase("now")

## Is there an unfinished visit to step straight back into?
func waiting(id: String) -> bool:
	return data.places.has(id) and data.places[id].has("now")

func save_game() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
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

const Flight := preload("res://scripts/flight.gd")
var flight: Control
## How far the next place is built, 0 to 1.
func progress(k: float) -> void:
	if flight:
		flight.goal = maxf(flight.goal, k)

func go(scene: String) -> void:
	await fade_to(1.0)
	music.volume_db = -6
	if scene == "place":
		flight = Flight.new()
		fade.add_child(flight)
		flight.begin(data.place)
		await get_tree().process_frame
		await get_tree().process_frame
	get_tree().change_scene_to_file("res://scenes/%s.tscn" % scene)
	await get_tree().process_frame
	await get_tree().process_frame
	var s := get_tree().current_scene
	if scene == "place" and s and not s.all_built:
		await s.ready_to_show
	if flight:
		flight.queue_free()
		flight = null
	fade_to(0.0, 0.8)
