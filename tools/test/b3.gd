extends SceneTree
func _initialize():
	change_scene_to_file("res://scenes/kraken.tscn")
	await process_frame
	await process_frame
	var g = current_scene
	g.night = 1; g.begin_fight(); g.pos.x = 500
	var saw := false; var t0 = g.t
	while g.t - t0 < 150:
		if g.stage == "scene": saw = true
		if saw and g.stage == "fight": break
		await process_frame
	printerr("defeated: ", saw, " restarted: ", g.stage, " hp ", g.hp, " after ", snappedf(g.t - t0, .1))
	change_scene_to_file("res://scenes/menu.tscn")
	await process_frame
	await process_frame
	quit()
