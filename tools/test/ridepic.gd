extends SceneTree
var i = 0
func snap():
	RenderingServer.render_loop_enabled = true; await process_frame; await process_frame; await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("/home/claude/test/r%d.jpg" % i, .9); i += 1; RenderingServer.render_loop_enabled = false
func _initialize():
	RenderingServer.render_loop_enabled = false; await process_frame; var G = root.get_node("Game")
	for pl in ["maldives", "norway"]:
		G.reset(); G.data.pic = 0; G.data.place = pl; G.data.hero = "mira"; change_scene_to_file("res://scenes/place.tscn"); await process_frame; await process_frame; var S = current_scene
		while S.busy: await process_frame
		S.hud.line.t = 99; S.hud.banner.t = 99
		for r in S.rides: print(pl, " ", r.kind, " ", r.n.position, " from start ", r.n.position.distance_to(S.pos))
		print("charms ", S.charms.map(func(q): return [q[1], int(q[2].distance_to(S.pos))]))
		if pl == "norway": break
		for k in 3:
			var c = S.charms[k]; S.pos = c[2] + Vector3(2.6, 0, 0); S.pos.y = S.top(S.pos + Vector3(0, 2, 0)); S.cam_yaw = PI / 2 - .5; S.cam_dist = 4.0; for j in 9: await process_frame
			S.hud.line.t = 99; await snap() if k == 0 else null
		S.gifts = {"swift": 14.2, "magnet": 21.0, "double": 4.1}
		for r in S.rides:
			S.pos = Vector3(60, 0, 150); S.pos.y = S.top(S.pos + Vector3(0, 2, 0)); S.get_on(r); S.cam_yaw = 0; S.hud.stick = Vector2(0, -1)
			for k in 26: await process_frame
			S.cam_yaw = 1.75; S.cam_dist = 1.6; S.cam_pitch = .12; S.hud.stick = Vector2(.98, .18); S.orbit(1, true); for k in 5: await process_frame
			S.hud.hide(); await snap(); S.hud.show(); S.hud.stick = Vector2.ZERO; S.cam_dist = 5.2; for k in 40: await process_frame
			S.get_off()
	quit()
