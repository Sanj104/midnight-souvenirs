extends SceneTree
# -- place tod "x,z,yaw,pitch,dist;..." outprefix [night]
var G
func _initialize():
	RenderingServer.render_loop_enabled = false; await process_frame
	G = root.get_node("Game"); G.reset()
	var a = OS.get_cmdline_user_args(); G.data.place = a[0]; var P = G.place_data(a[0])
	if a.size() > 5: G.data.hero = a[5]
	if a.size() > 4 and a[4] == "night": P.found = []; for f in JSON.parse_string(FileAccess.get_file_as_string("res://world/%s/place.json" % a[0])).finds: P.found.append(f.id)
	if a.size() > 4 and a[4] == "night": P.stage = 1; P.found.append("secret")
	var t0 = Time.get_ticks_msec()
	change_scene_to_file("res://scenes/place.tscn"); await process_frame; await process_frame
	var S = current_scene; S.quiet = true; print("load ms ", Time.get_ticks_msec() - t0)
	for k in 6: await process_frame
	var i = 0
	for q in a[2].split(";"):
		var v = q.split(","); S.pos = Vector3(float(v[0]), 0, float(v[1]))
		if v.size() > 5 and v[5] == "room": S.pos = Vector3(S.W0.secret.enter[0], 0, S.W0.secret.enter[1]); S.enter_room(); await create_timer(2.0).timeout; S.busy = false; S.pos = S.ROOM + Vector3(float(v[0]), 0, float(v[1]))
		S.pos.y = S.top(S.pos + Vector3(0, 4 if S.room != "" else S.hgt(S.pos.x, S.pos.z) + 3, 0)); S.vel = Vector3.ZERO
		S.cam_yaw = float(v[2]); S.cam_pitch = float(v[3]); S.cam_dist = float(v[4]); S.tod = float(a[1]); S.tod_goal = S.tod; S.day_clock = S.tod / .5 * 900; S.hero.heading = S.cam_yaw - PI / 2 + .5; S.hero.rotation.y = S.hero.heading
		S.orbit(1.0, true); S.hud.banner.t = 99; S.hud.line.t = 99
		for k in 9: await process_frame; S.hud.line.t = 99; S.hud.banner.t = 99
		RenderingServer.render_loop_enabled = true; await process_frame; S.hud.line.t = 99; await process_frame; S.hud.visible = not OS.has_environment("NOHUD"); S.hero.visible = S.hud.visible; await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("/home/claude/test/%s%d.jpg" % [a[3], i], .9); i += 1; RenderingServer.render_loop_enabled = false
	print("draws ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " tris ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)); quit()
