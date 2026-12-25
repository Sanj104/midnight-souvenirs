extends SceneTree
func _initialize():
	await process_frame; var G = root.get_node("Game"); G.reset(); G.data.place = "maldives"; change_scene_to_file("res://scenes/place.tscn"); for i in 8: await process_frame
	var S = current_scene; S.quiet = true; S.show_help = false; while S.busy: await process_frame
	if S.hud.asking: S.hud.chosen.emit(0)
	for st in [Vector3(-50, 0, -220), Vector3(-59, 0, -213)]:
		for to in [Vector3(-95, 0, -250), Vector3(-20, 0, -190), Vector3(-45, 0, -190)]:
			S.pos = st; S.pos.y = S.top(st + Vector3(0, 60, 0)); S.vel = Vector3.ZERO if "vel" in S else null; for i in 10: await process_frame
			for i in 900:
				var l = (to - S.pos); l.y = 0; if l.length() < 2: break
				l = l.normalized(); S.cam_yaw = atan2(l.x, l.z); S.hud.stick = Vector2(0, -1); if i % 40 == 0: S.hud.tapped["jump"] = true
				await process_frame
			print(st, " towards ", to, " got to ", S.pos)
	quit()
