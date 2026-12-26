extends SceneTree
# -- place : how long do path searches take, and are all town spots connected?
func _initialize():
	create_timer(50.0, true, false, true).timeout.connect(func(): print("WATCHDOG"); quit(3))
	await process_frame
	var a = OS.get_cmdline_user_args(); var G = root.get_node("Game"); G.reset(); G.data.place = a[0]
	change_scene_to_file("res://scenes/place.tscn"); await process_frame; await process_frame; var S = current_scene; S.quiet = true
	while not S.all_built: await process_frame
	var T = S.W0.town; var worst = 0.0; var fails = 0; var n = 0; var sum = 0.0; var bad = {}; var st = Time.get_ticks_msec()
	for i in T.size():
		for j in range(i + 1, T.size()):
			if Vector2(T[i][0], T[i][1]).distance_to(Vector2(T[j][0], T[j][1])) > 60 or Time.get_ticks_msec() - st > 15000: continue
			var t0 = Time.get_ticks_usec(); var p = S.road(Vector3(T[i][0], 0, T[i][1]), Vector3(T[j][0], 0, T[j][1])); var ms = (Time.get_ticks_usec() - t0) / 1000.0
			n += 1; sum += ms; worst = maxf(worst, ms)
			if p.is_empty() or p[-1].distance_to(Vector2(T[j][0], T[j][1])) > 6: fails += 1; bad[i] = bad.get(i, 0) + 1; bad[j] = bad.get(j, 0) + 1
	print("R ", a[0], " pairs ", n, " avg ", snapped(sum / maxi(1, n), .01), " ms worst ", snapped(worst, .1), " ms  no way: ", fails, "  ", bad)
	var P0 = S.on_land(S.W0.start[0], S.W0.start[1]); var out = []
	for q in [["bed", S.W0.bed], ["arena", S.W0.arena]] + S.finds.map(func(f): return [f.id, [f.p.x, f.p.z]]) + S.guides.map(func(f): return ["guide", [f.p.x, f.p.z]]) + S.trials.map(func(f): return ["trial", [f.p.x, f.p.z]]):
		var t0 = Time.get_ticks_usec(); var p = S.road(P0, Vector3(q[1][0], 0, q[1][1])); var ms = (Time.get_ticks_usec() - t0) / 1000.0
		out.append("%s %.0fms %s" % [q[0], ms, "ok" if p.size() > 0 and p[-1].distance_to(Vector2(q[1][0], q[1][1])) < 8 else "NO(%.0f)" % (p[-1].distance_to(Vector2(q[1][0], q[1][1])) if p.size() > 0 else -1.0)])
	print("R   from start: ", ", ".join(out)); quit()
