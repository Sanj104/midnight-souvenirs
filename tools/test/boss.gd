extends SceneTree
# -- place out : one picture of foes at night, one of the boss
func _initialize():
	RenderingServer.render_loop_enabled = false
	await process_frame
	var G = root.get_node("Game"); G.reset(); var a = OS.get_cmdline_user_args(); G.data.place = a[0]; var P = G.place_data(a[0]); P.stage = 2; P.trials = [0, 1, 2]; P.found = ["secret"]
	for f in JSON.parse_string(FileAccess.get_file_as_string("res://world/%s/place.json" % a[0])).finds: P.found.append(f.id)
	change_scene_to_file("res://scenes/place.tscn"); await process_frame; await process_frame; var S = current_scene; S.quiet = true
	while S.busy: await process_frame
	var A = S.W0.arena; S.pos = Vector3(A[0], S.hgt(A[0], A[1]), A[1]); S.foes.clear()
	var i = 0
	for k in ["mob", "fast", "fly", "big"]:
		var c = Vector3(sin(0.0), 0, cos(0.0)); var f = S.make_foe(k, S.pos + Vector3((i - 1.5) * 2.3, 0, 5.5 + (1.5 if k == "big" else 0.0))); f.stun = 0; f.cd = 99; f.seen = true; S.foes.append(f); i += 1
	S.cam_yaw = 0; S.cam_pitch = .12; S.cam_dist = 4.6; S.hero.heading = -PI / 2; S.orbit(1.0, true)
	for k in 10: await process_frame; for f in S.foes: f.cd = 99; f.p = f.home; S.hud.banner.t = 99; S.hud.line.t = 99; S.hp = 100
	for f in S.foes: if f.n: f.n.heading = PI / 2; f.n.rotation.y = PI / 2 - .3
	RenderingServer.render_loop_enabled = true; await process_frame; await process_frame; await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("/home/claude/test/%s0.jpg" % a[1], .9)
	RenderingServer.render_loop_enabled = false; S.foes.clear(); for c in S.get_children(): if c is Node3D and c != S.hero and c.has_method("pose"): c.queue_free()
	S.start_boss(); while S.busy: await process_frame
	S.boss.wishes = 99
	for k in 14: await process_frame; S.hp = 100; if S.hud.asking: S.hud.shut(S.hud.get_node("sheet").get_child(0))
	S.pos = S.keep_in(S.boss.home + (S.boss.home - S.boss.position).normalized() * 4); S.pos.y = S.top(S.pos + Vector3(0, 2, 0)); S.cam_yaw = atan2(S.boss.position.x - S.pos.x, S.boss.position.z - S.pos.z); S.cam_pitch = .02; S.hud.robot = ["real"]
	S.boss.act = "slam"; S.boss.did = false; S.boss.t = 0; S.orbit(1.0, true)
	for k in 12: await process_frame; S.hp = 100; S.hud.banner.t = 99
	RenderingServer.render_loop_enabled = true; await process_frame; await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("/home/claude/test/%s1.jpg" % a[1], .9); quit()
