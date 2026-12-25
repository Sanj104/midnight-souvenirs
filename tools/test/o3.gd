extends SceneTree
# A robot plays the open island with the player's own controls.
var g
var G
var T0 := 0.0
var skill := 1.0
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
			if e.n and not e.dead and e.mode == "wind" and e.p.distance_to(g.pos) < 3.4 and e.t > (0.40 if not e.big else 0.56): threat = true
		if threat and skill > 0 and fmod(absf(f.home.x * 3.7 + floor(g.t / 1.7) * 0.377), 1.0) < skill: g.hero.heading = atan2(-(f.p.z - g.pos.z), f.p.x - g.pos.x); g.auto["block"] = true
		elif g.hp < 45 and g.cools[1] <= 0 and g.energy > 33: g.hud.tapped["s1"] = true
		elif g.cools[0] <= 0 and g.energy > 60 and bd < 6: g.hud.tapped["s0"] = true
		elif bd > 1.9: g.auto["fwd"] = true
		elif g.stamina > 14 and n % 9 == 0: g.hud.tapped["hit"] = true
		await process_frame
	g.auto = {}; return false
func _initialize():
	seed(9)
	G = root.get_node("Game"); await process_frame; G.reset()
	change_scene_to_file("res://scenes/open.tscn")
	await process_frame
	await process_frame
	g = current_scene
	while g.busy: await process_frame
	g.tod = 1.0; g.tod_goal = 1.0; g.is_night = true
	for q in g.state: g.state[q] = 2
	for sk in [1.0, 0.55, 0.0]:
		skill = sk; var wins := 0; var time := 0.0; var hpl := 0.0; var guard_wins := 0
		for r in 8:
			for f in g.foes: f.dead = false; f.hp = f.max; f.p = f.home; f.mode = "idle"; f.seen = false; f.stun = 0.0; f.t = 0.0
			for j in 4: await process_frame
			g.pos = Vector3(-130, 0, 4); g.pos.y = 12; g.hp = 100; g.energy = 60; g.stamina = 100; g.cools = [0.0, 0.0, 0.0]
			for j in 30: await process_frame
			var t0: float = g.t
			var ok = await fight(90)
			if ok: wins += 1; hpl += g.hp; time += g.t - t0
			while g.busy: await process_frame
		printerr("blocks ", int(sk * 100), "% of attacks: wins ", wins, " / 8 seal fights, average health left ", int(hpl / maxf(1, wins)), ", average seconds ", int(time / maxf(1, wins)))
	quit()
