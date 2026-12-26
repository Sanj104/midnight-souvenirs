extends Node
## Only for the build (page opened with #collect on this computer): looks at every place by day and by night, so that the
## page can write down all the small programs the graphics card needs. See tools/v2/programs.py.
func _ready() -> void:
	await get_tree().create_timer(2.0).timeout
	var t0 := Time.get_ticks_msec()
	for night in [false, true]:
		for id in ["maldives", "norway", "brazil", "egypt", "baghdad", "florence", "mexico", "japan", "london", "home"]:
			Game.reset()
			Game.data.place = id
			Game.data.pic = 0
			var P: Dictionary = Game.place_data(id)
			if night:
				for f in JSON.parse_string(FileAccess.get_file_as_string("res://world/%s/place.json" % id)).finds:
					P.found.append(f.id)
				P.found.append("secret")
				P.stage = 1
			note("0")
			await Game.go("place")
			var S := get_tree().current_scene
			while not S.all_built or S.busy:
				await get_tree().process_frame
			for pic in [0, 1, 3]:
				note(str(pic))
				Game.data.pic = pic
				S.set_quality()
				await S.warm(0.0, 1.0)
				for i in 12:
					await get_tree().process_frame
			if S.halls:                    # step into the great building as well
				S.pos = S.halls.door.p
				await S.halls.enter()
				for pic in [3, 1, 0]:
					note(str(pic))
					Game.data.pic = pic
					S.set_quality()
					for q in S.halls.rooms:
						S.pos = S.halls.AT + Vector3((q.x0 + q.x1) / 2, q.hi + 0.3, (q.z0 + q.z1) / 2)
						for i in 4:
							await get_tree().process_frame
				S.halls.leave()
				while S.busy:
					await get_tree().process_frame
			if night:
				note("0")
				Game.data.pic = 0
				S.set_quality()
				S.pos = S.on_land(S.W0.arena[0], S.W0.arena[1])
				S.start_boss()
				for i in 90:
					await get_tree().process_frame
			print("TOUR ", id, " ", "night" if night else "day", " ", (Time.get_ticks_msec() - t0) / 1000, " s")
	for page in ["map", "menu"]:
		await Game.go(page)
		await get_tree().create_timer(2.0).timeout
	print("TOUR done")
	note("done")

func note(what: String) -> void:
	JavaScriptBridge.eval("window.TAG='%s'" % what)
