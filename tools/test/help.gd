extends SceneTree
func _initialize():
	await process_frame; var G = root.get_node("Game"); G.reset(); change_scene_to_file("res://scenes/menu.tscn"); for i in 10: await process_frame
	current_scene.show_help(); for i in 14: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("/tmp/help.jpg", .9); quit()
