extends SceneTree
# usage: -s shot.gd -- scene time1,time2 prefix
func _initialize():
	var a := OS.get_cmdline_user_args()
	change_scene_to_file("res://scenes/%s.tscn" % a[0])
	await process_frame
	await process_frame
	for s in a[1].split(","):
		current_scene.set("t", float(s))
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("/home/claude/test/%s_%s.jpg" % [a[2], s])
	quit()
