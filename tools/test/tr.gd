extends SceneTree
func _initialize():
	await process_frame; var G = root.get_node("Game")
	for q in [["mexico", Vector3(60, 0, -50), Vector3(0, 0, -136)], ["maldives", Vector3(-119, 0, -249), Vector3(-90, 0, -150)]]:
		G.reset(); G.data.place = q[0]; change_scene_to_file("res://scenes/place.tscn"); for i in 8: await process_frame
		var S = current_scene; S.quiet = true; S.show_help = false; while S.busy: await process_frame
		if S.hud.asking: S.hud.chosen.emit(0)
		var p = q[1]; p.y = S.top(p + Vector3(0, 80, 0)); S.pos = p; var to = q[2]
		for f in S.finds: if Vector2(f.p.x - to.x, f.p.z - to.z).length() < 1: to = f.p
		var path = S.road(p, to); var i = 1; var n = 0
		while n < 2600 and i < path.size():
			var g = Vector3(path[i].x, 0, path[i].y); if Vector2(S.pos.x - g.x, S.pos.z - g.z).length() < 1.3: i += 1; continue
			var l = g - S.pos; l.y = 0; l = l.normalized(); S.cam_yaw = atan2(l.x, l.z); S.hud.stick = Vector2(0, -1); S.auto["sprint"] = S.stamina > 20; await process_frame; n += 1
			if n % 40 == 0: print(q[0][1], " ", S.pos.snapped(Vector3.ONE * .1), " goal ", g, " act ", S.act, " folk ", S.near_name if "near_name" in S else "")
		print("END ", S.pos, i, "/", path.size())
	quit()
