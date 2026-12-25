extends SceneTree
func _initialize():
	await process_frame; var G = root.get_node("Game")
	for q in [["maldives", [[-205, 66], [16, -96], [-196, 220], [0, 190]], [-90, -150]], ["mexico", [[-160, -54], [0, -95], [-172, 154], [60, -50]], [0, -136]]]:
		G.reset(); G.data.place = q[0]; change_scene_to_file("res://scenes/place.tscn"); for i in 8: await process_frame
		var S = current_scene; var to = Vector3(q[2][0], 0, q[2][1])
		for f in S.finds: if Vector2(f.p.x - to.x, f.p.z - to.z).length() < 1: to = f.p
		for a in q[1]:
			var p = Vector3(a[0], 0, a[1]); p.y = S.top(p + Vector3(0, 60, 0)); var r = Array(S.road(p, to)); print(q[0], " from ", a, " n ", r.size(), " end ", r.slice(-9), " every ", range(0, r.size(), 12).map(func(i): return r[i]))
	quit()
