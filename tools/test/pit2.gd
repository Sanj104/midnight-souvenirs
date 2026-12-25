extends SceneTree
func _initialize():
	await process_frame; var G = root.get_node("Game"); G.reset(); G.data.place = "mexico"; change_scene_to_file("res://scenes/place.tscn"); for i in 8: await process_frame
	var S = current_scene; S.quiet = true; S.show_help = false; while S.busy: await process_frame
	if S.hud.asking: S.hud.chosen.emit(0)
	for f in S.finds: print(f.id, f.p)
	for q in [[Vector3(0, 0, -100), Vector3(0, 0, -136)], [Vector3(-46+22, 0, -66), Vector3(-46, 0, -66)], [Vector3(-24, 0, -66), Vector3(-46, 0, -66)], [Vector3(-34, 0, -121), Vector3(0, 0, -121)], [Vector3(34, 0, -121), Vector3(0, 0, -121)], [Vector3(-34, 0, -112), Vector3(0, 0, -112)], [Vector3(34, 0, -112), Vector3(0, 0, -112)], [Vector3(-34, 0, -136), Vector3(0, 0, -136)], [Vector3(0, 0, -180), Vector3(0, 0, -136)]]:
		S.pos = q[0]; S.pos.y = 6.5; var tr = []
		for i in 700:
			var l = (q[1] - S.pos); l.y = 0; if l.length() < 1.0: break
			l = l.normalized(); S.cam_yaw = atan2(l.x, l.z); S.hud.stick = Vector2(0, -1); if i > 200 and i % 50 == 0: S.hud.tapped["jump"] = true
			await process_frame
			if i % 100 == 0: tr.append(S.pos.snapped(Vector3.ONE))
		print(q[0], " -> ", tr, " END ", S.pos)
	quit()
