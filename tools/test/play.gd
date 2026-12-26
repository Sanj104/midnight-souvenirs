extends SceneTree
# a robot that plays one whole place: -- place [skill]
var S; var G; var T := 0.0; var deaths := 0; var log_t := 0.0; var id; var why := ""
func step(n := 1):
	for k in n: await process_frame; T += 1 / 60.0
func press(k): S.hud.tapped[k] = true
func hungry(): if S.hp < S.max_hp() * .42 and S.snacks > 0 and S.act == "": press("snack")
func clear_keys(): S.auto.clear(); S.hud.stick = Vector2.ZERO
func fail(s): print("FAIL ", id, ": ", s, "  at ", S.pos if S else "", " t=", int(T)); quit(1)
func steer(to: Vector3) -> void:
	var v = to - S.pos; v.y = 0; var l = v.normalized(); S.cam_yaw = atan2(l.x, l.z); S.hud.stick = Vector2(0, -1)
var stuck := 0.0; var lastp := Vector3.ZERO
func walk(to: Vector3, near := 1.6, limit := 240.0, fight := true) -> bool:
	# climb the volcano on foot
	var hill = id == "maldives" and Vector2(to.x + 90, to.z + 150).length() < 6
	if hill and not S.riding.is_empty(): press("ride"); await step(6)
	if not hill and S.rides.size() > 0 and S.room == "" and not S.boss_on and S.riding.is_empty() and S.pos.distance_to(to) > 40 and not S.busy and not (S.is_night and S.danger > .1):
		if S.mine.is_empty(): S.mine = S.rides[0]
		for k in 3:
			if S.riding.is_empty(): press("ride"); await step(4)
		if not S.riding.is_empty(): rode += 1
	var t0 = T; var path = S.road(S.pos, to) if S.room == "" else PackedVector2Array([Vector2(to.x, to.z)]); var i = 1 if path.size() > 1 else 0; stuck = 0; lastp = S.pos; var room0 = S.room; var falls = S.fallen
	while Vector2(S.pos.x - to.x, S.pos.z - to.z).length() > near:
		if T - t0 > limit: why = "too slow"; clear_keys(); return false
		if S.room != room0: clear_keys(); return true
		if S.busy: await step(); continue
		if S.fallen != falls: falls = S.fallen; path = S.road(S.pos, to); i = 1
		if fight and S.is_night and S.danger > .1 and near_foe(9): await combat(); path = S.road(S.pos, to); i = 1; stuck = 0; lastp = S.pos; continue
		var g = Vector3(path[i].x, 0, path[i].y) if i < path.size() else to
		if Vector2(S.pos.x - g.x, S.pos.z - g.z).length() < 1.3 and i < path.size(): i += 1; continue
		steer(g); S.auto["sprint"] = S.stamina > 20
		await step(); stuck += 1 / 60.0
		if OS.has_environment('TRACE') and id == 'mexico' and T > 415 and int(T * 60) % 30 == 0: print('T ', snappedf(T, .1), S.pos.snapped(Vector3.ONE * .1), g, to.snapped(Vector3.ONE), S.riding.is_empty(), S.act)
		if stuck > 1.2:
			if S.pos.distance_to(lastp) < 1.0:
				press("jump"); S.hud.stick = Vector2(randf_range(-1, 1), -1); await step(25); path = S.road(S.pos, to); i = 1
				jams += 1; print("   bump at ", S.pos.snapped(Vector3.ONE), " heading for ", to.snapped(Vector3.ONE)) if jams < 25 else null
			lastp = S.pos; stuck = 0
	clear_keys(); return true
var rode := 0; var jams := 0; var hurtsum := 0; var hp0 := 100.0
func _process(_d):
	if S and S.is_night and not S.boss_on and is_instance_valid(S):
		if S.hp < hp0 - 1: hurtsum += int(hp0 - S.hp)
		hp0 = S.hp
	return false
func near_foe(r):
	var b = null; for f in S.foes: 
		if not f.dead and f.n and f.seen and f.p.distance_to(S.pos) < r and absf(f.p.y - S.pos.y) < 2.5: r = f.p.distance_to(S.pos); b = f
	return b
var skill := 0.6; var plan := {}
func react(threat: Dictionary, key) -> bool: # decide once per attack
	if plan.get("k") != str(key): plan = {"k": str(key), "go": randf() < skill}
	return plan.go
func combat() -> void:
	var t0 = T; var falls = S.fallen
	while S.is_night and T - t0 < 60 and S.fallen == falls and not S.busy:
		var f = near_foe(12); if f == null: break
		S.auto.erase("block"); S.hud.stick = Vector2.ZERO; hungry()
		var danger_f = null
		for o in S.foes:
			if o.n and not o.dead and o.mode in ["wind", "hit"] and o.p.distance_to(S.pos) < 6: danger_f = o
		var mk = mark_here()
		if mk: await dodge(mk); continue
		if danger_f and react(danger_f, [danger_f.home, danger_f.combo]):
			S.hero.heading = atan2(-(danger_f.p.z - S.pos.z), danger_f.p.x - S.pos.x); S.auto["block"] = danger_f.mode == "hit" or danger_f.t > danger_f.S.wind - .12
		else:
			var d = f.p.distance_to(S.pos); steer(f.p); if d < 1.9: S.hud.stick = Vector2.ZERO
			if d < 2.6 and S.stamina > 15 and int(T * 60) % 9 == 0: press("hit")
			for i in 3:
				if S.cools[i] <= 0 and S.energy > 60 and d < 8 and randf() < .02: press("s%d" % i)
		await step()
	S.auto.erase("block"); clear_keys()
func mark_here():
	for m in S.marks:
		if m.t >= 0 and (m.dmg > 0 or m.kind == "line"):
			var l = S.pos - m.p; l.y = 0
			if m.kind == "line": var u = l.dot(m.dir); if u > -1 and u < m.len + 1 and (l - m.dir * u).length() < m.r + .4: return m
			elif l.length() < m.r + .3: return m
	return null
func dodge(m):
	if plan.get("k") != str([m.p, m.T]): plan = {"k": str([m.p, m.T]), "go": randf() < skill}
	if not plan.go: await step(); return
	var l = S.pos - m.p; l.y = 0; var out = l if m.kind != "line" else l - m.dir * l.dot(m.dir)
	if out.length() < .1: out = Vector3(randf() - .5, 0, randf() - .5)
	if m.kind == "line" and out.length() < .3: out = m.dir.cross(Vector3.UP)
	steer(S.pos + out.normalized() * 3); if S.stamina > 22 and S.act == "" and m.T - m.t < .45: press("roll")
	await step()
func boss_fight() -> bool:
	var t0 = T; var falls = S.fallen
	while T - t0 < 420:
		if S.fallen != falls: return false
		if not S.boss_on or S.boss == null: return true
		if S.busy: await step(); if S.P.cleared: return true; continue
		if S.leaving: return true
		var b = S.boss; S.auto.erase("block"); S.hud.stick = Vector2.ZERO; hungry()
		var mk = mark_here(); if mk: await dodge(mk); continue
		var shot = null
		for s in S.shots: if not s.mine and s.n.position.distance_to(S.pos) < 3.2: shot = s
		if shot and react({}, shot.n.get_instance_id()): S.hero.heading = atan2(-(shot.n.position.z - S.pos.z), shot.n.position.x - S.pos.x); S.auto["block"] = shot.n.position.distance_to(S.pos) < 2.6; await step(); continue
		for w in b.waves: if absf(Vector2(S.pos.x - w[0].position.x, S.pos.z - w[0].position.z).length() - w[1]) < 1.7 and react({}, w[0].get_instance_id()): press("jump")
		var f = near_foe(4.5)
		if f and b.bare <= 0: await one_foe(f); continue
		var need = b.B.needs[b.phase]; var d = b.near(S.pos)
		if b.bare <= 0 and need >= 0 and S.cools[need] <= 0 and S.energy > S.Lore.POWERS[id][need].cost and d < 14 and b.act != "roar": press("s%d" % need)
		var target = b.position
		if b.B.rig == "kraken": target = b.home + (b.position - b.home) * .8
		if d > 1.2: steer(target); S.auto["sprint"] = b.bare > 0 and S.stamina > 40
		if d < 1.5 + S.arm.reach and S.stamina > 12 and int(T * 60) % 9 == 0: press("hit")
		if b.B.get("stare", false) and b.bare <= 0: S.cam_yaw += PI if int(T) % 4 < 3 else 0.0; S.hud.stick = Vector2.ZERO
		await step()
	why = "boss took too long"; return false
func one_foe(f):
	var d = f.p.distance_to(S.pos); steer(f.p); if d < 1.9: S.hud.stick = Vector2.ZERO
	if f.mode in ["wind", "hit"] and react(f, [f.home, f.combo]): S.auto["block"] = f.mode == "hit" or f.t > f.S.wind - .12
	elif d < 2.6 and S.stamina > 12 and int(T * 60) % 9 == 0: press("hit")
	await step()
func use_until(c: Callable, limit := 40.0) -> bool:
	var t0 = T
	while not c.call():
		if T - t0 > limit: return false
		if not S.busy: press("use")
		await step(6)
		if S.is_night and near_foe(5) and not S.busy: await combat()
	return true
func _initialize():
	await process_frame
	seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 11); var a = OS.get_cmdline_user_args(); id = a[0]; if a.size() > 1: skill = float(a[1])
	G = root.get_node("Game"); G.reset(); G.data.place = id; var idx = load("res://scripts/lore.gd").ORDER.find(id)
	for u in G.data.up: G.data.up[u] = mini(4, idx / 3)
	var only = a[2] if a.size() > 2 else ""
	if only != "" and only != "day":
		var P = G.place_data(id); P.stage = 2 if only in ["boss", "avg"] else 1; P.found = ["secret"] if only != "avg" else []; P.secret = true
		for f in JSON.parse_string(FileAccess.get_file_as_string("res://world/%s/place.json" % id)).finds: P.found.append(f.id)
		if only in ["boss", "avg"]: P.trials = [0, 1, 2]
	change_scene_to_file("res://scenes/place.tscn"); await process_frame; await process_frame; S = current_scene; S.quiet = true; Engine.time_scale = 1.0
	while not S.all_built: await process_frame
	while S.busy: await step()
	var c0 = G.data.coins
	# ---- day
	if only == "" or only == "day":
		if not await whole_day(c0): return
	if only == "day": print("PASS ", id, " day, minutes ", snapped(T / 60, .1), ", jams ", jams, ", bodies ", S.folk.filter(func(f): return f.n != null).size()); quit(); return
	var n0 = T
	# ---- trials
	for q in S.trials:
		var tries = 0
		while not q.done and tries < 14:
			tries += 1
			match q.kind:
				"seal":
					await walk(q.p, 2.4, 160); if S.busy: await step(); continue
					if near_foe(14): await combat()
					S.auto["use"] = true; var t0 = T
					while not q.done and T - t0 < 6 and not S.busy: await step(); if near_foe(5): break
					S.auto.erase("use")
				"fires":
					for b in q.bits:
						if b.lit: continue
						await walk(b.p, 2.0, 160); S.auto["use"] = true; var t0 = T
						while not b.lit and T - t0 < 4 and not S.busy: await step(); if near_foe(4): break
						S.auto.erase("use"); if near_foe(8): await combat()
				"collect":
					for b in q.bits: if not b.lit: await walk(b.p, 1.4, 200)
					if q.got >= q.bits.size(): await walk(q.p, 2.6, 200); await use_until(func(): return q.done, 8)
				"order":
					await walk(q.p, 1.0, 160); var t0 = T
					while not q.done and T - t0 < 90:
						if near_foe(9): await combat()
						if S.busy: await step(); break
						if q.seq.is_empty() or q.play < (3 + q.round) * .7: 
							if Vector2(S.pos.x - q.p.x, S.pos.z - q.p.z).length() > .8: steer(q.p)
							else: S.hud.stick = Vector2.ZERO
							await step(); continue
						var b = q.bits[q.seq[q.step]]; if Vector2(S.pos.x - b.p.x, S.pos.z - b.p.z).length() > .5 and not b.on: steer(b.p)
						else: steer(q.p)
						await step()
					clear_keys()
			await step(3)
		if not q.done: return fail("trial %s (%s) not finished, deaths %d" % [q.name, q.kind, S.fallen])
		print("  trial ok: ", q.name, "  t=", int(T - n0), " deaths ", S.fallen)
	var d1 = S.fallen; while S.busy: await step()
	var A = Vector3(S.W0.arena[0], 0, S.W0.arena[1]); if not await walk(A, S.W0.arena[2] * .4, 240): return fail("arena " + why)
	var won = false; var tries = 0
	if id == "baghdad": S.hud.robot = ["show me the real one", "turn him to glass", "trap him in the gem", "real", "glass", "gem", "real", "glass", "gem", "real", "glass", "gem"]
	while not won and tries < 12:
		tries += 1; while S.busy: await step()
		if S.P.cleared: won = true; break
		await walk(A, S.W0.arena[2] * .4, 200)
		if not await use_until(func(): return S.boss_on, 20): return fail("boss does not come")
		if id == "baghdad": S.hud.robot = ["show me the real one", "turn him to glass", "trap him in the gem"]
		var b0 = T; won = await boss_fight(); print("  boss try ", tries, ": ", "won" if won else "lost " + why, " in ", int(T - b0), " s, boss had ", int(S.boss.hp) if S.boss else 0); S.auto.clear()
	var t9 = T; while not S.P.cleared and T - t9 < 60: await step()
	if not won or not S.P.cleared: return fail("boss not beaten")
	print("PASS ", id, "  hurt by monsters ", hurtsum, "  total ", int(T / 60), " min, night deaths ", d1, ", boss tries ", tries, ", stars ", S.P.stars, ", coins ", G.data.coins, ", gems ", G.data.gems, ", jams ", jams, ", rides ", rode); quit()

func whole_day(c0) -> bool:
	for q in S.guides:
		var g = q.g; if not await walk(q.p, 2.2): return bad("guide %s of %s: %s" % [g.type, q.f.id, why])
		if g.type == "riddle": S.hud.robot = [int(g.ans)]
		if not await use_until(func(): return q.f.told or not S.errand.is_empty()): return bad("guide will not talk: " + q.f.id)
		while S.busy: await step()
		if not S.errand.is_empty():
			if S.errand.has("to"):
				var f = S.errand.to; if not await walk(Vector3(f.at[0], 0, f.at[1]), 1.9): return bad("parcel friend %s %s" % [f.name, why])
				if not await use_until(func(): return S.errand.got == 1): return bad("parcel not taken by " + f.name)
			else:
				for s in g.spots: if not await walk(Vector3(s[0], 0, s[1]), 1.0): return bad("errand spot %s %s" % [s, why])
			while S.busy: await step()
			if S.errand.got < S.errand.need: return bad("errand count %d" % S.errand.got)
			if not await walk(q.p, 2.2): return bad("back to guide")
			if not await use_until(func(): return q.f.told): return bad("errand not accepted")
			while S.busy: await step()
		if g.type != "stone":
			var t0 = T; S.follow = true
			while S.follow and T - t0 < 240: await step()
			var dd = S.pos.distance_to(q.f.p); print("  ", g.type, " ", g.who, ": walked together ", int(T - t0), " s, now ", int(dd), " m from ", q.f.name); if dd > 16: return bad("escort did not arrive, %d m left" % dd)
			if not await walk(q.f.p, 1.7 if not (id == "mexico" and q.f.id == "treasure") else 2.5): return bad("find %s %s" % [q.f.id, why])
			if not await use_until(func(): return S.have(q.f.id), 12): return bad("cannot take " + q.f.id)
		while S.busy: await step()
	print("clues heard, t=", int(T), " coins ", G.data.coins - c0, " gems ", G.data.gems)
	for f in S.finds:
		if S.have(f.id): continue
		if not await walk(f.p, 1.7 if not (id == "mexico" and f.id == "treasure") else 2.5): return bad("find %s %s" % [f.id, why])
		if not await use_until(func(): return S.have(f.id), 12): return bad("cannot take %s (y %.1f vs %.1f)" % [f.id, f.p.y, S.pos.y])
		while S.busy: await step()
	print("everything found, t=", int(T), " coins ", G.data.coins - c0, " jams ", jams)
	var into = 0
	for d in S.doors.slice(0, 40):
		if into >= 3 or S.pos.distance_to(d.p) > 160: continue
		if not await walk(d.p, 1.2, 60): return bad("house door %s %s" % [d.kind, d.p])
		if not await use_until(func(): return S.room == "house", 8): return bad("door will not open " + d.kind)
		while S.busy: await step()
		if not await walk(S.home_at + Vector3(0.2, 0, -0.4), .7, 12): return bad("inside " + d.kind)
		if not await walk(S.home_at + Vector3(0, 0, 3.0), .5, 12): return bad("to the door inside " + d.kind)
		if not await use_until(func(): return S.room == "", 8): return bad("cannot leave " + d.kind)
		while S.busy: await step()
		into += 1
	print("houses entered ", into, " of ", S.doors.size())
	var e = S.W0.secret
	if S.halls: # look into the great building (its rooms have a robot of their own: halls.gd)
		if not await walk(S.halls.door.p, 1.4): return bad("big door " + why)
		if not await use_until(func(): return S.room == "hall", 12): return bad("the big door will not open")
		while S.busy: await step()
		await step(60)
	if S.secret_in_hall(): # Egypt: the hidden room lies behind the king's room
		S.halls.H.open = true; var star = S.halls.spots.filter(func(q): return q.tip.begins_with("step into the painted"))[0]; S.pos = star.p + Vector3(0, .1, 0); await step(6)
	else:
		if S.halls:
			S.halls.leave(); await step(4)
			while S.busy: await step()
		if not await walk(Vector3(e.enter[0], 0, e.enter[1]), 1.5): return bad("secret door " + why)
	if not await use_until(func(): return not S.room in ["", "hall"], 12): return bad("secret door will not open")
	while S.busy: await step()
	if not await walk(S.room_chest.p, 2.0, 30): return bad("secret chest " + why)
	if not await use_until(func(): return S.have("secret"), 12): return bad("secret weapon")
	var R = S.Lore.ROOMS[id]; if not await walk(S.ROOM + Vector3(R.exit[0], 0, R.exit[1]), 1.5, 30): return bad("room exit " + why)
	if not await use_until(func(): return S.room == "", 12): return bad("cannot leave the room")
	while S.busy: await step()
	print("secret done, weapon ", S.weapon, ", came out ", S.pos.distance_to(Vector3(e.exit[0], S.pos.y, e.exit[1])) < 3)
	if not await walk(Vector3(S.W0.bed[0], 0, S.W0.bed[1]), 2.6): return bad("bed " + why)
	if not await use_until(func(): return S.is_night, 60): return bad("cannot sleep")
	while S.busy: await step()
	print("night, t=", int(T))
	return true
func bad(x) -> bool:
	fail(x); return false
