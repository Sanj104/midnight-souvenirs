extends SceneTree
# A robot plays the open island with the player's own controls.
var g
var G
var T0 := 0.0
func head(p: Vector3):
	g.cam_yaw = atan2(p.x - g.pos.x, p.z - g.pos.z)
func go(p: Vector3, r := 1.6, lim := 90.0, sprint := true) -> bool:
	var s: float = g.t; var stuck := 0.0; var last: Vector3 = g.pos; var side := 0.0
	while Vector2(p.x - g.pos.x, p.z - g.pos.z).length() > r:
		if g.t - s > lim: g.auto = {}; return false
		head(p); g.cam_yaw += side
		g.auto = {"fwd": true, "sprint": sprint and (g.stamina > 25 or g.auto.get("sprint", false)) and g.stamina > 4}
		if g.pos.distance_to(last) < 0.02: stuck += 1.0
		else: stuck = maxf(0, stuck - 0.2); side = move_toward(side, 0, 0.03)
		if stuck > 12: g.hud.tapped["jump"] = true; side = 1.3 if randf() < .5 else -1.3; stuck = 0
		last = g.pos
		await process_frame
		if g.busy and g.hp <= 0: g.auto = {}; return false
	g.auto = {}; return true
func path(n, rev := false):
	var a = g.W0.paths[n].duplicate()
	if rev: a.reverse()
	return a
func follow(n, rev := false, lim := 40.0) -> bool:
	for q in path(n, rev):
		if not await go(Vector3(q[0], 0, q[1]), 2.4, lim): return false
	return true
func use():
	g.hud.tapped["use"] = true
	for i in 3: await process_frame
	while g.busy: await process_frame
func fight(limit := 120.0) -> bool:
	var s: float = g.t; var n := 0
	while g.t - s < limit:
		if g.hp <= 0 or g.busy: g.auto = {}; return false
		var f = null; var bd := 30.0
		for e in g.foes:
			if not e.dead and e.n and e.p.distance_to(g.pos) < bd: bd = e.p.distance_to(g.pos); f = e
		if f == null: g.auto = {}; return true
		n += 1
		head(f.p); g.auto = {}
		var threat := false
		for e in g.foes:
			if e.n and not e.dead and e.mode == "wind" and e.p.distance_to(g.pos) < 3.4 and e.t > (0.4 if not e.big else 0.56): threat = true
		if threat: g.hero.heading = atan2(-(f.p.z - g.pos.z), f.p.x - g.pos.x); g.auto["block"] = true
		elif g.hp < 45 and g.cools[1] <= 0 and g.energy > 33: g.hud.tapped["s1"] = true
		elif g.cools[0] <= 0 and g.energy > 60 and bd < 6: g.hud.tapped["s0"] = true
		elif bd > 1.9: g.auto["fwd"] = true
		elif g.stamina > 14 and n % 9 == 0: g.hud.tapped["hit"] = true
		await process_frame
	g.auto = {}; return false
func _initialize():
	seed(3)
	G = root.get_node("Game"); await process_frame; G.reset()
	change_scene_to_file("res://scenes/open.tscn")
	await process_frame
	await process_frame
	g = current_scene; root.get_node("Game").set_process(true)
	while g.busy: await process_frame
	var m0 := Time.get_ticks_usec(); for i in 60: await process_frame
	printerr("ms per frame (game code only) ", (Time.get_ticks_usec() - m0) / 60000.0)
	printerr("to Lila ", await go(Vector3(64, 0, 130), 1.8)); await use()
	printerr("task ", g.task, " rings ", g.rings.size())
	await go(Vector3(60, 0, 150), 5); await go(Vector3(60, 0, 200), 3)
	while g.task == "cook":
		if not await go(g.rings[g.ring_i].position, 1.5, 30): break
		await process_frame
		await process_frame
	printerr("race won: ", g.state.cook == 2, " time left ", snappedf(g.race_t, .1))
	if g.state.cook != 2: g.stop_task(); g.state.cook = 2
	while g.busy: await process_frame
	await go(Vector3(-40, 0, 150), 4); await go(Vector3(80, 0, 150), 4); printerr("to Maren ", await go(Vector3(100, 0, 148), 1.6)); await use(); printerr("task ", g.task)
	var t1: float = g.t
	await go(Vector3(-20, 0, 150), 4); await go(Vector3(-36, 0, 124), 4)
	var cl = await follow("mount"); await go(Vector3(-90, 0, -148.4), 1.0, 20)
	for i in 6: await process_frame
	printerr("mountain path climbed: ", cl, " height ", snappedf(g.pos.y, .1), " in ", snappedf(g.t - t1, 1), "s  got coral: ", g.state.shop == 2)
	while g.busy: await process_frame
	g.stop_task(); g.pos = Vector3(60, 9, 300); g.pos.y = g.top(g.pos)
	printerr("to Tam ", await go(Vector3(60, 0, 329), 1.2)); await use(); printerr("task ", g.task)
	g.pos = Vector3(-172, 3, 66)
	for f in g.floats.duplicate(): printerr('  float ', await go(f.position, 1.2, 60), ' ', g.ring_i)
	for i in 4: await process_frame
	printerr("floats done: ", g.state.fish == 2, " clock ", snappedf(g.tod, .01))
	while g.busy: await process_frame
	g.pos = Vector3(60, 5, 122); await go(Vector3(60, 0, 114), 1.6); await use()
	printerr("night: ", g.is_night, " foes ", g.foes.size())
	for k in 3:
		var s = g.seals[k]; var tries := 0
		while not s.broken and tries < 14:
			tries += 1
			while g.busy: await process_frame
			g.pos = s.p + Vector3(0, 1, 13); g.pos.y = g.top(g.pos + Vector3(0, 30, 0)); g.hp = maxf(g.hp, 1)
			g.checkpoint = g.pos
			var ok = await fight()
			if not ok: continue
			await go(s.p + Vector3(0, 0, 2.2), 0.9, 12); await fight(40)
			g.auto = {"use": true}
			for i in 260:
				await process_frame
				if s.broken: break
			g.auto = {}
		printerr(s.name, " broken ", s.broken, " tries ", tries, " deaths so far ", g.fallen, " energy ", int(g.energy))
	while g.busy: await process_frame
	g.pos = Vector3(262, 4, 206); g.checkpoint = g.pos
	var tries2 := 0
	while tries2 < 12:
		tries2 += 1
		while g.busy: await process_frame
		if await go(Vector3(376, 0, 226), 4, 60) and await go(Vector3(389, 0, 226), 3, 20): break
		await fight(60)
	printerr("crossed bridge at ", g.pos, " tries ", tries2)
	g.hud.tapped["use"] = true
	var n := 0
	while current_scene == g and n < 600: n += 1; await process_frame
	for i in 20: await process_frame
	printerr("next: ", current_scene.name if current_scene else "none")
	quit()
