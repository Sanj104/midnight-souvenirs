extends SceneTree
func _initialize():
	await process_frame; change_scene_to_file("res://scenes/intro.tscn"); await process_frame; await process_frame; var S = current_scene; var i = 0
	for q in [.8, 1.9, 3.0, 4.6, 6.6, 7.9, 10.9, 14.0]:
		S.t = q; await process_frame; S.t = q; await process_frame; await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("/home/claude/test/i%d.jpg" % i, .88); i += 1
	quit()
