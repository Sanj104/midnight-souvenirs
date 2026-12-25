extends SceneTree
# place, target x y z, camera offset x y z
func _initialize():
	RenderingServer.render_loop_enabled = false; await process_frame
	var G = root.get_node("Game"); G.reset(); var a = OS.get_cmdline_user_args(); G.data.place = a[0]; G.data.pic = 0
	change_scene_to_file("res://scenes/place.tscn"); await process_frame; await process_frame
	var S = current_scene; S.quiet = true; S.hud.hide(); S.hero.hide()
	for k in 6: await process_frame
	var v = a[1].split(","); var T = Vector3(float(v[0]), float(v[1]), float(v[2])); var o = Vector3(float(v[3]), float(v[4]), float(v[5]))
	var c = T + o; c.y = maxf(c.y, S.hgt(c.x, c.z) + 1.7); S.pos = Vector3(c.x, 0, c.z) + (T - c) * Vector3(1, 0, 1) * .3; S.pos.y = S.hgt(S.pos.x, S.pos.z) + 1; S.busy = true
	S.day_clock = 180; S.tod = .1; S.tod_goal = .1; S.extra_cam = c; S.look_at_ = T
	for k in 8: S.cam.position = c; await process_frame
	RenderingServer.render_loop_enabled = true; S.cam.position = c; await process_frame; await process_frame; await RenderingServer.frame_post_draw
	var im = root.get_texture().get_image(); im = im.get_region(Rect2i(160, 90, 960, 540)); im.resize(640, 360, Image.INTERPOLATE_LANCZOS); im.save_jpg("res://art2d/photo_%s.jpg" % a[0], .92); quit()
