import re
def ed(p,*rs):
    s=open(p).read()
    for a,b in rs:
        assert a in s,(p[-14:],a[:70]); s=s.replace(a,b,1)
    open(p,'w').write(s)
S='/home/claude/MidnightSouvenirs/scripts/'
ed(S+'hero3d.gd',('var power := 0.0\n','var power := 0.0\nvar seat := 0.0                # height of the saddle while riding\n'),
('	var want := -turn if face > 0','	if seat > 0:\n		hip.position.y = seat\n	var want := -turn if face > 0'))
ed(S+'hud2d.gd',('var snacks := 0\n','var snacks := 0\nvar gifts := []               # charms at work: [kind, seconds left, full time, colour]\nvar can_ride := false\n'),
('	purse(s)\n	if touch','	if bars < 0.1:\n		charms(s)\n	purse(s)\n	if touch'),
('## Coins and gems, always in sight','''## Each charm shows a dial that empties, with the seconds left inside.
func charms(s: Vector2) -> void:
	var x := s.x / 2 - (gifts.size() - 1) * 48.0
	for q in gifts:
		var o := Vector2(x, 112 if show_boss < 0.5 else 170)
		var col := Color(q[3])
		var k: float = clampf(q[1] / q[2], 0, 1)
		var last: bool = q[1] < 5.0
		var r := 34.0 + (3.0 * absf(sin(t * 6)) if last else 0.0)
		paint.draw_circle(o + Vector2(0, 3), r + 4, Color(0, 0, 0, 0.3), true, -1, true)
		paint.draw_circle(o, r + 3, Color("fff5dc"), true, -1, true)
		paint.draw_circle(o, r - 1, Color("22344f"), true, -1, true)
		var pts := PackedVector2Array([o])
		for i in 33:
			pts.append(o + Vector2.from_angle(-PI / 2 + TAU * k * i / 32.0) * (r - 1))
		if k > 0.01:
			paint.draw_colored_polygon(pts, col if not last else col.lerp(Color.WHITE, 0.5 + 0.5 * sin(t * 12)))
		paint.draw_circle(o, r - 10, Color("22344f"), true, -1, true)
		paint.draw_string(cinzel, o + Vector2(-30, 9), str(ceili(q[1])), HORIZONTAL_ALIGNMENT_CENTER, 60, 25, Color.WHITE)
		var nm: String = q[0]
		var w := spectral.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 18
		card(Rect2(o + Vector2(-w / 2, r + 5), Vector2(w, 22)), col.darkened(0.35), Color("fff5dc"), 10, 1)
		paint.draw_string(spectral, o + Vector2(-w / 2, r + 21), nm, HORIZONTAL_ALIGNMENT_CENTER, w, 15, Color.WHITE)
		x += 96

## Coins and gems, always in sight'''),
('	if show_play > 0.5:\n		d["snack"]','	if can_ride:\n		d["ride"] = [Vector2(s.x - 190, s.y - 215), 34, "Ride"]\n	if show_play > 0.5:\n		d["snack"]'),
('		return {"jump": [Vector2(s.x - 80, s.y - 100), 54, "Jump"]','		var e := {"jump": [Vector2(s.x - 80, s.y - 100), 54, "Jump"]'),
('"diary": d["diary"]}\n','"diary": d["diary"]}\n		if can_ride:\n			e["ride"] = d["ride"]\n		return e\n'))
ed(S+'menu.gd',('["Q", "Change weapon"]]','["Q", "Change weapon"], ["V", "Call your bike"], ["Shift", "Run"]]'),('["Shift", "Run"], ["Space"','["Space"'),
('Collect coins and gems. Found','Collect coins and gems, grab glowing charms, and look for a bike to ride. Found'))
p='/home/claude/gen/place_new.gd'
ed(p,('var diary_on := false\n','''var diary_on := false
const Rides := preload("res://scripts/rides.gd")
var rides := []                # bicycles and scooters standing around
var riding := {}               # the one you sit on
var mine := {}                 # the last one you rode: V calls it
var ride_at := Vector3.ZERO
var ride_t := 0.0
var steer_a := 0.0
var gifts := {}                # charm -> seconds left
var charms := []               # [node, kind, spot, wait]
var charm_mat: ShaderMaterial
'''),
('	restore()\n	set_quality()','	place_rides()\n	place_charms()\n	restore()\n	set_quality()'),
('	if room != "":\n		N.door','''	N.gifts = gifts
	N.rides = rides.map(func(r): return [r.n.position.x, r.n.position.y, r.n.position.z, r.n.rotation.y])
	N.riding = rides.find(riding) if not riding.is_empty() and not boss_on and room == "" else -1
	N.mine = rides.find(mine) if not mine.is_empty() else -1
	if room != "":
		N.door'''),
('	checkpoint = Vector3(pos)\n','''	checkpoint = Vector3(pos)
	for k in N.get("gifts", {}):
		gifts[k] = float(N.gifts[k])
	if N.get("rides", []).size() == rides.size() and rides.size() > 0:
		for i in rides.size():
			var a: Array = N.rides[i]
			rides[i].n.position = Vector3(a[0], a[1], a[2])
			rides[i].n.rotation.y = float(a[3])
		if int(N.mine) >= 0:
			mine = rides[int(N.mine)]
		if int(N.riding) >= 0 and int(N.stage) == P.stage and not N.room:
			get_on(rides[int(N.riding)])
'''),
('# ------------------------------------------------------------ picture quality','''# ------------------------------------------------------------ bikes and scooters

## The nearest free ground around a point, away from walls and water.
func open_spot(p: Vector3, from := 0.0) -> Vector3:
	for r in 14:
		for k in 8:
			var a := k * TAU / 8 + r * 0.4
			var q := p + Vector3(cos(a), 0, sin(a)) * (from + r * 1.3)
			var h := hgt(q.x, q.z)
			if h < 0.4 or slope(q.x, q.z).y < 0.9:
				continue
			var c := cell(q)
			if not nav.is_in_boundsv(c) or nav.is_point_solid(c):
				continue
			q.y = h + 0.1
			if push(q, 0.9).distance_to(q) < 0.02 and top(Vector3(q.x, h + 6, q.z)) < h + 0.3:
				q.y = top(Vector3(q.x, h + 1, q.z))
				return q
	return Vector3(p.x, top(Vector3(p.x, hgt(p.x, p.z) + 1, p.z)), p.z)

func place_rides() -> void:
	var kinds: Array = Rides.WHERE.get(id, [])
	if kinds.is_empty():
		return
	var st := Vector3(W0.start[0], 0, W0.start[1])
	var there := st
	for a in W0.town:
		var q := Vector3(a[0], 0, a[1])
		if q.distance_to(st) > there.distance_to(st) and q.distance_to(st) < 170:
			there = q
	var paint := person_mat()
	for i in kinds.size():
		var r: Dictionary = Rides.new().vehicle(kinds[i], paint)
		add_child(r.n)
		var fwd := Vector3(sin(cam_yaw), 0, cos(cam_yaw))
		r.n.position = open_spot(st + fwd * 6 + fwd.cross(Vector3.UP) * 3.5 if i == 0 else there, 0.0 if i == 0 else 3.0)
		r.n.rotation.y = cam_yaw - PI / 2 + 0.9
		rides.append(r)

func get_on(r: Dictionary) -> void:
	riding = r
	mine = r
	ride_t = 0.0
	ride_at = pos
	hero.seat = r.seat
	hero.heading = r.n.rotation.y
	act = ""

func get_off() -> void:
	if riding.is_empty():
		return
	var r := riding
	riding = {}
	hero.seat = 0.0
	hero.rotation.z = 0
	hero.rotation.x = 0
	var side := Vector3(sin(r.n.rotation.y), 0, cos(r.n.rotation.y))
	r.n.position = ride_at
	r.n.rotation = Vector3(-0.12, r.n.rotation.y, 0)
	r.fork.rotation.y = 0.35
	if room == "" and not boss_on:
		var p := push(pos + side * 0.75, 0.4)
		if absf(top(Vector3(p.x, pos.y + 0.6, p.z)) - pos.y) < 0.6:
			pos = p

func ride_logic(use: bool, dt: float) -> void:
	hud.can_ride = rides.size() > 0 and room == "" and not boss_on
	var call_it := tap(KEY_V, "ride")
	if rides.is_empty() or room != "" or boss_on or boss or finishing or swim or posing or act in ["roll", "a1", "a2", "a3", "hurt", "cast"]:
		get_off()
		return
	if busy:
		return
	var key := "Tap Ride" if hud.touch else "Press E"
	if not riding.is_empty():
		ride_t += dt
		ride_at = pos
		if ride_t < 4.0 and hud.hint == "":
			hud.hint = "%s to get off" % key
		if (use and ride_t > 0.4 and hud.hint in ["", "%s to get off" % key]) or call_it:
			hud.hint = ""
			get_off()
			Game.play("click")
		return
	for r in rides:
		if r.n.position.distance_to(pos) < 2.3 and hud.hint == "":
			hud.hint = "%s to ride the %s" % [key, r.name]
			if use or call_it:
				hud.hint = ""
				get_on(r)
				Game.play("chime", 1.5)
				burst(pos + Vector3(0, 0.5, 0), 8, Color(1.6, 1.6, 1.2), 2)
				if not N.get("told_ride", false):
					hud.say("Hold on tight! %s calls your %s to you from anywhere." % ["Tap Ride and it" if hud.touch else "The V key", r.name], 5.0)
				return
	if call_it:
		if mine.is_empty():
			hud.say("Find a %s first. There is one near where you arrived." % rides[0].name, 3.4)
			return
		var q := open_spot(pos, 1.6)
		if q.distance_to(pos) < 12:
			mine.n.position = q
			mine.n.rotation = Vector3(0, atan2(-(pos.z - q.z), pos.x - q.x) + PI / 2, 0)
			Game.play("chime", 1.7)
			burst(q + Vector3(0, 0.6, 0), 24, Color(1.2, 1.8, 2.2), 3)
		else:
			hud.say("There is no room for it here.", 2.4)

## Legs reach for the pedals or the footboard, whatever the body does.
func reach_leg(i: int, dx: float, dy: float) -> void:
	var a := 0.391
	var b := 0.445
	var d := clampf(sqrt(dx * dx + dy * dy), 0.2, a + b - 0.01)
	var knee := acos(clampf((d * d - a * a - b * b) / (2 * a * b), -1, 1))
	hero.goal[i] = rad_to_deg(atan2(dx, dy) + atan2(b * sin(knee), a + b * cos(knee)))
	hero.goal[i + 1] = rad_to_deg(knee)

func ride_pose(dt: float, flat: float) -> void:
	var r := riding
	var bike: bool = r.kind == "bike"
	hero.goal = [12.0 if bike else 5.0, -4.0, 34.0, 52.0, 34.0, 52.0, 0.0, 0.0, 0.0, 0.0]
	if bike:
		hero.phase += dt * flat * 0.85
		for q in [[6, 0.0], [8, PI]]:
			var u: float = hero.phase + q[1]
			reach_leg(q[0], 0.06 + 0.13 * cos(-u), r.seat - 0.31 - 0.13 * sin(-u))
	else:
		reach_leg(6, 0.34, r.seat - 0.33)
		reach_leg(8, 0.30, r.seat - 0.33)
	hero.phase = fmod(hero.phase, TAU)
	var f := Vector3(cos(hero.rotation.y), 0, -sin(hero.rotation.y))
	var ya := top(pos + f * 0.5 + Vector3(0, 0.5, 0))
	var yb := top(pos - f * 0.5 + Vector3(0, 0.5, 0))
	var tilt := clampf(atan2(ya - yb, 1.0), -0.5, 0.5) if on_ground else 0.12
	hero.rotation.z = lerpf(hero.rotation.z, tilt, minf(1, dt * 9))
	var turn := clampf(angle_difference(hero.rotation.y, hero.heading), -0.7, 0.7)
	steer_a = lerpf(steer_a, turn, minf(1, dt * 8))
	hero.rotation.x = -steer_a * 0.45 * clampf(flat / 8.0, 0, 1)

## After the traveller has moved, the bike follows underneath.
func ride_follow(dt: float) -> void:
	if riding.is_empty():
		return
	var r := riding
	var flat := Vector2(vel.x, vel.z).length()
	r.n.position = pos
	r.n.rotation = hero.rotation
	r.fork.rotation.y = steer_a * 0.8
	for w in r.wheels:
		w.rotation.z -= dt * flat / r.roll
	if flat > 7 and on_ground and fmod(t, 0.12) < dt:
		burst(pos - Vector3(cos(hero.rotation.y), 0, -sin(hero.rotation.y)) * 0.6 + Vector3(0, 0.1, 0), 1, Color(0.95, 0.95, 1.0) if id == "norway" else Color(0.75, 0.66, 0.5), 1.4)

# ------------------------------------------------------------ charms: a gift for a short time

func has_gift(k: String) -> bool:
	return gifts.get(k, 0.0) > 0

func place_charms() -> void:
	charm_mat = person_mat()
	var used := []
	var names := ["swift", "magnet", "double"]
	var st := Vector3(W0.start[0], 0, W0.start[1])
	var l := []
	for a in W0.coins:
		l.append(Vector3(a[0], 0, a[1]))
	l.sort_custom(func(a, b): return a.distance_squared_to(st) < b.distance_squared_to(st))
	for p in l:
		var near := false
		for q in used:
			if Vector2(q.x - p.x, q.z - p.z).length() < (30.0 if used.size() < 3 else 62.0):
				near = true
				break
		if near or p.distance_to(st) < 12 or used.size() >= 20:
			continue
		var s := open_spot(p, 1.5)
		if s.distance_to(Vector3(p.x, s.y, p.z)) > 9 or road(st, s).size() < 2:
			continue
		used.append(s)
		var k: String = names[(used.size() - 1) % 3]
		var m: Node3D = Rides.new().charm(k, charm_mat)
		add_child(m)
		m.position = s + Vector3(0, 1.15, 0)
		charms.append([m, k, s, 0.0])

func charm_logic(dt: float) -> void:
	for q in charms:
		q[3] = maxf(0, q[3] - dt)
		var d: float = q[2].distance_to(pos)
		q[0].visible = q[3] <= 0 and d < 90 and room == ""
		if not q[0].visible:
			continue
		q[0].rotation.y = t * 1.8
		q[0].position.y = q[2].y + 1.15 + 0.1 * sin(t * 2.2 + q[2].x)
		if d < 1.9 and not busy:
			q[3] = 45.0
			var G: Dictionary = Rides.GIFTS[q[1]]
			gifts[q[1]] = G.time
			Game.play("magic", 1.5)
			burst(q[0].position, 26, Color(G.color) * 1.8, 4)
			hud.say("%s! %s" % [G.name, G.text], 2.6)
	hud.gifts = []
	for k in gifts.keys():
		if not busy:
			var was: float = gifts[k]
			gifts[k] = was - dt
			if was <= 3.05 and ceili(was) != ceili(was - dt) and was > 0.2:
				Game.play("click", 1.5)
		if gifts[k] <= 0:
			gifts.erase(k)
			Game.play("chime", 0.7)
			continue
		var G: Dictionary = Rides.GIFTS[k]
		hud.gifts.append([G.name, gifts[k], G.time, G.color])
	if has_gift("swift") and Vector2(vel.x, vel.z).length() > 5 and fmod(t, 0.06) < dt:
		burst(pos + Vector3(0, randf_range(0.2, 1.2), 0), 1, Color(0.5, 1.6, 2.2), 1.0)

# ------------------------------------------------------------ picture quality'''),
# money
('	var c := Vector2i(int(floor(pos.x / 6)), int(floor(pos.z / 6)))\n	for j in range(-1, 2):\n		for i in range(-1, 2):','''	var pull := has_gift("magnet")
	var worth := 2 if has_gift("double") else 1
	if pull:
		reach = 16.0
	var c := Vector2i(int(floor(pos.x / 6)), int(floor(pos.z / 6)))
	var far2 := 3 if pull else 1
	for j in range(-far2, far2 + 1):
		for i in range(-far2, far2 + 1):'''),
('absf(p.y - pos.y - 0.7) < 2.2:','absf(p.y - pos.y - 0.7) < (2.2 if not pull else 9.0):'),
('					taken.append(l[q][0])\n					l.remove_at(q)\n					earn(1, 0)','''					taken.append(l[q][0])
					l.remove_at(q)
					if pull and p.distance_to(pos) > 2.0:
						fly_in(p, "coin")
						continue
					earn(worth, 0)'''),
('		if m.position.distance_to(pos + Vector3(0, 0.8, 0)) < reach + 0.3:','''		if pull and m.position.distance_to(pos) < 16:
			m.position = m.position.move_toward(pos + Vector3(0, 0.8, 0), dt * 24)
		if m.position.distance_to(pos + Vector3(0, 0.8, 0)) < (reach if not pull else 1.5) + 0.3:'''),
('if d[2] < 13.3 and to.length() < 7.0:\n			n2.position += to.normalized() * minf(to.length(), dt * 13)','if d[2] < 13.3 and (to.length() < 7.0 or pull or d[2] < 0.9):\n			n2.position += to.normalized() * minf(to.length(), dt * (13 if not pull else 26))'),
('				earn(1, 0)\n				Game.play("pickup", 1.4)','				earn(worth, 0)\n				Game.play("pickup", 1.4)'),
('func money(dt: float) -> void:','''## A coin leaves the ground and flies to you.
func fly_in(p: Vector3, kind: String) -> void:
	for d in drops:
		if d[2] <= 0:
			d[3] = kind
			d[0].mesh = kit_mesh.coin_up
			d[0].material_override = spin_mat
			d[0].position = p
			d[0].show()
			d[1] = Vector3.ZERO
			d[2] = 13.2
			return
	earn(2 if has_gift("double") else 1, 0)

func money(dt: float) -> void:'''),
('var sp := 4.7','var sp := 6.0 if riding.is_empty() else 8.6'),
('clampf(v.length() / 3.0, 0.5, 1.0)\n','clampf(v.length() / 3.0, 0.5, 1.0) * (1.0 if riding.is_empty() else 0.72)\n'),
('	think(dt)\n	if boss_on and boss and not busy:','	ride_follow(dt)\n	think(dt)\n	if boss_on and boss and not busy:'),
('	money(dt)\n	shots_and_marks(dt)','	ride_logic(use, dt)\n	charm_logic(dt)\n	money(dt)\n	shots_and_marks(dt)'),
('const SPRINT','const SPRINT') if 'const SPRINT' in open(p).read() else ('var id := "maldives"\n','var id := "maldives"\n'))
k='/home/claude/gen/mkplace.py'; m=open(k).read()
m=m.replace("a=keep.index('func feed_lamps()')","""rr('	var speed := (SPRINT if sprint else HERO_SPEED) * perk("fast", 1.12)\\n','	var speed := (SPRINT if sprint else HERO_SPEED) * perk("fast", 1.12)\\n	if not riding.is_empty():\\n		speed = riding.speed * perk("fast", 1.08)\\n		sprint = false\\n	if has_gift("swift"):\\n		speed *= 1.55 if riding.is_empty() else 1.3\\n')
rr('dt * (-13.0 *','dt * (-8.0 *')
rr('	var acc := 34.0 if on_ground else 12.0','	var acc := (34.0 if on_ground else 12.0) if riding.is_empty() else (20.0 if on_ground else 8.0)')
rr('	var float_y := -1.05','	if not riding.is_empty() and g < -0.5:\\n		p = pos\\n		vel = Vector3(0, vel.y, 0)\\n		g = top(pos)\\n	var float_y := -1.05')
rr('		if swim:\\n			hero.phase += dt * 5','		if not riding.is_empty():\\n			ride_pose(dt, flat)\\n		elif swim:\\n			hero.phase += dt * 5')
rr('	hits_taken += 1\\n','	hits_taken += 1\\n	get_off()\\n')
rr('+ (3.4 if boss_on else 0.0)','+ (3.4 if boss_on else 0.0) + (1.8 if not riding.is_empty() else 0.0)')
h2=h2.replace('const HERO_SPEED := 5.4','const HERO_SPEED := 6.4').replace('const SPRINT := 8.6','const SPRINT := 10.4')
a=keep.index('func feed_lamps()')""",1)
open(k,'w').write(m)
