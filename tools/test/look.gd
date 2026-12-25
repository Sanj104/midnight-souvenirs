extends SceneTree
# -- place outprefix "x,z,yaw,pitch,dist;..." [night]
var i = 0; var px
func snap():
	RenderingServer.render_loop_enabled = true; for k in 3: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("/home/claude/test/%s%d.jpg" % [px, i], .9); i += 1; RenderingServer.render_loop_enabled = false
func _initialize():
	RenderingServer.render_loop_enabled = false; await process_frame; var a = OS.get_cmdline_user_args(); var G = root.get_node("Game"); G.reset(); G.data.pic = 0; G.data.place = a[0]; px = a[1]
	change_scene_to_file("res://scenes/place.tscn"); await process_frame; await process_frame; var S = current_scene; S.quiet = true
	while S.busy: await process_frame
	if a.size() > 3: for f in S.finds: S.P.found.append(f.id)
	if a.size() > 3: S.P.stage = 1; S.wake_night()
	for q in a[2].split(";"):
		if q == "house":
			var d = S.doors[mini(4, S.doors.size() - 1)]; S.pos = d.p; S.enter_house(d); while S.busy: await process_frame
			for k in 20: await process_frame
			await snap(); S.leave_house(); while S.busy: await process_frame
			continue
		if q == "map": S.hud.big_map = true; for k in 4: await process_frame
		elif q == "help": S.open_help(); for k in 6: await process_frame
		elif q.begins_with("guide"): var g = S.guides.filter(func(x): return x.g.type != "stone")[int(q.right(1))]; S.pos = g.p + Vector3(2.0, 0, 1.6); S.pos.y = S.top(S.pos + Vector3(0, 1, 0)); S.cam_yaw = atan2(-2.0, -1.6); S.orbit(1, true); for k in 30: await process_frame
		elif q.begins_with("foe"): var f = S.foes[int(q.right(1))]; S.pos = f.p + Vector3(4.0, 0, 2.6); S.pos.y = S.top(S.pos + Vector3(0, 2, 0)); S.cam_yaw = atan2(-4.0, -2.6); S.orbit(1, true); for k in 12: await process_frame
		elif q.begins_with("find"): var f = S.finds[int(q.right(1))]; S.pos = f.p + Vector3(5, 0, 4); S.pos.y = S.top(S.pos + Vector3(0, 3, 0)); S.cam_yaw = atan2(-5, -4); S.orbit(1, true); for k in 40: await process_frame
		else:
			var v = q.split(","); S.pos = Vector3(float(v[0]), 0, float(v[1])); S.pos.y = S.top(Vector3(S.pos.x, S.hgt(S.pos.x, S.pos.z) + 3, S.pos.z)); S.cam_yaw = float(v[2]); S.cam_pitch = float(v[3]); S.hero.heading = S.cam_yaw - PI / 2 + .6; S.orbit(1, true); for k in 14: await process_frame
		S.hud.banner.t = 99; S.hud.line.t = 99 if not q.begins_with("guide") else S.hud.line.t
		await snap(); S.hud.big_map = false
		if q == "help": S.hud.chosen.emit(0); await process_frame
	quit()
