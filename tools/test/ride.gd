extends SceneTree
# rides every vehicle round the town and to far corners, checks charms, saving, getting off, night
func w(n): for k in n: await process_frame
func ok(c, s): print("ok   " if c else "BAD  ", s)
var S; var G
func go(to, limit) -> float:
	var path = S.road(S.pos, to); var i = 1; var n = 0; var last = S.pos; var stuck = 0; var jams = 0; var dist = 0.0
	while Vector2(S.pos.x - to.x, S.pos.z - to.z).length() > 3 and n < limit * 60:
		var g = Vector3(path[i].x, 0, path[i].y) if i < path.size() else to
		if Vector2(S.pos.x - g.x, S.pos.z - g.z).length() < 2.0 and i < path.size(): i += 1; continue
		var v = (g - S.pos); S.cam_yaw = atan2(v.x, v.z); S.hud.stick = Vector2(0, -1); var p0 = S.pos; await w(1); dist += p0.distance_to(S.pos); n += 1; stuck += 1
		if stuck > 80:
			if S.pos.distance_to(last) < 1: jams += 1; S.hud.tapped["jump"] = true; S.hud.stick = Vector2(randf_range(-1, 1), -1); await w(20); path = S.road(S.pos, to); i = 1
			last = S.pos; stuck = 0
	S.hud.stick = Vector2.ZERO; if n >= limit * 60 or jams > 2: print("   jams ", jams, " at ", S.pos, " to ", to, " n ", n)
	return dist / maxf(1, n / 60.0) if n < limit * 60 else 0.0
func open(p):
	G.data.place = p; change_scene_to_file("res://scenes/place.tscn"); await w(3); S = current_scene; S.quiet = true
	while S.busy: await w(1)
func _initialize():
	await process_frame; G = root.get_node("Game"); G.reset(); var L = load("res://scripts/lore.gd")
	for p in L.ORDER:
		G.reset(); await open(p); print(p, ": ", S.rides.map(func(r): return r.name), ", charms ", S.charms.size(), ", nearest ", S.charms.slice(0, 4).map(func(q): return int(q[2].distance_to(S.pos))))
		if p in ["egypt", "mexico", "brazil", "baghdad"]: ok(S.rides.is_empty(), "no vehicles here"); S.keys["ride"] = false; S.hud.tapped["ride"] = true; await w(3)
		else:
			ok(S.rides.size() == 2 and S.rides.all(func(r): return S.push(r.n.position, .3).distance_to(r.n.position) < .1 and S.road(S.pos, r.n.position).size() > 1), "2 vehicles, both can be reached")
			for r in S.rides:
				S.pos = r.n.position + Vector3(.9, 0, 0); S.pos.y = S.top(S.pos + Vector3(0, 1, 0)); await w(4)
				for tries in 8:
					if S.riding == r: break
					S.hud.tapped["ride"] = true; await w(6)
				if S.riding != r: ok(false, "cannot get on " + r.name + " " + str(r.n.position)); continue
				var sp = []; for e in [S.W0.finds[0].guide.at, S.W0.finds[3].at, S.W0.town[2]]: sp.append(snappedf(await go(Vector3(e[0], 0, e[1]), 70), .1))
				ok(sp.min() > 7, "%s rides at %s m a second" % [r.name, sp]); S.hud.tapped["ride"] = true; await w(4); ok(S.riding.is_empty() and S.hero.seat == 0, "gets off")
			S.pos = Vector3(S.W0.finds[1].at[0], 0, S.W0.finds[1].at[1]); S.pos.y = S.top(S.pos + Vector3(0, 60, 0)); await w(30); S.hud.tapped["ride"] = true; await w(3); print("   called to ", S.pos.snapped(Vector3.ONE), ": ", snappedf(S.mine.n.position.distance_to(S.pos), .1), " m away, ", S.hud.line.text if S.mine.n.position.distance_to(S.pos) > 12 else "")
		var miss = 0
		for q in S.charms:
			if S.road(Vector3(S.W0.start[0], 0, S.W0.start[1]), q[2]).size() < 2: miss += 1
		ok(miss == 0 and S.charms.size() > 8, "every charm can be reached")
	# charms
	G.reset(); await open("maldives"); await w(10); for k in 3:
		var c = S.charms[k]; S.pos = c[2]; await w(3); ok(S.has_gift(c[1]), "picked " + c[1])
	S.gifts = {"magnet": 6.0, "double": 6.0}; var coin = null
	for k in S.coin_grid: for q in S.coin_grid[k]: if absf(S.hgt(q[1].x, q[1].z) + .62 - q[1].y) < .5 and coin == null: coin = q
	S.pos = coin[1] + Vector3(9, 0, 0); S.pos.y = S.top(S.pos + Vector3(0, 2, 0)); S.vel = Vector3.ZERO; var c0 = G.data.coins; var t0 = S.taken.size(); await w(100); ok(G.data.coins - c0 >= 2 * (S.taken.size() - t0) - 4 and S.taken.size() > t0, "magnet + star: %d coins from %d" % [G.data.coins - c0, S.taken.size() - t0]); await w(330); ok(S.gifts.is_empty() and S.hud.gifts.is_empty(), "back to normal")
	S.gifts = {"swift": 5.0}; S.pos = Vector3(60, 5, 140); S.cam_yaw = 0; S.hud.stick = Vector2(0, -1); await w(40); var a = Vector2(S.vel.x, S.vel.z).length(); S.gifts = {}; await w(40); ok(a > 9 and Vector2(S.vel.x, S.vel.z).length() < 6.6, "swift %.1f, normal %.1f" % [a, Vector2(S.vel.x, S.vel.z).length()]); S.hud.stick = Vector2.ZERO
	# save while riding
	S.get_on(S.rides[1]); S.gifts = {"swift": 12.0}; await w(20); var p = S.pos; S.remember(); G.save_game(); G.reset(); G.load_game(); await open("maldives"); ok(S.riding == S.rides[1] and S.pos.distance_to(p) < 1.5 and S.has_gift("swift"), "saved on the scooter with the charm still running")
	# water, room, night, hurt, boss
	S.P.found = ["shell", "coral", "net", "oar"]; S.pos = Vector3(60, 0, 250); var z = 250.0; while S.hgt(60, z) > .3 and z < 440: z += 1
	S.pos = Vector3(60, S.hgt(60, z - 3) + .1, z - 3); S.cam_yaw = 0; S.hud.stick = Vector2(0, -1); await w(200); ok(S.riding.is_empty() and S.mine.n.position.y > -1.1, "leaves the bike at the shore, y %.1f" % S.mine.n.position.y); S.pos = Vector3(60, 5, 150); S.vel = Vector3.ZERO; await w(5); S.hud.stick = Vector2.ZERO
	S.enter_room(); while S.busy: await w(1)
	await w(3); ok(S.riding.is_empty() and S.rides[1].n.position.distance_to(S.pos) > 100, "left outside the secret room"); S.leave_room(false); while S.busy: await w(1)
	S.P.stage = 1; S.wake_night(); S.pos = Vector3(60, 0, 150); S.pos.y = S.hgt(60, 150); S.get_on(S.rides[0]); await w(10); ok(S.riding == S.rides[0], "rides at night too"); S.safe = 0; S.hurt(5, S.pos + Vector3(1, 0, 0)); await w(3); ok(S.riding.is_empty(), "a hit knocks you off"); await w(60)
	S.get_on(S.rides[0]); await w(5); S.hud.tapped["hit"] = true; await w(6); ok(S.riding.is_empty(), "jumps off to fight"); await w(60); S.get_on(S.rides[0]); for q in S.trials: q.done = true
	S.start_boss(); await w(5); ok(S.riding.is_empty(), "no riding in the boss fight"); quit()
