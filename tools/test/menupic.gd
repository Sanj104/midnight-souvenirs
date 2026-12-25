extends SceneTree
func _initialize():
	for k in 2:
		RenderingServer.render_loop_enabled = false; await process_frame; var G = root.get_node("Game"); G.reset(); G.data.place = "maldives"; G.data.pic = 0; var P = G.place_data("maldives"); if k: P.stage = 1; P.found = ["shell", "coral", "net", "oar"]
		change_scene_to_file("res://scenes/place.tscn"); for j in 4: await process_frame
		var S = current_scene; S.quiet = true; S.hud.hide(); S.hero.hide(); while S.busy: await process_frame
		S.busy = true; S.pos = Vector3(60, 3, 268); S.day_clock = 260; S.tod = .14 if k == 0 else 1.0; S.tod_goal = S.tod; var c = Vector3(64.5, 4.6, 263); S.extra_cam = c; S.look_at_ = Vector3(48, 4.6, 330); S.paint_t = 0
		for j in 14: S.cam.position = c; await process_frame
		RenderingServer.render_loop_enabled = true; for j in 3: S.cam.position = c; await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("res://art2d/menu_%s.jpg" % ["day", "night"][k], .92)
	quit()
