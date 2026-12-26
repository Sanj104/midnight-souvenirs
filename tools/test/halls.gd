extends SceneTree
# -- place : a robot walks from the town to the big door, through every room, solves the riddle (first the wrong way), takes everything, leaves, comes back
var S; var G; var id; var T := 0.0; var bad := []; var grid := {}; var bumps := 0; var A
func step(n := 1):
	for k in n: await process_frame; T += 1 / 60.0
func say(s): print("H ", id, ": ", s)
func wrong(s): bad.append(s); print("H WRONG ", id, ": ", s, "  at ", (S.pos - A).snapped(Vector3.ONE * .1) if S.room == "hall" else S.pos.snapped(Vector3.ONE))
func free_(): 
	while S.busy: await step()
func load_place():
	change_scene_to_file("res://scenes/place.tscn"); await process_frame; await process_frame; S = current_scene; S.quiet = true
	while not S.all_built: await process_frame
	await free_()
func steer(g: Vector3): var v = g - S.pos; S.cam_yaw = atan2(v.x, v.z); S.hud.stick = Vector2(0, -1)
func flat(a, b) -> float: return Vector2(a.x - b.x, a.z - b.z).length()
func follow(path: Array, to: Vector3, near: float, limit := 60.0) -> bool:
	var i = 0; var t0 = T; var last = S.pos; var st = 0.0; var room = S.room
	while flat(S.pos, to) > near:
		if T - t0 > limit: S.hud.stick = Vector2.ZERO; return false
		if S.busy: await step(); continue
		if S.room != room: return true
		var g = path[i] if i < path.size() else to
		if flat(S.pos, g) < .35 and i < path.size(): i += 1; continue
		steer(g); await step(); st += 1 / 60.0
		if st > 1.0:
			if S.pos.distance_to(last) < .5: bumps += 1; S.hud.tapped["jump"] = true; S.hud.stick = Vector2(randf_range(-1, 1), -1); await step(18); if bumps < 12: say("bump at %s on the way to %s" % [(S.pos - A).snapped(Vector3.ONE * .1), (to - A).snapped(Vector3.ONE * .1)])
			last = S.pos; st = 0
	S.hud.stick = Vector2.ZERO; return true
# which half metres can be stood on
const C := .5
func chart():
	grid = {}
	for r in S.halls.rooms: patch(r.x0, r.z0, r.x1, r.z1)
	for q in S.halls.holes: var w = q.w / 2; if q.ax: patch(q.c.x - 1, q.c.z - w, q.c.x + 1, q.c.z + w) 
	for q in S.halls.holes: var w = q.w / 2; if not q.ax: patch(q.c.x - w, q.c.z - 1, q.c.x + w, q.c.z + 1)
func patch(x0, z0, x1, z1):
	for i in range(ceili(x0 / C), floori(x1 / C) + 1):
		for j in range(ceili(z0 / C), floori(z1 / C) + 1):
			var k = Vector2i(i, j); if grid.has(k): continue
			var y = S.halls.ground(i * C, j * C); var p = A + Vector3(i * C, y, j * C); p.y = S.top(p + Vector3(0, 1.2, 0))
			if flat(S.push(p + Vector3(0, .05, 0), .36), p) < .03: grid[k] = p.y
func way(to: Vector3, near: float) -> Array:   # shortest way on foot; empty: none
	var a = Vector2i(roundi((S.pos.x - A.x) / C), roundi((S.pos.z - A.z) / C)); var best = 9.0; var s = a
	for i in range(-3, 4):
		for j in range(-3, 4):
			var k = a + Vector2i(i, j)
			if grid.has(k) and Vector2(i, j).length() < best and absf(grid[k] - S.pos.y) < .7: best = Vector2(i, j).length(); s = k
	var from = {s: s}; var q = [s]; var h = 0; var goal = null
	while h < q.size():
		var k = q[h]; h += 1; var p = A + Vector3(k.x * C, 0, k.y * C)
		if flat(p, to) < near: goal = k; break
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]:
			var n = k + d
			if from.has(n) or not grid.has(n) or grid[n] - grid[k] > .62 or (d.x != 0 and d.y != 0 and not (grid.has(k + Vector2i(d.x, 0)) and grid.has(k + Vector2i(0, d.y)))): continue
			from[n] = k; q.append(n)
	if goal == null: return []
	var l = []; while goal != s: l.push_front(A + Vector3(goal.x * C, grid[goal], goal.y * C)); goal = from[goal]
	l.push_front(A + Vector3(s.x * C, grid[s], s.y * C)); return l
func go(to: Vector3, near: float, what: String) -> bool:
	var w = way(to, near * .8)
	if w.is_empty(): wrong("no way to %s %s" % [what, (to - A).snapped(Vector3.ONE * .1)]); return false
	if not await follow(w, to, near): wrong("did not arrive at %s %s" % [what, (to - A).snapped(Vector3.ONE * .1)]); return false
	return true
func picture():   # the walking map in letters: # wall, . floor, o reachable
	var a = Vector2i(roundi((S.pos.x - A.x) / C), roundi((S.pos.z - A.z) / C)); var x0 = 99; var x1 = -99; var z0 = 99; var z1 = -99
	for k in grid: x0 = mini(x0, k.x); x1 = maxi(x1, k.x); z0 = mini(z0, k.y); z1 = maxi(z1, k.y)
	for j in range(z0, z1 + 1):
		var t = "%5.1f " % (j * C); for i in range(x0, x1 + 1): t += "@" if Vector2i(i, j) == a else ("%d" % roundi((grid[Vector2i(i, j)] - A.y)) if grid.has(Vector2i(i, j)) else "#")
		print("H ", t)
func use(n := 1):
	for k in n: S.hud.tapped["use"] = true; await step(3)
func coins_here(can_all: bool):
	for q in S.halls.coins.duplicate():
		if not is_instance_valid(q[0]): continue
		var at = q[0].position
		if way(at, .64).is_empty():
			if can_all: wrong("coin %d cannot be reached %s" % [q[1], (at - A).snapped(Vector3.ONE * .1)])
			continue
		await go(at, .8, "coin %d" % q[1]); await step(4)
		if is_instance_valid(q[0]) and not q[0].is_queued_for_deletion(): wrong("coin %d stays lying %s" % [q[1], (at - A).snapped(Vector3.ONE * .1)])
func read_here(can_all: bool):
	for s in S.halls.spots.filter(func(x): return x.tip.begins_with("read about")):
		var head = s.tip.trim_prefix("read about "); if head in S.halls.H.read: continue
		if way(s.p, 1.04).is_empty():
			if can_all: wrong("desk %s cannot be reached" % head)
			continue
		if await go(s.p, 1.3, "desk " + head): await use(2); if not head in S.halls.H.read: wrong("desk %s does not answer, tip: %s" % [head, S.hud.hint])
func parts_do(order: Array):
	for i in order:
		var p = S.halls.parts[i]; var n = S.halls.H.done.size()
		if not await go(A + p.p, 1.5, "riddle part %d" % i): return
		if not ("riddle" in S.hud.hint) and S.hud.hint.find(S.halls.plan.riddle.tip.get_slice("%", 0).strip_edges()) < 0: say("near riddle part %d the tip is: %s" % [i, S.hud.hint])
		await use(1); await step(6)
func _initialize():
	create_timer(900.0, true, false, true).timeout.connect(func(): wrong("robot took too long"); quit(3))
	await process_frame; seed(5)
	id = OS.get_cmdline_user_args()[0]; G = root.get_node("Game"); G.reset(); G.data.place = id
	await load_place(); A = S.halls.AT; var H = S.halls
	if not H.door.p.is_finite(): wrong("no door")
	# from the town to the door
	var path = S.road(S.pos, H.door.p); var l = []; for q in path: l.append(Vector3(q.x, 0, q.y))
	if path.is_empty() or path[-1].distance_to(Vector2(H.door.p.x, H.door.p.z)) > 4: wrong("no road from the town to the door")
	if OS.get_cmdline_user_args().size() < 2:
		if not await follow(l, H.door.p, 1.3, 200.0): wrong("walk from the town to the door"); S.pos = H.door.p
	else: S.pos = H.door.p
	await step(5); say("at the door after %d s, bumps %d, tip: %s" % [T, bumps, S.hud.hint]); bumps = 0
	var out = S.pos; await use(2); await free_()
	if S.room != "hall": wrong("the door does not open"); quit(1); return
	chart(); say("inside, %d places to stand, goal: %s" % [grid.size(), S.hud.goal])
	if OS.has_environment("MAP"): picture()
	if S.host: if await go(S.host.position, 1.7, "keeper"): await use(1); await step(3)
	await coins_here(false); await read_here(false)
	var before = H.H.got.size(); var Q = H.plan.riddle
	# the closed door says no
	for s in H.spots.duplicate():
		if s.tip == "try the door": if await go(s.p, 1.0, "closed door"): await use(1); if H.H.open: wrong("door opened by itself")
	if way(A + H.gate.c + Vector3(0, 0, 0), .4).size() > 0: wrong("one can walk through the closed door")
	if Q.kind == "order":
		await parts_do([Q.order[1]]); if H.H.done.size() != 0: wrong("wrong order was accepted")
		await parts_do([Q.order[0], Q.order[2]]); if H.H.done.size() != 0: wrong("wrong order was accepted later")
		await parts_do(Q.order)
	else: await parts_do(range(Q.at.size()))
	await step(5); await free_()
	if not H.H.open: wrong("riddle solved but the door stays shut, done %s" % str(H.H.done))
	chart(); await step(10)
	await coins_here(true); await read_here(true)
	var c = H.plan.chest; var c0 = G.data.coins; var had = H.H.prize
	if await go(A + Vector3(c[0], 0, c[1]), 1.9, "chest"): await use(1); await step(5); if not H.H.prize or (not had and G.data.coins < c0 + 40): wrong("the chest gives nothing, prize %s, coins %d then %d, tip %s" % [H.H.prize, c0, G.data.coins, S.hud.hint])
	say("coins %d/%d, stories %d, prize %s, bumps %d, t %d" % [H.H.got.size(), H.plan.coins.size(), H.H.read.size(), H.H.prize, bumps, T])
	# save inside, load again: outside at the door, nothing lost
	S.remember() if S.has_method("remember") else null; G.save_game(); var got = H.H.got.size()
	await load_place(); H = S.halls
	if S.room != "" or S.pos.distance_to(H.door.p) > 6: wrong("after loading: room '%s', %d m from the door" % [S.room, S.pos.distance_to(H.door.p)])
	if H.H.got.size() != got or not H.H.open or not H.H.prize: wrong("something was lost by saving")
	S.pos = H.door.p; await step(5); await use(2); await free_()
	if S.room != "hall": wrong("cannot come back in"); quit(1); return
	if H.coins.size() != H.plan.coins.size() - got: wrong("coins came back: %d" % H.coins.size())
	chart(); var b = H.plan.back
	if await go(A + Vector3(b[0], 0, b[1]), 1.6, "way back"): await use(1); await free_(); if S.room != "" or S.pos.distance_to(H.door.p) > 4: wrong("the way back leads to %s %s" % [S.room, S.pos])
	S.pos = H.door.p; await step(5); await use(2); await free_(); if S.room == "hall": for q in H.holes: if q.kind == "out": if await go(A + q.c + Vector3(0, 0, -1), 1.0, "way out"): await use(1); await free_(); if S.room != "": wrong("cannot go outside again")
	# at night
	var P = G.place_data(id); P.stage = 1; for f in S.finds: if not f.id in P.found: P.found.append(f.id)
	await load_place(); H = S.halls
	if not S.is_night: wrong("not night")
	S.pos = H.door.p; await step(4); await use(2); await free_(); if S.room != "hall": wrong("does not open at night, tip %s" % S.hud.hint)
	else: S.pos = A + H.holes.filter(func(q): return q.kind == "out")[0].c + Vector3(0, 0, -.8); await step(4); await use(1); await free_(); if S.room != "": wrong("cannot leave at night")
	print("PASS " if bad.is_empty() else "FAIL ", id, " halls: ", bad.size(), " faults, game minutes ", snappedf(T / 60, .1)); quit(0 if bad.is_empty() else 1)
