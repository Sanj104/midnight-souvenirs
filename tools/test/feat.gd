extends SceneTree
# -- place : checks the new abilities one by one (run with --fixed-fps 30 --headless)
var S; var G; var bad := 0
func ok(name, yes, more = ""): 
	if not yes: bad += 1
	print("T ", "ok   " if yes else "FAIL ", name, "  ", more)
func wait(k): for i in k: await process_frame
var clock := Time.get_ticks_msec()
func lap(n): print("  lap ", n, " ", Time.get_ticks_msec() - clock, " ms"); clock = Time.get_ticks_msec()
func put(x, z, y = 0.0):
	S.pos = Vector3(x, 0, z); S.pos.y = S.stand(Vector3(x, S.hgt(x, z) + 1.5, z)) + y; S.vel = Vector3.ZERO; S.act = ""; S.stamina = 100.0; S.hp = 100.0
func _initialize():
	create_timer(7000.0, true, false, true).timeout.connect(func(): print("WATCHDOG"); quit(3))
	await process_frame
	var a = OS.get_cmdline_user_args(); G = root.get_node("Game"); G.reset(); G.data.place = a[0]; G.data.pic = 0
	change_scene_to_file("res://scenes/place.tscn"); await wait(2); S = current_scene; S.quiet = true
	while S.busy or not S.all_built: await process_frame
	S.show_help = false; await wait(20)
	var P0 = S.on_land(S.W0.start[0], S.W0.start[1])
	lap("jumping")
	# --- jumping
	put(P0.x, P0.z); await wait(10); var y0 = S.pos.y; var top1 = 0.0
	S.hud.tapped["jump"] = true
	for i in 40: await process_frame; top1 = maxf(top1, S.pos.y - y0)
	var top2 = 0.0; S.hud.tapped["jump"] = true
	for i in 60:
		if i == 11: S.hud.tapped["jump"] = true
		await process_frame; top2 = maxf(top2, S.pos.y - y0)
	ok("jump", top1 > 1.0 and top1 < 2.2, "%.2f m" % top1); ok("double jump is higher", top2 > top1 + .6 and top2 < 4.2, "%.2f m" % top2)
	lap("gliding")
	# --- gliding
	put(P0.x, P0.z, 30.0); S.on_ground = false; S.auto["jump"] = true; var hp0 = S.hp; await wait(45); var vy = S.vel.y; var open = S.canopy != null and S.canopy.visible
	ok("parasol opens and slows the fall", open and vy > -2.6 and vy < -1.2, "%.2f m/s" % vy); S.auto.erase("jump"); await wait(4); ok("letting go drops faster", S.vel.y < vy - .5, "%.2f" % S.vel.y)
	put(P0.x, P0.z); await wait(20); ok("parasol closes", not S.canopy.visible)
	lap("climbing")
	# --- climbing low things
	var done = 0; var tried = 0; var seen = {}
	for key in S.boxes:
		for s in S.boxes[key]:
			if seen.has(s[1]): continue
			seen[s[1]] = true
			var c = s[1]; var fy = S.hgt(c.x, c.y)
			if S.top(Vector3(c.x, s[6] + 1.2, c.y)) > s[6] + .1 or S.ledge_at(Vector3(c.x, 0, c.y)) > s[6] + .1: continue
			if s[0] != "box" or absf(c.x) > 400 or tried >= 6 or s[6] - fy < .5 or s[6] - fy > 1.4 or s[2] < .3 or s[3] < .3 or fy < .5: continue
			var from = c + Vector2(0, s[3] + 1.6).rotated(-s[4]); var f3 = Vector3(from.x, S.hgt(from.x, from.y), from.y)
			if S.push(f3, .34).distance_to(f3) > .02: continue
			tried += 1; put(from.x, from.y); S.cam_yaw = atan2(c.x - from.x, c.y - from.y); await wait(3); S.hud.stick = Vector2(0, -1); await wait(4); S.hud.tapped["jump"] = true
			var peak = -99.0
			for i in 34: await process_frame; peak = maxf(peak, S.pos.y)
			var over = (Vector2(S.pos.x, S.pos.z) - c).dot(from - c) < 0      # crossed it
			S.hud.stick = Vector2.ZERO; put(c.x, c.y); S.pos.y = s[6] + 1.2; S.on_ground = false; await wait(30); var stood = absf(S.pos.y - s[6]) < .1
			done += int(over and stood); if not (over and stood): print("  low thing ", s, " floor ", fy, " crossed ", over, " stood ", stood, " at ", S.pos, " peak ", peak)
	ok("climbs on low things", tried == 0 or done >= tried * .6, "%d of %d" % [done, tried])
	lap("guide lig")
	# --- guide light to the next goal, followed blindly
	put(P0.x, P0.z); await wait(5); var n = S.guide.next(); ok("there is a next goal", not n.is_empty(), str(n.get("name", "")))
	S.guide.start(n); await wait(8); ok("arrows are drawn", S.guide.trail.multimesh.visible_instance_count > 0, str(S.guide.trail.multimesh.visible_instance_count)); ok("the pillar of light stands", S.guide.beam.visible)
	var d0 = P0.distance_to(n.p); var steps = 0
	while S.guide.on and steps < 2600:
		var tr = S.guide.path; var here = Vector2(S.pos.x, S.pos.z); var bi = 0; var bd = 1e9
		for i in tr.size(): if tr[i].distance_squared_to(here) < bd: bd = tr[i].distance_squared_to(here); bi = i
		var to = tr[mini(bi + 2, tr.size() - 1)] if tr.size() > 0 else here
		S.cam_yaw = atan2(to.x - here.x, to.y - here.y); S.hud.stick = Vector2(0, -1); S.auto["sprint"] = true; S.stamina = 100.0; if S.hud.asking: S.hud.chosen.emit(0)
		await process_frame; steps += 1
	S.hud.stick = Vector2.ZERO; S.auto.erase("sprint"); ok("following the arrows arrives", not S.guide.on, "%.0f m in %.0f s, %.1f m left" % [d0, steps / 30.0, S.pos.distance_to(n.p)])
	lap("the menu")
	# --- the menu, home, carried back
	S.hud.robot = [1]; await S.guide.open(); await wait(4); ok("menu: way home", S.guide.on and S.guide.goal.name == S.W0.bed[2], str(S.guide.goal.get("name", ""))); S.guide.stop()
	await S.guide.carry(); await wait(4); ok("carried back to the town", S.pos.distance_to(P0) < 4 and not S.busy, "%.1f m" % S.pos.distance_to(P0))
	# --- a tap on the map
	S.show_map(true); await wait(2); S.hud.map_tap = S.overlay.size / 2 + Vector2(0, 22) + Vector2(20, 30); await wait(5); ok("map tap starts the light", S.guide.on and not S.hud.big_map, str(S.guide.goal.get("p", ""))); S.guide.stop()
	# --- out of a hole
	await wait(60); S.pos.y -= 9; await wait(3); ok("pulled out of a hole", S.pos.y > S.hgt(S.pos.x, S.pos.z) - 1.0)
	lap("zoom")
	# --- zoom
	S.quiet = false; S.hud.zoom = .7; await wait(40); var far = S.cam_dist; S.hud.zoom = -2.0; await wait(60); ok("zoom", far > 7 and S.cam_dist < 2.0, "%.1f and %.1f m" % [far, S.cam_dist]); S.hud.zoom = .9; S.quiet = true
	lap("people")
	# --- people
	var line = []; var most = true
	for lv in 4:
		G.data.pic = lv; S.set_quality()
		for pe in 3:
			G.data.people = pe; S.choose_t = 0; S.cam_yaw += PI; await wait(30); S.cam_yaw += PI; await wait(30)
			var c = S.folk.filter(func(f): return f.n != null).size(); line.append(c); most = most and c <= S.CROWD[lv][pe] + 3
	ok("people stay within the limit", most, str(line)); G.data.pic = 0; G.data.people = 1; S.set_quality(); var close = 0; var checks = 0
	for i in 30:
		await wait(20); var L = S.folk.filter(func(f): return f.n != null and f.walk)
		for x in L.size(): for y in range(x + 1, L.size()): checks += 1; close += int(Vector2(L[x].at[0], L[x].at[1]).distance_to(Vector2(L[y].at[0], L[y].at[1])) < .45)
	ok("walkers do not stand inside each other", close < checks * .01 + 3, "%d of %d looks" % [close, checks])
	print("T DONE ", a[0], " failures: ", bad); quit(1 if bad else 0)
