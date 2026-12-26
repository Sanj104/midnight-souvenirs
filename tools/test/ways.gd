extends SceneTree
# -- place : walk every guide path between the important spots on paper; where does it run into something solid?
func _initialize():
	create_timer(80.0, true, false, true).timeout.connect(func(): print("WATCHDOG"); quit(3))
	await process_frame
	var a = OS.get_cmdline_user_args(); var G = root.get_node("Game"); G.reset(); G.data.place = a[0]
	change_scene_to_file("res://scenes/place.tscn"); await process_frame; await process_frame; var S = current_scene; S.quiet = true
	while not S.all_built: await process_frame
	var spots = [["start", S.on_land(S.W0.start[0], S.W0.start[1])], ["bed", Vector3(S.W0.bed[0], 0, S.W0.bed[1])], ["arena", Vector3(S.W0.arena[0], 0, S.W0.arena[1])]]
	for f in S.finds: spots.append([f.id, f.p])
	for f in S.guides: spots.append(["guide", f.p])
	for f in S.trials: spots.append(["trial", f.p])
	spots.append(["secret in", Vector3(S.W0.secret.enter[0], 0, S.W0.secret.enter[1])]); spots.append(["secret out", Vector3(S.W0.secret.exit[0], 0, S.W0.secret.exit[1])])
	if S.halls: spots.append(["big door", S.halls.door.p])
	var t1 = Time.get_ticks_usec(); S.fit_nav(); print("W ", a[0], " marking takes ", (Time.get_ticks_usec() - t1) / 1000, " ms")
	var hits = {}; var n = 0; var hurt = 0; var cut = {}
	for i in spots.size():
		for j in spots.size():
			if i == j: continue
			var p = S.road(spots[i][1], spots[j][1]); n += 1; var y = -99.0; var any = false
			if p.is_empty() or p[-1].distance_to(Vector2(spots[j][1].x, spots[j][1].z)) > 8: cut[spots[j][0]] = cut.get(spots[j][0], 0) + 1
			for k in range(1, p.size()):
				var L = p[k - 1].distance_to(p[k]); var m = int(ceil(L / 0.5))
				for q in m:
					var c = p[k - 1].lerp(p[k], q / float(m))
					y = S.top(Vector3(c.x, maxf(spots[i][1].y, S.hgt(c.x, c.y)) if y < -90 else maxf(y, S.hgt(c.x, c.y)), c.y))
					var v = Vector3(c.x, y, c.y); var w = S.push(v, .34)
					if Vector2(w.x - v.x, w.z - v.z).length() > .5: # deep inside something
						any = true; var key = Vector2i(roundi(c.x / 4) * 4, roundi(c.y / 4) * 4)
						if not hits.has(key): hits[key] = [0, spots[i][0], spots[j][0], snappedf(y, .1)]
						hits[key][0] += 1
			hurt += int(any)
	print("W ", a[0], ": ", n, " paths, ", hurt, " run into something, ", hits.size(), " spots; not reached: ", cut)
	var ks = hits.keys(); ks.sort_custom(func(x, z): return hits[x][0] > hits[z][0])
	for k in ks.slice(0, 7): print("W    ", a[0], " ", k, " ", hits[k])
	quit()
