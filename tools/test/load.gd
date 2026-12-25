extends SceneTree
func _initialize():
	await process_frame
	var G = root.get_node("Game"); G.reset(); G.data.place = OS.get_cmdline_user_args()[0]
	change_scene_to_file("res://scenes/place.tscn"); await process_frame; await process_frame; quit()
