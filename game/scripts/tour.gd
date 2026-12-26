extends Node
## Only for building the web page (opened with #collect on the build computer): visits every place, so that the page can
## write down all the small programs the graphics card needs and prepare them early for the player.
func _ready() -> void:
	await get_tree().create_timer(3.0).timeout
	var t0 := Time.get_ticks_msec()
	for id in ["maldives", "norway", "brazil", "egypt", "baghdad", "florence", "mexico", "japan", "london", "home"]:
		for night in [false, true]:
			Game.reset()
			Game.data.place = id
			Game.data.pic = 0
			var P: Dictionary = Game.place_data(id)
			if night:
				P.stage = 1
				for f in JSON.parse_string(FileAccess.get_file_as_string("res://world/%s/place.json" % id)).finds:
					P.found.append(f.id)
			note("0")
			await Game.go("place")
			var S := get_tree().current_scene
			S.quiet = true
			S.show_help = false
			while S.busy:
				await get_tree().process_frame
			for pic in [0, 1, 3]:
				await look_round(S, pic)
			if not night:
				if S.halls:
					await S.halls.enter()
					for pic in [0, 1, 3]:
						await look_round(S, pic, 2)
					S.halls.inside = false
				S.delve.enter()
				while S.busy:
					await get_tree().process_frame
				for pic in [0, 1, 3]:
					await look_round(S, pic, 2)
			else:
				note("0")
				Game.data.pic = 0
				S.set_quality()
				S.start_boss()
				for i in 40:
					S.hp = 999.0
					await get_tree().process_frame
			print("TOUR ", id, " ", "night" if night else "day", " ", (Time.get_ticks_msec() - t0) / 1000, " s")
	print("TOUR done")

func look_round(S, pic: int, n := 4) -> void:
	note(str(pic))
	Game.data.pic = pic
	S.set_quality()
	for i in n:
		S.cam_yaw += TAU / n
		S.hp = 999.0
		S.orbit(1.0, true)
		await get_tree().process_frame
		await get_tree().process_frame

func note(what: String) -> void:
	JavaScriptBridge.eval("window.TAG='%s'" % what)
