extends SceneTree
func _initialize():
	var G = root.get_node("Game"); G.reset(); G.data.shell=true
	change_scene_to_file("res://scenes/maldives.tscn")
	await process_frame
	await process_frame
	var g = current_scene
	for m in ["idle","hunt","nohero","noisland"]:
		if m=="hunt": g.begin_hunt()
		if m=="nohero": g.set_process(false)
		if m=="noisland": g.hud.set_process(false)
		var t := Time.get_ticks_msec()
		for i in 100: await process_frame
		printerr(m, " ms/frame ", (Time.get_ticks_msec()-t)/100.0)
	quit()
