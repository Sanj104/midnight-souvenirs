extends Node3D
## The great insides: one famous building in every place is open, with several rooms, stairs, a riddle that
## opens the last door, and a treasure. Everything is built from the floor plan in plans.gd the first
## time somebody walks in, so it costs nothing while you are outside.
const AT := Vector3(5200, 60, 0)
const T := 1.0                   # how thick the walls between the rooms are
const Plans := preload("res://scripts/plans.gd")
var g                            # the place
var plan: Dictionary
var deco                         # the furniture of this building, see plans.gd
var H: Dictionary                # what the traveller has done in here (saved)
var bag := {}
var mats := {}
var rooms := []
var holes := []                  # door openings
var spots := []                  # everything that can be used
var coins := []
var movers := []                 # things that swing, turn or swim: [node, kind, from, number]
var gate := {}
var parts := []                  # the pieces of the riddle
var flames: SurfaceTool
var home_key := "white|ffffff|0"
var inside := false
var made := false
var door := {}                   # outside: p, yaw
var talk_i := 0
var step_i := 0
var ao: Texture2D
var joined := false              # the dangerous halls lie below this building
var down := Vector3.INF          # the stairs into the dark
var out_at := AT                 # where the lamps and solid things go that are being drawn

func setup(place) -> bool:
	g = place
	if not Plans.ALL.has(g.id):
		return false
	plan = Plans.ALL[g.id]
	if not g.P.has("hall"):
		g.P.hall = {"seen": false, "done": [], "open": false, "prize": false, "got": [], "read": []}
	H = g.P.hall
	H.done = H.done.map(func(x): return int(x))       # numbers read from a file are not whole
	H.got = H.got.map(func(x): return int(x))
	step_i = H.done.size()
	joined = not g.id in ["maldives", "brazil"]
	if joined:
		door = {"p": g.delve.way_out.p, "yaw": g.delve.way_out.yaw}
	else:
		var d: Array = plan.door
		if plan.has("porch"):
			flames = SurfaceTool.new()
			flames.begin(Mesh.PRIMITIVE_TRIANGLES)
			deco = Plans.new()
			deco.h = self
			var o: Vector3 = g.on_land(plan.porch[0], plan.porch[1])
			out_at = o
			deco.call("porch_" + g.id)
			finish(g, o)
			out_at = AT
		var p: Vector3 = g.on_land(d[0], d[1])
		door = {"p": g.push(p + Vector3(0, 0.1, 0), 0.45), "yaw": d[2]}
	rooms = []
	for r in plan.rooms:
		var y0: float = r[5] if not r[5] is Array else r[5][0]
		var y1: float = r[5] if not r[5] is Array else r[5][1]
		rooms.append({"st": plan.look[r[0]], "x0": float(r[1]), "z0": float(r[2]), "x1": float(r[3]), "z1": float(r[4]), "ya": y0, "yb": y1, "lo": minf(y0, y1), "hi": maxf(y0, y1), "h": float(r[6]), "roof": r[7] if r.size() > 7 else "flat", "cut": {"n": [], "s": [], "w": [], "e": []}})
	return true

## Outside: warm light at the big door and a golden glow on the ground, so that it is seen from afar.
var told := false
func welcome() -> void:
	if not joined:
		g.lamps.append({"p": door.p + Vector3(0, 2.8, 0), "c": Color(1, 0.74, 0.40), "r": 11.0, "k": 1.8, "on": -1.0, "s": 2.0})

## Somebody walks past for the first time: say that this door opens.
func near(tip: String) -> void:
	if told or H.seen or g.busy or tip != "" or g.boss_on or door.p.distance_to(g.pos) > 38.0:
		return
	told = true
	g.hud.say("The door of %s is open. You can go inside!" % spoken(), 4.5)

## The name of the building in the middle of a sentence.
func spoken() -> String:
	var n: String = plan.tag
	if n.begins_with("Inside "):
		n = n.trim_prefix("Inside ")
	return n[0].to_lower() + n.substr(1) if n.begins_with("The ") or n.begins_with("Your ") or n.begins_with("the ") else n

# ------------------------------------------------------------ simple shapes, gathered by surface

func key(tex: String, tint := "ffffff", lit := 0.0) -> String:
	return "%s|%s|%s" % [tex, tint, lit]

func face(k: String, p: Array, n: Array, uv: Array, s: Array) -> void:
	if not bag.has(k):
		bag[k] = [PackedVector3Array(), PackedVector3Array(), PackedVector2Array(), PackedVector2Array(), PackedInt32Array()]
	var b: Array = bag[k]
	var i: int = b[0].size()
	for q in 4:
		b[0].append(p[q])
		b[1].append(n[q] if n.size() == 4 else n[0])
		b[2].append(uv[q])
		b[3].append(s[q] if s.size() == 4 else Vector2.ONE)
	var c: Vector3 = ((p[1] as Vector3) - p[0]).cross((p[3] as Vector3) - p[0])
	if c.length_squared() < 1e-8:
		c = ((p[2] as Vector3) - p[1]).cross((p[3] as Vector3) - p[1])
	if c.dot(n[0]) >= 0:
		b[4].append_array(PackedInt32Array([i, i + 2, i + 1, i, i + 3, i + 2]))
	else:
		b[4].append_array(PackedInt32Array([i, i + 1, i + 2, i, i + 2, i + 3]))

func quad(k: String, o: Vector3, U: Vector3, V: Vector3, a := Vector2.ZERO, b := Vector2.ONE, s := []) -> void:
	face(k, [o, o + U, o + U + V, o + V], [U.cross(V).normalized()], [a, Vector2(b.x, a.y), b, Vector2(a.x, b.y)], s)

func box(k: String, c: Vector3, z: Vector3, uv := 0.5, turn := 0.0) -> void:
	bar_box(k, c, Basis(Vector3.UP, turn), z, uv)

func bar_box(k: String, c: Vector3, B: Basis, z: Vector3, uv := 0.5) -> void:
	for f in [[Vector3.BACK, Vector3.RIGHT, Vector3.UP], [Vector3.FORWARD, Vector3.LEFT, Vector3.UP], [Vector3.RIGHT, Vector3.FORWARD, Vector3.UP], [Vector3.LEFT, Vector3.BACK, Vector3.UP], [Vector3.UP, Vector3.RIGHT, Vector3.FORWARD], [Vector3.DOWN, Vector3.RIGHT, Vector3.BACK]]:
		var U: Vector3 = f[1] * absf((f[1] as Vector3).dot(z))
		var V: Vector3 = f[2] * absf((f[2] as Vector3).dot(z))
		var n: Vector3 = f[0] * absf((f[0] as Vector3).dot(z)) * 0.5
		var j := Vector2(c.x + c.z, c.y) * 0.13
		quad(k, c + B * (n - U * 0.5 - V * 0.5), B * U, B * V, j + Vector2(0, V.length() * uv), j + Vector2(U.length() * uv, 0))

## A straight beam from a to b.
func bar(k: String, a: Vector3, b: Vector3, w: float, h: float, uv := 0.5) -> void:
	var d := (b - a).normalized()
	var side := d.cross(Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT).normalized()
	bar_box(k, (a + b) * 0.5, Basis(d, side.cross(d).normalized(), side), Vector3(a.distance_to(b), h, w), uv)

## A shape turned on a wheel: points are (radius, height).
func lathe(k: String, c: Vector3, prof: Array, seg := 16, uv := Vector2(2, 0.5), soft := false, xf := Basis.IDENTITY, hollow := false) -> void:
	var m := prof.size()
	var ns := []
	for i in m - 1:
		var d: Vector2 = Vector2(prof[i + 1][0], prof[i + 1][1]) - Vector2(prof[i][0], prof[i][1])
		ns.append(Vector2(d.y, -d.x).normalized() * (-1.0 if hollow else 1.0))
	var nb := xf.inverse().transposed()
	var run := 0.0
	for i in m - 1:
		var r0: float = prof[i][0]
		var r1: float = prof[i + 1][0]
		var y0: float = prof[i][1]
		var y1: float = prof[i + 1][1]
		var l := Vector2(r1 - r0, y1 - y0).length()
		if l < 1e-5:
			continue
		var na: Vector2 = ns[i]
		var nc: Vector2 = ns[i]
		if soft:
			na = ((ns[i] as Vector2) + (ns[i - 1] if i > 0 else ns[i])).normalized()
			nc = ((ns[i] as Vector2) + (ns[i + 1] if i < m - 2 else ns[i])).normalized()
		for q in seg:
			var a := TAU * q / seg
			var b := TAU * (q + 1) / seg
			var A := Vector3(cos(a), 0, sin(a))
			var B := Vector3(cos(b), 0, sin(b))
			var up := Vector3.UP
			face(k, [c + xf * (A * r0 + up * y0), c + xf * (B * r0 + up * y0), c + xf * (B * r1 + up * y1), c + xf * (A * r1 + up * y1)],
				[(nb * (A * na.x + up * na.y)).normalized(), (nb * (B * na.x + up * na.y)).normalized(), (nb * (B * nc.x + up * nc.y)).normalized(), (nb * (A * nc.x + up * nc.y)).normalized()],
				[Vector2(uv.x * q / seg, -run * uv.y), Vector2(uv.x * (q + 1) / seg, -run * uv.y), Vector2(uv.x * (q + 1) / seg, -(run + l) * uv.y), Vector2(uv.x * q / seg, -(run + l) * uv.y)], [])
		run += l

func ball(k: String, c: Vector3, z: Vector3, seg := 14, turn := 0.0) -> void:
	var p := []
	var m := maxi(5, seg / 2)
	for i in m + 1:
		var a := -PI / 2 + PI * i / m
		p.append([0.5 * cos(a), 0.5 * sin(a)])
	lathe(k, c, p, seg, Vector2(2, 1), true, Basis(Vector3.UP, turn) * Basis.from_scale(z))

func rod(k: String, a: Vector3, b: Vector3, r0: float, r1 := -1.0, seg := 8) -> void:
	var d := (b - a)
	var y := d.normalized()
	var x := y.cross(Vector3.RIGHT if absf(y.x) < 0.9 else Vector3.BACK).normalized()
	lathe(k, a, [[r0, 0.0], [r1 if r1 >= 0 else r0, d.length()]], seg, Vector2(1, 0.5), true, Basis(x, y, x.cross(y)))

func disc(k: String, c: Vector3, r: float, seg := 24, uv := 0.5) -> void:
	for q in range(0, seg, 1):
		var a := -TAU * q / seg
		var b := -TAU * (q + 1) / seg
		var A := Vector3(cos(a), 0, sin(a)) * r
		var B := Vector3(cos(b), 0, sin(b)) * r
		var f := func(v: Vector3) -> Vector2: return Vector2(v.x, v.z) * uv + Vector2(0.5, 0.5)
		face(k, [c, c + A, c + B, c], [Vector3.UP], [f.call(Vector3.ZERO), f.call(A), f.call(B), f.call(Vector3.ZERO)], [])

## A picture, window or carpet standing upright: yaw is the way it looks.
func pic(k: String, c: Vector3, yaw: float, w: float, h: float, a := Vector2(0, 1), b := Vector2(1, 0)) -> void:
	var U := Vector3(cos(yaw), 0, -sin(yaw)) * w
	quad(k, c - U * 0.5 - Vector3(0, h / 2, 0), U, Vector3(0, h, 0), a, b)

func framed(k: String, c: Vector3, yaw: float, w: float, h: float, frame: String, t := 0.10) -> void:
	var n := Vector3(sin(yaw), 0, cos(yaw))
	var U := Vector3(cos(yaw), 0, -sin(yaw))
	pic(k, c + n * 0.03, yaw, w, h)
	for s in [-1.0, 1.0]:
		box(frame, c + U * s * (w / 2 + t / 2) + n * 0.04, Vector3(t, h + t * 2, 0.10), 1.0, yaw)
		box(frame, c + Vector3(0, s * (h / 2 + t / 2), 0) + n * 0.04, Vector3(w, t, 0.10), 1.0, yaw)

func rug(k: String, x: float, y: float, z: float, w: float, d: float, turn := 0.0) -> void:
	var B := Basis(Vector3.UP, turn)
	quad(k, Vector3(x, y + 0.015, z) + B * Vector3(-w / 2, 0, d / 2), B * Vector3(w, 0, 0), B * Vector3(0, 0, -d), Vector2(0, 1), Vector2(1, 0))

func carpet(k: String, x: float, y: float, z: float, w: float, d: float, uv := 0.4) -> void:
	quad(k, Vector3(x - w / 2, y + 0.035, z + d / 2), Vector3(w, 0, 0), Vector3(0, 0, -d), Vector2(0, 0), Vector2(w * uv, -d * uv))

# ------------------------------------------------------------ light, solid things

func lamp(p: Vector3, c := "ffb35c", r := 9.0, k := 1.5) -> void:
	g.lamps.append({"p": out_at + p, "c": Color(c), "r": r, "k": k, "on": -1.0, "s": randf() * 9})

func flame(p: Vector3, s := 1.0) -> void:
	for q in [[Vector3.ZERO, 1.0], [Vector3(0.07, -0.02, 0.03) * s, 0.66], [Vector3(-0.06, -0.03, -0.04) * s, 0.7]]:
		var k: float = q[1] * s
		var pr := [[0.0, -0.10 * k], [0.09 * k, -0.02 * k], [0.10 * k, 0.07 * k], [0.05 * k, 0.24 * k], [0.0, 0.42 * k]]
		for i in 4:
			for j in 7:
				var a := TAU * j / 7
				var b := TAU * (j + 1) / 7
				var A := Vector3(cos(a), 0, sin(a))
				var B := Vector3(cos(b), 0, sin(b))
				var o: Vector3 = p + q[0]
				for v in [A * pr[i][0] + Vector3(0, pr[i][1], 0), B * pr[i + 1][0] + Vector3(0, pr[i + 1][1], 0), B * pr[i][0] + Vector3(0, pr[i][1], 0), A * pr[i][0] + Vector3(0, pr[i][1], 0), A * pr[i + 1][0] + Vector3(0, pr[i + 1][1], 0), B * pr[i + 1][0] + Vector3(0, pr[i + 1][1], 0)]:
					flames.set_normal(A)
					flames.add_vertex(o + v)

## A torch on a wall: yaw looks away from the wall.
func torch(x: float, y: float, z: float, yaw: float, metal := "", c := "ffc68a", k := 1.05, r := 9.0) -> void:
	var m := metal if metal != "" else key("", "5a3a22")
	var n := Vector3(sin(yaw), 0, cos(yaw))
	var p := Vector3(x, y, z)
	box(m, p + n * 0.05, Vector3(0.20, 0.34, 0.10), 1.0, yaw)
	rod(m, p + n * 0.08 - Vector3(0, 0.12, 0), p + n * 0.30 + Vector3(0, 0.16, 0), 0.035, 0.05)
	lathe(m, p + n * 0.32 + Vector3(0, 0.14, 0), [[0.05, 0.0], [0.15, 0.14], [0.17, 0.20], [0.13, 0.20], [0.0, 0.15]], 10)
	flame(p + n * 0.32 + Vector3(0, 0.36, 0), 1.0)
	lamp(p + n * 0.55 + Vector3(0, 0.45, 0), c, r, k)

func candle(p: Vector3, h := 0.22, light := false) -> void:
	rod(key("", "f4ead2"), p, p + Vector3(0, h, 0), 0.035)
	flame(p + Vector3(0, h + 0.05, 0), 0.34)
	if light:
		lamp(p + Vector3(0, h + 0.3, 0), "ffc070", 6.0, 1.0)

func chandelier(x: float, y: float, z: float, r: float, n := 8, metal := "", top := 1.5) -> void:
	var m := metal if metal != "" else key("", "c9983f")
	rod(m, Vector3(x, y, z), Vector3(x, y + top, z), 0.03)
	lathe(m, Vector3(x, y - 0.1, z), [[r, 0.0], [r + 0.06, 0.05], [r, 0.12], [r - 0.06, 0.05], [r, 0.0]], 24)
	lathe(m, Vector3(x, y - 0.15, z), [[0.0, 0.0], [0.16, 0.08], [0.10, 0.22], [0.05, 0.4]], 10)
	for i in n:
		var v := Vector3(cos(TAU * i / n), 0, sin(TAU * i / n))
		if i % 2 == 0:
			rod(m, Vector3(x, y, z), Vector3(x, y - 0.05, z) + v * r, 0.02)
		candle(Vector3(x, y, z) + v * r, 0.16)
	lamp(Vector3(x, y - 0.4, z), "ffc37a", 7.0 + r * 3.0, 1.7)

func solid(x: float, z: float, hw: float, hd: float, y0: float, y1: float, turn := 0.0) -> void:
	g.add_solid("box", out_at.x + x, out_at.z + z, hw, hd, turn, out_at.y + y0, out_at.y + y1)

func post(x: float, z: float, r: float, y0: float, y1: float) -> void:
	g.add_solid("cyl", out_at.x + x, out_at.z + z, r, 0, 0, out_at.y + y0, out_at.y + y1)

func plat(x: float, z: float, hw: float, hd: float, yaw: float, y0: float, y1: float) -> void:
	var e := [Vector2(AT.x + x, AT.z + z), hw, hd, yaw, AT.y + y0, AT.y + y1]
	var r := maxf(hw, hd) + 0.5
	for i in range(int(floor((AT.x + x - r) / 12)), int(floor((AT.x + x + r) / 12)) + 1):
		for j in range(int(floor((AT.z + z - r) / 12)), int(floor((AT.z + z + r) / 12)) + 1):
			var k := Vector2i(i, j)
			if not g.plats.has(k):
				g.plats[k] = []
			g.plats[k].append(e)

## A low stage you can walk up on.
func stage(k: String, x: float, y: float, z: float, w: float, d: float, h: float, uv := 0.5) -> void:
	box(k, Vector3(x, y + h / 2, z), Vector3(w, h, d), uv)
	plat(x, z, w / 2, d / 2, 0, y + h, y + h)

# ------------------------------------------------------------ pillars and furniture

func pillar(k: String, x: float, y: float, z: float, h: float, r: float, cap := "", kind := "plain") -> void:
	var c := cap if cap != "" else k
	var o := Vector3(x, y, z)
	match kind:
		"lotus":
			lathe(c, o, [[r * 1.5, 0.0], [r * 1.5, 0.22], [r * 1.1, 0.30]], 18)
			lathe(k, o, [[r * 0.94, 0.28], [r * 1.06, h * 0.18], [r, h * 0.45], [r * 0.90, h - 1.25]], 18, Vector2(1, 0.23), true)
			for i in 4:
				lathe(key("", ["2f6f86", "d79a2e", "b9502c", "3f7a4c"][i]), o + Vector3(0, h - 1.36 + i * 0.09, 0), [[r * 0.98, 0.0], [r * 0.98, 0.07]], 18)
			lathe(c, o, [[r * 0.92, h - 1.0], [r * 0.95, h - 0.75], [r * 1.25, h - 0.45], [r * 1.75, h - 0.26], [r * 1.75, h - 0.20], [0.0, h - 0.20]], 18, Vector2(4, 0.8), true)
			box(c, o + Vector3(0, h - 0.10, 0), Vector3(r * 2.1, 0.20, r * 2.1))
		"stripe":
			var n := int((h - 1.2) / 0.55)
			for i in n:
				lathe(k if i % 2 == 0 else c, o + Vector3(0, 0.5 + i * (h - 1.2) / n, 0), [[r, 0.0], [r, (h - 1.2) / n]], 18, Vector2(2, 0.6))
			lathe(k, o, [[r * 1.45, 0.0], [r * 1.45, 0.2], [r * 1.2, 0.34], [r * 1.25, 0.42], [r, 0.5]], 18)
			lathe(key("", "e0b45a"), o, [[r, h - 0.7], [r * 1.12, h - 0.62], [r * 1.05, h - 0.5], [r * 1.5, h - 0.2]], 18, Vector2(4, 1), true)
			box(k, o + Vector3(0, h - 0.10, 0), Vector3(r * 3.1, 0.20, r * 3.1))
		"mast":
			lathe(k, o, [[r * 1.3, 0.0], [r * 1.3, 0.3], [r, 0.42], [r * 0.9, h]], 14, Vector2(2, 0.4), true)
			for q in [0.55, h * 0.5, h - 0.5]:
				lathe(c, o + Vector3(0, q, 0), [[r * 0.95, 0.0], [r * 1.18, 0.06], [r * 1.18, 0.18], [r * 0.95, 0.24]], 14)
		"square":
			box(k, o + Vector3(0, h / 2, 0), Vector3(r * 1.7, h, r * 1.7), 0.5)
			for q in [0.15, h - 0.15]:
				box(c, o + Vector3(0, q, 0), Vector3(r * 2.2, 0.30, r * 2.2), 0.7)
		_:
			lathe(c, o, [[r * 1.4, 0.0], [r * 1.4, 0.18], [r * 1.15, 0.30], [r * 1.2, 0.36], [r, 0.46]], 16)
			lathe(k, o, [[r, 0.44], [r * 0.96, h * 0.5], [r * 0.88, h - 0.55]], 16, Vector2(2, 0.45), true)
			lathe(c, o, [[r * 0.88, h - 0.60], [r * 1.0, h - 0.52], [r * 0.92, h - 0.44], [r * 1.45, h - 0.18]], 16, Vector2(3, 1), true)
			box(c, o + Vector3(0, h - 0.09, 0), Vector3(r * 2.9, 0.18, r * 2.9), 0.7)
	post(x, z, r * 1.05, y - 1, y + h)

func table(k: String, x: float, y: float, z: float, w: float, d: float, h := 0.76, leg := "") -> void:
	box(k, Vector3(x, y + h - 0.04, z), Vector3(w, 0.08, d), 0.7)
	for a in [-1, 1]:
		for b in [-1, 1]:
			box(leg if leg != "" else k, Vector3(x + a * (w / 2 - 0.1), y + h / 2 - 0.04, z + b * (d / 2 - 0.1)), Vector3(0.10, h - 0.08, 0.10), 0.8)
	solid(x, z, w / 2, d / 2, y, y + h)

func chair(k: String, x: float, y: float, z: float, yaw: float, seat := "", tall := 0.62) -> void:
	var B := Basis(Vector3.UP, yaw)
	var o := Vector3(x, y, z)
	box(k, o + Vector3(0, 0.42, 0), Vector3(0.46, 0.06, 0.46), 0.8, yaw)
	box(seat if seat != "" else k, o + Vector3(0, 0.48, 0), Vector3(0.40, 0.07, 0.40), 0.8, yaw)
	box(k, o + B * Vector3(0, 0.45 + tall / 2, -0.21), Vector3(0.46, tall, 0.06), 0.8, yaw)
	for a in [-0.19, 0.19]:
		for b in [-0.19, 0.19]:
			box(k, o + B * Vector3(a, 0.2, b), Vector3(0.06, 0.40, 0.06), 0.8, yaw)
	post(x, z, 0.28, y, y + 0.6)

func pew(k: String, x: float, y: float, z: float, w: float, yaw := PI) -> void:
	var B := Basis(Vector3.UP, yaw)
	var o := Vector3(x, y, z)
	box(k, o + Vector3(0, 0.44, 0), Vector3(w, 0.08, 0.46), 0.6, yaw)
	box(k, o + B * Vector3(0, 0.74, -0.24), Vector3(w, 0.52, 0.07), 0.6, yaw)
	for a in [-1, 1]:
		box(k, o + B * Vector3(a * (w / 2 - 0.05), 0.46, -0.03), Vector3(0.09, 0.92, 0.54), 0.6, yaw)
	if absf(sin(yaw)) < 0.5:
		solid(x, z, w / 2, 0.30, y, y + 0.9)
	else:
		solid(x, z, 0.30, w / 2, y, y + 0.9)

func shelf(x: float, y: float, z: float, yaw: float, w: float, h: float, wood := "", what := "books") -> void:
	var m := wood if wood != "" else key("darkwood")
	var n := Vector3(sin(yaw), 0, cos(yaw))
	var U := Vector3(cos(yaw), 0, -sin(yaw))
	var o := Vector3(x, y, z)
	box(m, o + n * 0.16 + Vector3(0, h / 2, 0), Vector3(w, h, 0.32), 0.6, yaw)
	pic(key(what), o + n * 0.33 + Vector3(0, h / 2, 0), yaw, w - 0.2, h - 0.25, Vector2(x * 0.37 + z * 0.21, (h - 0.25) / 2.6), Vector2(x * 0.37 + z * 0.21 + (w - 0.2) / 2.6, 0))
	for s in [-1.0, 1.0]:
		box(m, o + n * 0.20 + U * s * (w / 2) + Vector3(0, h / 2, 0), Vector3(0.12, h + 0.1, 0.42), 0.6, yaw)
	box(m, o + n * 0.22 + Vector3(0, h + 0.05, 0), Vector3(w + 0.3, 0.14, 0.50), 0.6, yaw)
	box(m, o + n * 0.22 + Vector3(0, 0.06, 0), Vector3(w + 0.2, 0.14, 0.46), 0.6, yaw)
	if absf(sin(yaw)) < 0.5:
		solid(x, z + n.z * 0.2, w / 2, 0.24, y, y + h)
	else:
		solid(x + n.x * 0.2, z, 0.24, w / 2, y, y + h)

func jar(k: String, x: float, y: float, z: float, h: float, r: float, band := "") -> void:
	lathe(k, Vector3(x, y, z), [[r * 0.45, 0.0], [r * 0.9, h * 0.30], [r, h * 0.52], [r * 0.75, h * 0.76], [r * 0.40, h * 0.88], [r * 0.52, h], [r * 0.40, h], [r * 0.3, h * 0.9]], 14, Vector2(2, 1), true)
	if band != "":
		lathe(band, Vector3(x, y, z), [[r * 0.97, h * 0.40], [r * 1.03, h * 0.50], [r * 0.97, h * 0.60]], 14)
	if h > 0.5:
		post(x, z, r, y, y + h)

func banner(k: String, x: float, y: float, z: float, yaw: float, w: float, h: float, mark := "") -> void:
	var n := Vector3(sin(yaw), 0, cos(yaw))
	var U := Vector3(cos(yaw), 0, -sin(yaw))
	var c := Vector3(x, y, z) + n * 0.10
	rod(key("", "8a6a34"), c + U * (w / 2 + 0.15) + n * 0.02, c - U * (w / 2 + 0.15) + n * 0.02, 0.04)
	for i in 6:
		var a := -w / 2 + w * i / 6.0
		var d := 0.05 * (i % 2)
		var e := 0.05 * ((i + 1) % 2)
		face(k, [c + U * a + n * d - Vector3(0, h, 0), c + U * (a + w / 6) + n * e - Vector3(0, h - (0.18 if i % 2 == 0 else -0.0), 0), c + U * (a + w / 6) + n * e, c + U * a + n * d], [n], [Vector2(i / 6.0, 1), Vector2((i + 1) / 6.0, 1), Vector2((i + 1) / 6.0, 0), Vector2(i / 6.0, 0)], [])
	if mark != "":
		lathe(mark, c + n * 0.09 - Vector3(0, h * 0.42, 0), [[w * 0.26, -0.02], [w * 0.26, 0.02], [0.0, 0.03]], 18, Vector2.ONE, false, Basis(U, n, U.cross(n)))

func sofa(k: String, x: float, y: float, z: float, yaw: float, w := 2.0) -> void:
	var B := Basis(Vector3.UP, yaw)
	var o := Vector3(x, y, z)
	box(k, o + Vector3(0, 0.26, 0), Vector3(w, 0.36, 0.86), 0.8, yaw)
	box(k, o + B * Vector3(0, 0.66, -0.36), Vector3(w, 0.62, 0.20), 0.8, yaw)
	for s in [-1.0, 1.0]:
		box(k, o + B * Vector3(s * (w / 2 + 0.02), 0.42, 0), Vector3(0.22, 0.56, 0.90), 0.8, yaw)
		ball(k, o + B * Vector3(s * w * 0.24, 0.50, 0.05), Vector3(w * 0.50, 0.24, 0.80), 14, yaw)
	if absf(sin(yaw)) < 0.5:
		solid(x, z, w / 2 + 0.1, 0.45, y, y + 0.7)
	else:
		solid(x, z, 0.45, w / 2 + 0.1, y, y + 0.7)

func plant(x: float, y: float, z: float, s := 1.0, leaf := "leaf_dark", pot := "b5653f") -> void:
	lathe(key("plaster", pot), Vector3(x, y, z), [[0.16 * s, 0.0], [0.24 * s, 0.34 * s], [0.27 * s, 0.38 * s], [0.22 * s, 0.38 * s], [0.0, 0.34 * s]], 14)
	var R := RandomNumberGenerator.new()
	R.seed = int(x * 7 + z)
	var m := MeshInstance3D.new()
	m.mesh = g.leaf_mesh([[0, 0.75 * s, 0, 0.42 * s], [0.16 * s, 1.1 * s, 0.06, 0.36 * s], [-0.14 * s, 1.0 * s, -0.1, 0.34 * s]], R, 8)
	m.material_override = g.leafy(leaf)
	m.position = AT + Vector3(x, y, z)
	add_child(m)
	post(x, z, 0.3 * s, y, y + 1.0)

## A piece of the outdoor models (only kinds that this place has anyway).
func prop(kind: String, x: float, y: float, z: float, yaw := 0.0, s := 1.0, hard := true) -> MeshInstance3D:
	if not g.kit_mesh.has(kind):
		push_error("HALL %s: no model %s" % [g.id, kind])
		return null
	var m: MeshInstance3D = g.thing(kind, AT + Vector3(x, y, z), s)
	m.rotation.y = yaw
	if hard:
		g.solidify(kind, AT + Vector3(x, y, z), yaw, s)
	return m

func barrel(x: float, y: float, z: float, s := 1.0, k := "") -> void:
	var w := k if k != "" else key("planks", "b07a48")
	lathe(w, Vector3(x, y, z), [[0.0, 0.0], [0.32 * s, 0.0], [0.42 * s, 0.35 * s], [0.42 * s, 0.65 * s], [0.32 * s, 1.0 * s], [0.28 * s, 0.96 * s], [0.0, 0.96 * s]], 14, Vector2(4, 0.6))
	for q in [0.14, 0.82]:
		lathe(key("", "4a4a50"), Vector3(x, y, z), [[0.37 * s, q * s], [0.385 * s, (q + 0.07) * s]], 14)
	post(x, z, 0.42 * s, y, y + s)

func fireplace(k: String, x: float, y: float, z: float, yaw: float, w := 2.4, top := 3.0) -> void:
	var B := Basis(Vector3.UP, yaw)
	var o := Vector3(x, y, z)
	for s in [-1.0, 1.0]:
		box(k, o + B * Vector3(s * (w / 2 - 0.22), 0.65, 0.35), Vector3(0.44, 1.3, 0.7), 0.6, yaw)
	box(k, o + B * Vector3(0, 1.5, 0.35), Vector3(w, 0.44, 0.7), 0.6, yaw)
	box(k, o + B * Vector3(0, 1.72 + (top - 1.72) / 2, 0.24), Vector3(w * 0.7, top - 1.72, 0.48), 0.6, yaw)
	box(key("darkwood"), o + B * Vector3(0, 1.76, 0.38), Vector3(w + 0.3, 0.10, 0.86), 0.7, yaw)
	box(key("", "17110e"), o + B * Vector3(0, 0.65, 0.06), Vector3(w - 0.8, 1.3, 0.10), 1.0, yaw)
	for i in 3:
		var a := B * Vector3(-0.45 + i * 0.12, 0.12 + 0.1 * (i % 2), 0.30 + 0.1 * i)
		rod(key("bark"), o + a, o + a + B * Vector3(0.8 - i * 0.1, 0.04, 0.08 - 0.12 * i), 0.07)
	for i in 4:
		flame(o + B * Vector3(-0.33 + i * 0.22, 0.32, 0.38), 1.5 + 0.5 * (i % 2))
	lamp(o + B * Vector3(0, 0.9, 1.0), "ff9a50", 8.0, 1.9)
	if absf(sin(yaw)) < 0.5:
		solid(x, z + cos(yaw) * 0.35, w / 2, 0.4, y, y + 2.0)
	else:
		solid(x + sin(yaw) * 0.35, z, 0.4, w / 2, y, y + 2.0)

func window(tex: String, x: float, y: float, z: float, yaw: float, w: float, hh: float, frame: String, glow := 0.9, c := "cfe4ff", bars := true) -> void:
	framed(key(tex, "ffffff", glow), Vector3(x, y, z), yaw, w, hh, frame, 0.14)
	var n := Vector3(sin(yaw), 0, cos(yaw))
	if bars:
		box(frame, Vector3(x, y, z) + n * 0.05, Vector3(0.06, hh, 0.06), 1.0, yaw)
		box(frame, Vector3(x, y, z) + n * 0.05, Vector3(w, 0.06, 0.06), 1.0, yaw)
	lamp(Vector3(x, y, z) + n * 1.3, c, 7.0, 1.0)

## A pointed or round window: the arch is cut out by a stone frame.
func tall_window(tex: String, x: float, y: float, z: float, yaw: float, w: float, hh: float, frame: String, kind := "point", glow := 1.0, c := "cfd8ff") -> void:
	var n := Vector3(sin(yaw), 0, cos(yaw))
	var U := Vector3(cos(yaw), 0, -sin(yaw))
	var k := key(tex, "ffffff", glow)
	var o := Vector3(x, y, z) + n * 0.05
	var rise := w * 0.62
	pic(k, o + Vector3(0, (hh - rise) / 2, 0), yaw, w, hh - rise, Vector2(0, 1), Vector2(1, rise / hh))
	for i in 12:
		var a := bow(kind, i / 12.0)
		var b := bow(kind, (i + 1) / 12.0)
		var P := func(v: Vector2, e: float, d: float) -> Vector3: return o + U * v.x * w / 2 * e + Vector3(0, hh - rise + v.y * rise * e, 0) + n * d
		var T2 := func(v: Vector2) -> Vector2: return Vector2(v.x * 0.5 + 0.5, (1.0 - v.y) * rise / hh)
		face(k, [o + U * a.x * w / 2 + Vector3(0, hh - rise, 0), o + U * b.x * w / 2 + Vector3(0, hh - rise, 0), P.call(b, 1.0, 0.0), P.call(a, 1.0, 0.0)], [n], [Vector2(a.x * 0.5 + 0.5, rise / hh), Vector2(b.x * 0.5 + 0.5, rise / hh), T2.call(b), T2.call(a)], [])
		bar(frame, P.call(a, 1.06, 0.05), P.call(b, 1.06, 0.05), 0.16, 0.16, 0.7)
	for s in [-1.0, 1.0]:
		box(frame, o + U * s * (w / 2 + 0.05) + Vector3(0, (hh - rise) / 2, 0) + n * 0.05, Vector3(0.16, hh - rise, 0.16), 0.7, yaw)
	box(frame, o + n * 0.10, Vector3(w + 0.5, 0.16, 0.34), 0.7, yaw)
	lamp(Vector3(x, y + hh * 0.5, z) + n * 1.6, c, 7.5, 1.0)

func gear(k: String, r: float, n: int, d := 0.16) -> void:      # around the origin, lying on the xy plane
	var B := Basis(Vector3.RIGHT, PI / 2)
	lathe(k, Vector3.ZERO, [[r * 0.72, -d / 2], [r, -d / 2], [r, d / 2], [r * 0.72, d / 2], [r * 0.72, -d / 2]], 28, Vector2(6, 1), false, B)
	lathe(k, Vector3.ZERO, [[0.0, -d * 0.7], [r * 0.16, -d * 0.7], [r * 0.16, d * 0.7], [0.0, d * 0.7]], 14, Vector2.ONE, false, B)
	for i in n:
		var a := TAU * i / n
		bar_box(k, Vector3(cos(a), sin(a), 0) * r * 1.06, Basis(Vector3.BACK, a), Vector3(r * 0.16, r * 2.2 / n, d), 1.0)
	for i in 5:
		var a := TAU * i / 5
		bar(k, Vector3.ZERO, Vector3(cos(a), sin(a), 0) * r * 0.76, d * 0.7, r * 0.12, 1.0)

func fish(c: String, s := 1.0) -> void:          # around the origin, swimming along +x
	var k := key("", c, 0.25)
	ball(k, Vector3.ZERO, Vector3(0.62, 0.36, 0.18) * s, 12)
	for q in [1.0, -1.0]:
		face(k, [Vector3(-0.26, 0, 0) * s, Vector3(-0.52, 0.20, 0) * s, Vector3(-0.44, 0, 0) * s, Vector3(-0.52, -0.20, 0) * s], [Vector3(0, 0, q)], [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO], [])
		ball(key("", "101418"), Vector3(0.20, 0.05, 0.075 * q) * s, Vector3.ONE * 0.06 * s, 8)
		face(key("", "ffffff", 0.2), [Vector3(0.02, 0.17, 0.092 * q) * s, Vector3(0.10, 0.16, 0.092 * q) * s, Vector3(0.10, -0.15, 0.092 * q) * s, Vector3(0.02, -0.16, 0.092 * q) * s], [Vector3(0, 0, q)], [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO], [])

# ------------------------------------------------------------ rooms

func paint(q: Array) -> String:          # [texture, colour, size, glow]
	return key(q[0], q[1] if q.size() > 1 else "ffffff", q[3] if q.size() > 3 else 0.0)

## A wall with openings, darker towards its edges.
func wall(o: Vector3, U: Vector3, w: float, h: float, cut: Array, st: Dictionary, sloped: bool) -> void:
	var V := Vector3.UP
	var low: Array = st.low if st.has("low") and not sloped else []
	var high: Array = st.high if st.has("high") and not sloped else []
	var a: float = low[0] if low.size() > 0 else 0.0
	var b: float = h - high[0] if high.size() > 0 else h
	var xs := [0.0, w / 2, w]
	var ys := [0.0, a, b, h, h / 2]
	for q in cut:
		xs.append(clampf(q[0], 0, w))
		xs.append(clampf(q[1], 0, w))
		ys.append(clampf(q[2], 0, h))
		ys.append(clampf(q[3], 0, h))
	xs.sort()
	ys.sort()
	for j in ys.size() - 1:
		var y0: float = ys[j]
		var y1: float = ys[j + 1]
		if y1 - y0 < 0.002:
			continue
		var my := (y0 + y1) / 2
		var t: Array = low.slice(1) if my < a else (high.slice(1) if my > b else st.wall)
		var from := 0.0 if my < a else (b if my > b else a)
		var tall := a if my < a else (h - b if my > b else b - a)
		var k := paint(t)
		var s: float = t[2] if t.size() > 2 else 0.35
		for i in xs.size() - 1:
			var x0: float = xs[i]
			var x1: float = xs[i + 1]
			if x1 - x0 < 0.002:
				continue
			var mx := (x0 + x1) / 2
			var open := false
			for q in cut:
				if mx > q[0] and mx < q[1] and my > q[2] and my < q[3]:
					open = true
			if open:
				continue
			var ua := Vector2(x0 * s, -y0 * s)
			var ub := Vector2(x1 * s, -y1 * s)
			if s < 0:                         # a picture band that fits the height exactly
				var kx := 1.0 / (tall * -s)
				var n := maxf(1.0, roundf(w * kx)) / w
				ua = Vector2(x0 * n, 1.0 - (y0 - from) / tall)
				ub = Vector2(x1 * n, 1.0 - (y1 - from) / tall)
			var e := func(x: float, y: float) -> Vector2: return Vector2(minf(x, w - x), minf(y, h - y)) / 1.5
			quad(k, o + U * x0 + V * y0, U * (x1 - x0), V * (y1 - y0), ua, ub, [e.call(x0, y0), e.call(x1, y0), e.call(x1, y1), e.call(x0, y1)])
	# the rails between the bands
	if st.has("trim") and not sloped:
		var tk := paint(st.trim)
		var n := U.cross(V)
		var yaw := atan2(n.x, n.z)
		for q in [[0.10, 0.20, 0.10], [a, 0.12, 0.10], [b, 0.14, 0.12], [h - 0.10, 0.20, 0.18]]:
			if (q[0] == a and low.is_empty()) or (q[0] == b and high.is_empty()):
				continue
			var from := 0.0
			var ends := cut.filter(func(c): return c[2] < q[0] + 0.05 and c[3] > q[0] - 0.05)
			ends.sort_custom(func(x, y): return x[0] < y[0])
			for c in ends + [[w, w, 0, 0]]:
				if c[0] - from > 0.05:
					box(tk, o + U * ((from + c[0]) / 2) + V * q[0] + n * (q[2] / 2), Vector3(c[0] - from, q[1], q[2]), 0.6, yaw)
				from = c[1]

static func bow(kind: String, t: float) -> Vector2:          # the line of an arch: x -1..1, y 0..1
	match kind:
		"point":
			var x := 2.0 * t - 1.0
			return Vector2(x, sqrt(maxf(0.0, 4.0 - pow(absf(x) + 1.0, 2))) / 1.732)
		"step":
			var x := 2.0 * t - 1.0
			return Vector2(x, minf(1.0, (1.0 - absf(x)) * 1.9))
	return Vector2(-cos(PI * t), sin(PI * t))

## The opening between two rooms, with a frame on both sides.
func doorway(q: Dictionary) -> void:
	var st: Dictionary = q.st
	var ax: bool = q.ax                     # true: you walk through it along x
	var F := Vector3(1, 0, 0) if ax else Vector3(0, 0, 1)
	var S := Vector3(0, 0, 1) if ax else Vector3(1, 0, 0)
	var c: Vector3 = q.c
	var w: float = q.w
	var h: float = q.h
	var fk := paint(st.frame if st.has("frame") else st.trim)
	var ft := paint(st.floor)
	var us: float = st.floor[2] if st.floor.size() > 2 else 0.35
	quad(ft, c - F * (T / 2) + S * (w / 2) if ax else c + F * (T / 2) - S * (w / 2), (F * T) if ax else (S * w), (-S * w) if ax else (-F * T), Vector2.ZERO, Vector2(1, w) * us if ax else Vector2(w, 1) * us)
	var kind: String = st.get("arch", "flat")
	var rise := 0.0 if kind == "flat" else minf(w * (0.5 if kind == "round" else 0.62), h - 1.7)
	for s in [-1.0, 1.0]:
		var p: Vector3 = c + S * s * w / 2
		var U := F * T
		quad(fk, p - U / 2 if (S * -s).dot(U.cross(Vector3.UP)) > 0 else p + U / 2, U if (S * -s).dot(U.cross(Vector3.UP)) > 0 else -U, Vector3(0, h - rise, 0), Vector2(0, (h - rise) * 0.5), Vector2(0.5, 0))
	if kind == "flat":
		face(fk, [c - F * T / 2 - S * w / 2 + Vector3(0, h, 0), c + F * T / 2 - S * w / 2 + Vector3(0, h, 0), c + F * T / 2 + S * w / 2 + Vector3(0, h, 0), c - F * T / 2 + S * w / 2 + Vector3(0, h, 0)], [Vector3.DOWN], [Vector2.ZERO, Vector2(.5, 0), Vector2(.5, w * .5), Vector2(0, w * .5)], [])
	else:
		var N := 14
		for i in N:
			var a := bow(kind, float(i) / N)
			var b := bow(kind, float(i + 1) / N)
			var y0 := h - rise + a.y * rise
			var y1 := h - rise + b.y * rise
			var A := c + S * a.x * w / 2 + Vector3(0, y0, 0)
			var B := c + S * b.x * w / 2 + Vector3(0, y1, 0)
			var dn := (S * (a.x + b.x) * -0.5 + Vector3(0, -(a.y + b.y) * 0.5 - 0.05, 0)).normalized()
			face(fk, [A - F * T / 2, A + F * T / 2, B + F * T / 2, B - F * T / 2], [dn], [Vector2(0, i * .2), Vector2(.5, i * .2), Vector2(.5, i * .2 + .2), Vector2(0, i * .2 + .2)], [])
			for s in [-1.0, 1.0]:
				var o: Vector3 = F * s * (T / 2 + 0.001)
				var hh := Vector3(0, h, 0)
				face(fk, [A + o, B + o, c + S * b.x * w / 2 + hh + o, c + S * a.x * w / 2 + hh + o], [F * s], [Vector2(a.x * w / 2, -y0) * .5, Vector2(b.x * w / 2, -y1) * .5, Vector2(b.x * w / 2, -h) * .5, Vector2(a.x * w / 2, -h) * .5], [])
				# the raised band that follows the arch
				var g0: float = 1.0 + 0.36 / w
				var P := func(v: Vector2, k: float, d: float) -> Vector3: return c + S * v.x * k * w / 2 + Vector3(0, h - rise + v.y * rise * k, 0) + F * s * (T / 2 + d)
				face(fk, [P.call(a, 1.0, .12), P.call(b, 1.0, .12), P.call(b, g0, .12), P.call(a, g0, .12)], [F * s], [Vector2(0, i * .2), Vector2(0, i * .2 + .2), Vector2(.1, i * .2 + .2), Vector2(.1, i * .2)], [])
				face(fk, [P.call(a, g0, .12), P.call(b, g0, .12), P.call(b, g0, 0.0), P.call(a, g0, 0.0)], [-dn], [Vector2(0, i * .2), Vector2(0, i * .2 + .2), Vector2(.1, i * .2 + .2), Vector2(.1, i * .2)], [])
				face(fk, [P.call(a, 1.0, .12), P.call(b, 1.0, .12), P.call(b, 1.0, 0.0), P.call(a, 1.0, 0.0)], [dn], [Vector2(0, i * .2), Vector2(0, i * .2 + .2), Vector2(.1, i * .2 + .2), Vector2(.1, i * .2)], [])
	for s in [-1.0, 1.0]:
		for e in [-1.0, 1.0]:
			box(fk, c + S * e * (w / 2 + 0.13) + F * s * (T / 2 + 0.07) + Vector3(0, (h - rise) / 2, 0), Vector3(0.14, h - rise, 0.26) if ax else Vector3(0.26, h - rise, 0.14), 0.6)
		if kind == "flat":
			box(fk, c + F * s * (T / 2 + 0.09) + Vector3(0, h + 0.17, 0), Vector3(0.18, 0.34, w + 0.8) if ax else Vector3(w + 0.8, 0.34, 0.18), 0.6)
	plat(c.x, c.z, T / 2 + 0.25 if ax else w / 2 + 0.05, w / 2 + 0.05 if ax else T / 2 + 0.25, 0, c.y, c.y)

func floor_of(r: Dictionary, x: float, z: float) -> float:
	if r.ya == r.yb:
		return r.ya
	return lerpf(r.ya, r.yb, clampf((z - r.z0) / (r.z1 - r.z0), 0, 1))

func room_at(x: float, z: float) -> Dictionary:
	for r in rooms:
		if x >= r.x0 - T / 2 and x <= r.x1 + T / 2 and z >= r.z0 - T / 2 and z <= r.z1 + T / 2:
			return r
	return {}

func ceiling_at(p: Vector3) -> float:
	var r := room_at(p.x - AT.x, p.z - AT.z)
	return AT.y + floor_of(r, p.x - AT.x, p.z - AT.z) + r.h if not r.is_empty() else p.y + 3.0

func cut_doors() -> void:
	for d in plan.doors:
		var x := float(d[0])
		var z := float(d[1])
		var hit := []
		var ax := false
		for r in rooms:
			var in_x: bool = x > r.x0 and x < r.x1
			var in_z: bool = z > r.z0 and z < r.z1
			for q in [["n", in_x and absf(z + T / 2 - r.z0) < 0.05], ["s", in_x and absf(z - T / 2 - r.z1) < 0.05], ["w", in_z and absf(x + T / 2 - r.x0) < 0.05], ["e", in_z and absf(x - T / 2 - r.x1) < 0.05]]:
				if q[1]:
					hit.append([r, q[0]])
					ax = q[0] in ["w", "e"]
		if hit.size() != 2 and not (hit.size() == 1 and d.size() > 4 and d[4] == "out"):
			push_error("HALL %s: door %s joins %d rooms" % [g.id, d, hit.size()])
			continue
		var y := floor_of(hit[0][0], x, z)
		if hit.size() == 2 and absf(y - floor_of(hit[1][0], x, z)) > 0.05:
			push_error("HALL %s: a step in door %s: %s and %s" % [g.id, d, y, floor_of(hit[1][0], x, z)])
		var st: Dictionary = hit[0][0].st if hit.size() == 1 or hit[0][0].ya == hit[0][0].yb else hit[1][0].st
		var q := {"c": Vector3(x, y, z), "w": float(d[2]), "h": float(d[3]), "ax": ax, "st": st, "kind": d[4] if d.size() > 4 else "", "sides": hit}
		holes.append(q)
		for m in hit:
			var r: Dictionary = m[0]
			var at: float = {"n": x - r.x0, "s": r.x1 - x, "w": r.z1 - z, "e": z - r.z0}[m[1]]
			r.cut[m[1]].append([at - q.w / 2, at + q.w / 2, y - r.lo - (0.0 if r.ya == r.yb else 0.0), y - r.lo + q.h])

func build_room(r: Dictionary) -> void:
	var st: Dictionary = r.st
	var x0: float = r.x0
	var x1: float = r.x1
	var z0: float = r.z0
	var z1: float = r.z1
	var W := x1 - x0
	var D := z1 - z0
	var sl: bool = r.ya != r.yb
	var top: float = r.hi + r.h
	var tall: float = top - r.lo
	wall(Vector3(x0, r.lo, z0), Vector3.RIGHT, W, tall, r.cut.n, st, sl)
	wall(Vector3(x1, r.lo, z1), Vector3.LEFT, W, tall, r.cut.s, st, sl)
	wall(Vector3(x0, r.lo, z1), Vector3.FORWARD, D, tall, r.cut.w, st, sl)
	wall(Vector3(x1, r.lo, z0), Vector3.BACK, D, tall, r.cut.e, st, sl)
	var fk := paint(st.floor)
	var fs: float = st.floor[2] if st.floor.size() > 2 else 0.35
	var ck := paint(st.ceil)
	var cs: float = st.ceil[2] if st.ceil.size() > 2 else 0.35
	if sl:
		var n := int(roundf(absf(r.yb - r.ya) / 0.2))
		var d := D / n
		for i in n:
			var y: float = lerpf(r.ya, r.yb, (i + (1.0 if r.yb > r.ya else 0.0)) / n)
			box(fk, Vector3((x0 + x1) / 2, y - 0.4, z0 + d * (i + 0.5)), Vector3(W, 0.8, d), fs)
		face(ck, [Vector3(x0, r.ya + r.h, z0), Vector3(x1, r.ya + r.h, z0), Vector3(x1, r.yb + r.h, z1), Vector3(x0, r.yb + r.h, z1)], [Vector3.DOWN], [Vector2.ZERO, Vector2(W, 0) * cs, Vector2(W, D) * cs, Vector2(0, D) * cs], [])
		plat((x0 + x1) / 2, (z0 + z1) / 2, W / 2 + 0.02, D / 2 + 0.02, 0, r.yb, r.ya)
	else:
		for i in 2:                    # floor in four pieces, darker at the walls
			for j in 2:
				var o := Vector3(x0 + W / 2 * i, r.ya, z1 - D / 2 * j)
				var a := Vector2(float(i), float(j))
				var e := func(p: float, q: float) -> Vector2: return Vector2(minf(p, 2 - p) * W / 2, minf(q, 2 - q) * D / 2) / 1.3
				quad(fk, o, Vector3(W / 2, 0, 0), Vector3(0, 0, -D / 2), Vector2(W / 2 * i, -D / 2 * j) * fs, Vector2(W / 2 * (i + 1), -D / 2 * (j + 1)) * fs, [e.call(a.x, a.y), e.call(a.x + 1, a.y), e.call(a.x + 1, a.y + 1), e.call(a.x, a.y + 1)])
		plat((x0 + x1) / 2, (z0 + z1) / 2, W / 2 + 0.02, D / 2 + 0.02, 0, r.ya, r.ya)
		roof(r, W, D, top, ck, cs)
	# solid walls around the openings
	for q in [["n", (x0 + x1) / 2, z0 - T / 2, W, 1.0, true], ["s", (x0 + x1) / 2, z1 + T / 2, W, -1.0, true], ["w", x0 - T / 2, (z0 + z1) / 2, D, -1.0, false], ["e", x1 + T / 2, (z0 + z1) / 2, D, 1.0, false]]:
		var from := -T
		var cuts: Array = r.cut[q[0]].duplicate()
		cuts.sort_custom(func(a, b): return a[0] < b[0])
		for c in cuts + [[q[3] + T, 0, 0, 0]]:
			var mid: float = ((from + c[0]) / 2 - q[3] / 2) * q[4]
			var half: float = (c[0] - from) / 2
			if q[5]:
				solid(q[1] + mid, q[2], half, T / 2, r.lo - 3, top + 6)
			else:
				solid(q[1], q[2] + mid, T / 2, half, r.lo - 3, top + 6)
			from = c[1]

func roof(r: Dictionary, W: float, D: float, top: float, ck: String, cs: float) -> void:
	var st: Dictionary = r.st
	var tk := paint(st.beam if st.has("beam") else st.trim)
	var x0: float = r.x0
	var z0: float = r.z0
	var c := Vector3((r.x0 + r.x1) / 2, top, (r.z0 + r.z1) / 2)
	var kind: String = r.roof
	if kind == "sky":
		return
	if kind in ["flat", "beams", "coffer"]:
		for i in 2:
			for j in 2:
				var e := func(p: float, q: float) -> Vector2: return Vector2(minf(p, 2 - p) * W / 2, minf(q, 2 - q) * D / 2) / 1.6
				quad(ck, Vector3(x0 + W / 2 * i, top, z0 + D / 2 * j), Vector3(W / 2, 0, 0), Vector3(0, 0, D / 2), Vector2(W / 2 * i, D / 2 * j) * cs, Vector2(W / 2 * (i + 1), D / 2 * (j + 1)) * cs, [e.call(i, j), e.call(i + 1, j), e.call(i + 1, j + 1), e.call(i, j + 1)])
		if kind != "flat":
			var n := maxi(2, int(D / 2.4))
			for i in range(0, n + 1):
				box(tk, Vector3(c.x, top - 0.17, z0 + 0.15 + (D - 0.3) * i / n), Vector3(W, 0.34, 0.30), 0.6)
		if kind == "coffer":
			var n := maxi(2, int(W / 2.4))
			for i in range(0, n + 1):
				box(tk, Vector3(x0 + 0.15 + (W - 0.3) * i / n, top - 0.15, c.z), Vector3(0.30, 0.30, D), 0.6)
		return
	if kind == "dome":
		var R := minf(W, D) / 2 - 0.25
		var N := 32
		for i in N:
			var a := TAU * i / N
			var b := TAU * (i + 1) / N
			var A := Vector3(cos(a), 0, sin(a))
			var B := Vector3(cos(b), 0, sin(b))
			var edge := func(v: Vector3) -> Vector3: return v * minf(W / 2 / maxf(0.0001, absf(v.x)), D / 2 / maxf(0.0001, absf(v.z)))
			var P := [c + A * R, c + B * R, c + edge.call(B), c + edge.call(A)]
			face(paint(st.wall), P, [Vector3.DOWN], P.map(func(p): return Vector2(p.x, p.z) * 0.35), [])
			var ys := [0.0, 0.7]
			face(tk, [c + A * R, c + B * R, c + B * R + Vector3(0, 0.7, 0), c + A * R + Vector3(0, 0.7, 0)], [-A, -B, -B, -A], [Vector2(i, 0), Vector2(i + 1, 0), Vector2(i + 1, 1), Vector2(i, 1)], [])
			for j in 8:
				var t0 := PI / 2 * j / 8
				var t1 := PI / 2 * (j + 1) / 8
				var f := func(v: Vector3, t: float) -> Vector3: return c + Vector3(0, 0.7, 0) + v * R * cos(t) + Vector3(0, R * 0.92 * sin(t), 0)
				var u := func(v: Vector3, t: float) -> Vector2: return Vector2(0.5, 0.5) + Vector2(v.x, v.z) * 0.5 * st.dome[2] * (1.0 - t / (PI / 2))
				var m := func(v: Vector3, t: float) -> Vector3: return -(v * cos(t) + Vector3(0, sin(t), 0))
				face(paint(st.dome), [f.call(A, t0), f.call(B, t0), f.call(B, t1), f.call(A, t1)], [m.call(A, t0), m.call(B, t0), m.call(B, t1), m.call(A, t1)], [u.call(A, t0), u.call(B, t0), u.call(B, t1), u.call(A, t1)], [])
		lathe(tk, c + Vector3(0, 0.62, 0), [[R, 0.0], [R - 0.22, 0.04], [R - 0.22, 0.18], [R, 0.22]], 32, Vector2(8, 1), false, Basis.IDENTITY)
		return
	# roofs that follow the long side: round, pointed or like a tent
	var along := D >= W
	var L := D if along else W
	var a2 := (W if along else D) / 2
	var S := Vector3.RIGHT if along else Vector3.BACK
	var F := Vector3.BACK if along else Vector3.RIGHT
	var rise: float = st.get("rise", a2 * (0.8 if kind == "gable" else 0.62))
	var pts := []
	if kind == "gable":
		pts = [Vector2(-1, 0), Vector2(0, 1), Vector2(1, 0)]
	else:
		for i in 17:
			pts.append(bow("point" if kind == "point" else "round", i / 16.0))
	var at := func(v: Vector2, l: float, k := 1.0) -> Vector3: return c + S * v.x * a2 * k + Vector3(0, v.y * rise * k, 0) + F * l
	var run := 0.0
	for i in pts.size() - 1:
		var A: Vector2 = pts[i]
		var B: Vector2 = pts[i + 1]
		var len := Vector2((B.x - A.x) * a2, (B.y - A.y) * rise).length()
		var nn := func(v: Vector2) -> Vector3: return (S * -v.x / a2 + Vector3(0, -v.y / rise, 0)).normalized()
		var fl := (S * (B.y - A.y) * rise + Vector3(0, -(B.x - A.x) * a2, 0)).normalized()
		var ns := [nn.call(A), nn.call(A), nn.call(B), nn.call(B)] if kind != "gable" else [fl]
		face(ck, [at.call(A, -L / 2), at.call(A, L / 2), at.call(B, L / 2), at.call(B, -L / 2)], ns, [Vector2(0, run) * cs, Vector2(L, run) * cs, Vector2(L, run + len) * cs, Vector2(0, run + len) * cs], [])
		run += len
		for s in [-1.0, 1.0]:            # the wall above the wall
			var q := [at.call(A, s * L / 2), at.call(B, s * L / 2), at.call(Vector2(B.x, 0), s * L / 2), at.call(Vector2(A.x, 0), s * L / 2)]
			var ws: float = absf(st.wall[2]) if st.wall.size() > 2 and st.wall[2] > 0 else 0.35
			face(paint(st.get("gable", st.wall)), q, [F * -s], q.map(func(p): return Vector2((p - c).dot(S), -p.y) * ws), [])
	var n := maxi(2, int(L / (2.6 if kind == "gable" else 3.6)))
	for i in n + 1:
		var l := -L / 2 + 0.16 + (L - 0.32) * i / n
		for j in pts.size() - 1:
			bar(tk, at.call(pts[j], l, 0.985), at.call(pts[j + 1], l, 0.985), 0.28, 0.24, 0.6)
		if kind == "gable" and st.get("ties", true):
			bar(tk, at.call(Vector2(-1, 0.0), l) + Vector3(0, 0.05, 0), at.call(Vector2(1, 0.0), l) + Vector3(0, 0.05, 0), 0.26, 0.30, 0.6)
			bar(tk, at.call(Vector2(0, 0.0), l), at.call(Vector2(0, 1.0), l), 0.20, 0.20, 0.6)
			for s in [-1.0, 1.0]:
				bar(tk, at.call(Vector2(s * 0.5, 0.0), l), at.call(Vector2(s * 0.28, 0.72), l), 0.16, 0.16, 0.6)
	if kind == "gable":
		bar(tk, at.call(Vector2(0, 0.97), -L / 2), at.call(Vector2(0, 0.97), L / 2), 0.3, 0.3, 0.6)

# ------------------------------------------------------------ putting it together

func build() -> void:
	made = true
	flames = SurfaceTool.new()
	flames.begin(Mesh.PRIMITIVE_TRIANGLES)
	cut_doors()
	for r in rooms:
		build_room(r)
	for q in holes:
		doorway(q)
	deco = Plans.new()
	deco.h = self
	deco.call(g.id)
	riddle()
	treasure()
	for i in plan.coins.size():
		if not i in H.got:
			var c: Array = plan.coins[i]
			var m: MeshInstance3D = g.thing("coin_up", AT + Vector3(c[0], ground(c[0], c[1]) + 0.55, c[1]), 1.0)
			m.material_override = g.spin_mat
			coins.append([m, i])
	way_out()
	finish(self)

## The height of the floor (or of a stage on it).
func ground(x: float, z: float) -> float:
	var r := room_at(x, z)
	return g.top(AT + Vector3(x, (floor_of(r, x, z) if not r.is_empty() else 0.0) + 1.1, z)) - AT.y

func surface(n: String) -> Texture2D:
	if n == "":
		return g.white_tex()
	if n.begins_with("photo:"):
		return load("res://art2d/photo_%s.jpg" % n.substr(6))
	return g.tex(n)

func mat(k: String) -> ShaderMaterial:
	if not mats.has(k):
		if not ao:
			var im := Image.create(32, 32, false, Image.FORMAT_RGB8)
			for y in 32:
				for x in 32:
					var v := (0.44 + 0.56 * smoothstep(0.0, 1.0, x / 31.0)) * (0.44 + 0.56 * smoothstep(0.0, 1.0, y / 31.0))
					im.set_pixel(x, y, Color(v, v, v))
			ao = ImageTexture.create_from_image(im)
		var a := k.split("|")
		var m := ShaderMaterial.new()
		m.shader = g.paint_shader
		g.keep(m)
		m.set_shader_parameter("tex", surface(a[0]))
		m.set_shader_parameter("tint", Color(a[1]))
		m.set_shader_parameter("ao", ao)
		m.set_shader_parameter("useao", 1.0)
		if float(a[2]) > 0:
			m.set_shader_parameter("lit", float(a[2]))
			m.set_shader_parameter("bumpy", 0.0)
		mats[k] = m
	return mats[k]

func finish(to: Node3D, at := AT) -> void:
	for k in bag:
		var b: Array = bag[k]
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = b[0]
		a[Mesh.ARRAY_NORMAL] = b[1]
		a[Mesh.ARRAY_TEX_UV] = b[2]
		a[Mesh.ARRAY_TEX_UV2] = b[3]
		a[Mesh.ARRAY_INDEX] = b[4]
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		var mi := MeshInstance3D.new()
		mi.mesh = m
		mi.material_override = mat(k)
		mi.position = at
		to.add_child(mi)
	bag = {}
	var fm := flames.commit()
	if fm and fm.get_surface_count() > 0:
		var mi := MeshInstance3D.new()
		mi.mesh = fm
		mi.material_override = g.flame_mat()
		mi.position = at
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		to.add_child(mi)
	flames = SurfaceTool.new()
	flames.begin(Mesh.PRIMITIVE_TRIANGLES)

## Something that moves by itself; draw it around the origin with the same tools.
func loose(at: Vector3, draw: Callable, kind := "", num := 1.0) -> Node3D:
	var keep := bag
	var kf := flames
	bag = {}
	flames = SurfaceTool.new()
	flames.begin(Mesh.PRIMITIVE_TRIANGLES)
	draw.call()
	var n := Node3D.new()
	add_child(n)
	n.position = AT + at
	finish(n, Vector3.ZERO)
	bag = keep
	flames = kf
	if kind != "":
		movers.append([n, kind, n.position, num])
	return n

# ------------------------------------------------------------ things to do

func use_spot(at: Vector3, r: float, tip: String, act: Callable, live := Callable()) -> Dictionary:
	var s := {"p": AT + at, "r": r, "tip": tip, "do": act, "live": live}
	spots.append(s)
	return s

## A reading desk with a true story about the place.
func note(x: float, z: float, yaw: float, head: String, text: String) -> void:
	var y := ground(x, z)
	var B := Basis(Vector3.UP, yaw)
	var o := Vector3(x, y, z)
	var m := key("darkwood")
	lathe(m, o, [[0.26, 0.0], [0.26, 0.06], [0.07, 0.14], [0.05, 0.9]], 10)
	bar_box(m, o + Vector3(0, 0.98, 0), B * Basis(Vector3.RIGHT, 0.55), Vector3(0.66, 0.05, 0.46), 0.8)
	bar_box(key("", "f3e4bf"), o + Vector3(0, 1.015, 0) + B * Vector3(0, 0, 0.0), B * Basis(Vector3.RIGHT, 0.55), Vector3(0.52, 0.03, 0.36), 1.0)
	for i in 4:
		bar_box(key("", "6a4a34"), o + B * Vector3(-0.02, 1.035 - 0.036 * (i - 1.5) - 0.0, 0.068 * (i - 1.5)), B * Basis(Vector3.RIGHT, 0.55), Vector3(0.38 - 0.08 * (i % 2), 0.02, 0.018), 1.0)
	post(x, z, 0.3, y, y + 1.1)
	var i := spots.size()
	var mark := {"n": null}          # in a box, because it will be gone one day
	if not head in H.read:
		mark.n = loose(o + Vector3(0, 1.75, 0), func():      # a little open book turning in the air
			for s in [-1.0, 1.0]:
				bar_box(key("", "fff4d0", 0.5), Vector3(s * 0.13, 0.0, 0), Basis(Vector3.BACK, s * 0.35), Vector3(0.27, 0.05, 0.36), 1.0)
				bar_box(key("", "c8402f", 0.3), Vector3(s * 0.135, -0.035, 0), Basis(Vector3.BACK, s * 0.35), Vector3(0.31, 0.03, 0.42), 1.0)
				for u in 3:
					bar_box(key("", "8a6a4a"), Vector3(s * 0.13, 0.028, -0.10 + u * 0.10), Basis(Vector3.BACK, s * 0.35), Vector3(0.18, 0.01, 0.02), 1.0), "turn")
	use_spot(o, 1.9, "read about %s" % head, func():
		g.hud.say(text, 5.0 + text.length() * 0.05, head)
		Game.play("click")
		if not head in H.read:
			H.read.append(head)
			g.earn(5, 0)
			g.list_todo()
			Game.save_game()
			if is_instance_valid(mark.n):
				movers = movers.filter(func(q): return q[0] != mark.n)
				g.burst(mark.n.position, 14, Color(2, 1.7, 0.7), 2)
				mark.n.queue_free()).head = head

func riddle() -> void:
	var Q: Dictionary = plan.riddle
	# the last door
	for q in holes:
		if q.kind == "gate":
			var st: Array = plan.gate
			var c: Vector3 = q.c
			var w: float = q.w
			var hh: float = q.h
			var n := loose(c, func():
				var k := paint(st)
				var z := Vector3(0.34, hh, w) if q.ax else Vector3(w, hh, 0.34)
				box(k, Vector3(0, hh / 2, 0), z, 0.0001)
				for s in [-1.0, 1.0]:
					pic(k, Vector3(0.18 * s, hh / 2, 0) if q.ax else Vector3(0, hh / 2, 0.18 * s), (PI / 2 * s) if q.ax else (0.0 if s > 0 else PI), w, hh))
			gate = {"n": n, "c": c, "h": hh, "ax": q.ax, "w": w}
			if H.open:
				n.position.y -= hh + 0.3
			else:
				solid(c.x, c.z, 0.3 if q.ax else w / 2, w / 2 if q.ax else 0.3, c.y - 2, c.y + hh)
				var b: Array = g.boxes[Vector2i(int(floor((AT.x + c.x) / 12)), int(floor((AT.z + c.z) / 12)))]
				gate.s = b[b.size() - 1]
				var toward: Vector3 = Vector3(signf(rooms[0].x0 - c.x), 0, 0) if q.ax else Vector3(0, 0, 1)
				use_spot(c + toward * 0.9, 1.8, "try the door", func(): g.hud.say(Q.shut if not g.is_night else "Old words on the door: \"%s\"" % Q.help, 4.0 if not g.is_night else 9.0); Game.play("thud"), func(): return not H.open)
	for i in Q.at.size():
		var a: Array = Q.at[i]
		var o := Vector3(a[0], ground(a[0], a[1]), a[1])
		var part := {"i": i, "p": o, "on": H.open or (i in H.done), "n": null}
		parts.append(part)
		match Q.kind:
			"fires":
				var m := paint(Q.look)
				lathe(m, o, [[0.42, 0.0], [0.42, 0.10], [0.16, 0.22], [0.12, 0.62], [0.24, 0.74], [0.50, 0.96], [0.56, 1.08], [0.46, 1.08], [0.0, 0.92]], 16, Vector2(2, 1))
				post(o.x, o.z, 0.45, o.y, o.y + 1.0)
				if part.on:
					fire_on(part)
				else:
					part.n = g.thing("i_orb", AT + o + Vector3(0, 2.0, 0), 0.5)
					movers.append([part.n, "bob", part.n.position, 1.0])
				use_spot(o, 2.0, Q.tip, func(): light(part), func(): return not part.on)
			"find":
				if not part.on:
					part.n = g.thing(Q.item, AT + o + Vector3(0, 1.0 + (a[2] if a.size() > 2 else 0.0), 0), Q.get("size", 1.2))
					g.shine(part.n, Color(Q.get("glow", "ffd76a")), 0.8)
					movers.append([part.n, "turn", part.n.position, 1.0])
				use_spot(o, 2.2, Q.tip, func(): found(part), func(): return not part.on)
			"order":
				lathe(paint(Q.look), o, [[0.46, 0.0], [0.46, 0.14], [0.30, 0.24], [0.26, 0.80], [0.42, 0.92], [0.42, 1.02], [0.0, 1.02]], 16, Vector2(2, 1))
				post(o.x, o.z, 0.46, o.y, o.y + 1.0)
				var col: String = Q.colors[i]
				var size: float = Q.sizes[i] if Q.has("sizes") else 1.0
				part.n = loose(o + Vector3(0, 1.04, 0), func(): deco.call("part_" + g.id, i, key("", col), size), "pulse", i)
				part.c = col
				if part.on:
					glow_on(part)
				use_spot(o, 2.0, Q.tip % Q.names[i], func(): ring(part), func(): return not H.open and not part.on)

func fire_on(part: Dictionary) -> void:
	part.on = true
	var c: String = plan.riddle.get("flame", "ff9a3a")
	loose(part.p + Vector3(0, 1.12, 0), func(): flame(Vector3.ZERO, 2.2))
	lamp(part.p + Vector3(0, 2.0, 0), c, 13.0, 2.3)

func glow_on(part: Dictionary) -> void:
	part.on = true
	part.l = {"p": AT + part.p + Vector3(0, 1.8, 0), "c": Color(part.c), "r": 8.0, "k": 2.4, "on": -1.0, "s": 0.0}
	g.lamps.append(part.l)
	g.shine(part.n, Color(part.c), 1.0)

func light(part: Dictionary) -> void:
	if is_instance_valid(part.n):
		movers = movers.filter(func(q): return q[0] != part.n)
		part.n.queue_free()
	fire_on(part)
	Game.play("magic", 1.2)
	g.burst(AT + part.p + Vector3(0, 1.4, 0), 34, Color(2.2, 1.2, 0.4), 4)
	step(part)

func found(part: Dictionary) -> void:
	part.on = true
	movers = movers.filter(func(q): return q[0] != part.n)
	g.burst(part.n.position, 26, Color(2, 1.7, 0.7), 4)
	part.n.queue_free()
	Game.play("pickup", 1.0 + 0.15 * H.done.size())
	step(part)

func ring(part: Dictionary) -> void:
	var Q: Dictionary = plan.riddle
	if Q.order[step_i] != part.i:
		Game.play("thud")
		g.hud.say(Q.wrong, 3.6)
		for p in parts:
			if p.on:
				p.on = false
				g.lamps.erase(p.l)
				for c in p.n.get_children().slice(-3):
					c.queue_free()
		step_i = 0
		H.done.clear()
		g.aim_goal()
		return
	step_i += 1
	glow_on(part)
	Game.play("chime", 0.75 + 0.18 * step_i)
	g.burst(AT + part.p + Vector3(0, 1.5, 0), 22, Color(part.c) * 1.8, 3)
	step(part)

func step(part: Dictionary) -> void:
	H.done.append(part.i)
	Game.save_game()
	g.aim_goal()
	if H.done.size() >= parts.size():
		open_gate()
	else:
		g.hud.say(plan.riddle.more % (parts.size() - H.done.size()), 3.0)

## The last door sinks into the floor while everybody watches.
func open_gate() -> void:
	H.open = true
	Game.save_game()
	g.busy = true
	g.hud.hint = ""
	await get_tree().create_timer(0.7).timeout
	var c: Vector3 = AT + gate.c
	var side: Vector3 = Vector3(signf(rooms[0].x0 - gate.c.x), 0, 0) if gate.ax else Vector3(0, 0, 1)
	var back := 6.0
	while back > 2.0 and g.blocked(c + side * back + Vector3(0, 2.0, 0)):
		back -= 0.5
	g.extra_cam = c + side * back + Vector3(0, 2.2, 0)
	g.look_at_ = c + Vector3(0, gate.h * 0.45, 0)
	g.cam.position = g.extra_cam + side * 0.8
	await get_tree().create_timer(0.7).timeout
	Game.play("rumble")
	g.shake = maxf(g.shake, 0.25)
	var tw := create_tween()
	tw.tween_property(gate.n, "position:y", gate.n.position.y - gate.h - 0.3, 2.0).set_trans(Tween.TRANS_SINE)
	await tw.finished
	if gate.has("s"):
		gate.s[5] = -9999.0
		gate.s[6] = -9998.0
	Game.play("win")
	await get_tree().create_timer(0.5).timeout
	g.extra_cam = Vector3.ZERO
	g.orbit(1.0, true)
	g.busy = false
	g.aim_goal()
	g.hud.say(plan.riddle.opened, 4.5)

func treasure() -> void:
	var c: Array = plan.chest
	var o := Vector3(c[0], ground(c[0], c[1]), c[1])
	var n: MeshInstance3D = g.thing("chest", AT + o, 1.3)
	n.rotation.y = c[2] if c.size() > 2 else 0.0
	post(o.x, o.z, 0.8, o.y, o.y + 0.9)
	if not H.prize:
		var gem := {"n": g.thing("i_gem", AT + o + Vector3(0, 1.7, 0), 1.5)}
		g.shine(gem.n, Color("ffd76a"), 0.6)
		movers.append([gem.n, "turn", gem.n.position, 1.0])
		use_spot(o, 2.6, "open the treasure chest", func():
			H.prize = true
			movers = movers.filter(func(q): return q[0] != gem.n)
			gem.n.queue_free()
			g.earn(40, 5)
			Game.save_game()
			Game.play("win")
			g.burst(AT + o + Vector3(0, 1.2, 0), 60, Color(2.2, 1.8, 0.7), 6)
			var k := 0
			for q in Game.data.places.values() if Game.data.get("places") is Dictionary else []:
				k += int(q is Dictionary and q.has("hall") and q.hall.prize)
			g.hud.title("40 COINS AND 5 GEMS", "%s explored. Great buildings: %d of %d" % [plan.title.capitalize(), maxi(1, k), Plans.ALL.size()], 4.0)
			g.aim_goal(), func(): return not H.prize)
	# a quick way back, so nobody has to walk through everything again
	var b: Array = plan.back
	var p: MeshInstance3D = g.thing("portal", AT + Vector3(b[0], ground(b[0], b[1]), b[1]), 0.8)
	p.rotation.y = b[2] if b.size() > 2 else 0.0
	use_spot(Vector3(b[0], ground(b[0], b[1]), b[1]), 2.0, "go straight outside", leave)
	if joined:
		stairs()

## The way down: behind the last door the dangerous halls begin.
func stairs() -> void:
	var b: Array = plan.back
	var r := room_at(b[0], b[1])
	var best := 1e9
	for i in 24:
		for j in 24:
			var x := lerpf(r.x0 + 1.5, r.x1 - 1.5, i / 23.0)
			var z := lerpf(r.z0 + 1.5, r.z1 - 1.5, j / 23.0)
			var q := Vector3(x, ground(x, z), z)
			var far := Vector2(x + b[0] - 2 * float(plan.chest[0]), z - b[1]).length()
			if absf(q.y - r.lo) > 0.1 or Vector2(x - b[0], z - b[1]).length() < 4.4 or Vector2(x - plan.chest[0], z - plan.chest[1]).length() < 3.4:
				continue
			var free := true
			for k in 8:
				var v := AT + q + Vector3(cos(k * PI / 4) * 0.9, 0.1, sin(k * PI / 4) * 0.9)
				free = free and g.push(v, 0.45).distance_to(v) < 0.03
			if free and far < best:
				best = far
				down = q
	if down == Vector3.INF:
		down = Vector3(b[0] + 0.01, ground(b[0], b[1]), b[1] + 3.0)
	loose(down, func():
		var st := key("darkstone", "a8a0c0")
		lathe(st, Vector3.ZERO, [[1.25, 0.0], [1.25, 0.16], [0.95, 0.16], [0.95, 0.03]], 20, Vector2(6, 1))
		disc(key("", "0a0614"), Vector3(0, 0.05, 0), 0.96, 20)
		for i in 5:
			var a := i * 0.5 - 1.0
			box(st, Vector3(sin(a) * 0.62, 0.055 + 0.018 * i, -cos(a) * 0.62), Vector3(0.5, 0.03, 0.26), 0.6, -a))
	var glow := g.thing("i_orb", AT + down + Vector3(0, 1.5, 0), 0.6) as MeshInstance3D
	g.shine(glow, Color(g.Lore.RELICS[g.id].color), 1.2)
	movers.append([glow, "bob", glow.position, 1.0])
	lamp(down + Vector3(0, 1.4, 0), g.Lore.RELICS[g.id].color, 7.0, 1.6)
	use_spot(down, 1.9, "climb down: %s" % g.delve.door[3], func(): g.delve.enter(), func(): return H.open)

## Egypt: from the king's room a painted door leads on to the hidden room.
func star_door() -> void:
	inside = false
	if g.host:
		g.host.queue_free()
		g.host = null
	var from: Vector3 = g.room_from
	await g.enter_room()
	g.room_from = from

func way_out() -> void:
	for q in holes:
		if q.kind == "out":
			use_spot(q.c, 2.2, "go outside", leave)
			var S := Vector3(1, 0, 0)
			var k := paint(plan.leaf)
			solid(q.c.x, q.c.z + 0.35, q.w / 2 + 0.3, 0.2, q.c.y - 2, q.c.y + 5)
			for s in [-1.0, 1.0]:
				box(paint(q.st.get("frame", q.st.trim)), q.c + Vector3(0, q.h / 2, 0.42), Vector3(q.w + 0.1, q.h, 0.05), 0.6)
				pic(k, q.c + Vector3(s * q.w / 4, q.h / 2, 0.38), PI, q.w / 2 - 0.02, q.h, Vector2(0 if s > 0 else 1, 1), Vector2(1 if s > 0 else 0, 0))
				ball(key("", "d8b050"), q.c + Vector3(s * 0.14, 1.15, 0.33), Vector3.ONE * 0.12)
			lamp(q.c + Vector3(0, q.h - 0.3, -1.2), "fff0d0", 5.0, 0.9)

# ------------------------------------------------------------ in, out, every moment

func enter(below := false) -> void:
	g.busy = true
	g.hud.hint = ""
	g.get_off()
	Game.play("thud", 1.3)
	await Game.fade_to(1.0, 0.35)
	g.room_from = door.p
	g.room = "hall"
	inside = true
	if not made:
		build()
	var s: Array = plan.start
	g.pos = AT + Vector3(s[0], ground(s[0], s[1]) + 0.02, s[1])
	if below:
		g.pos = AT + down + Vector3(0, 0.05, 0)
		for k in 8:
			var v := g.pos + Vector3(cos(k * PI / 4), 0, sin(k * PI / 4)) * 1.7 as Vector3
			if g.push(v, 0.4).distance_to(v) < 0.03:
				g.pos = v
				break
	g.vel = Vector3.ZERO
	g.checkpoint = door.p
	g.wield(g.weapon)
	g.cam_yaw = PI if not below else 0.0
	g.cam_pitch = 0.16
	g.hero.heading = g.cam_yaw - PI / 2
	g.hero.rotation.y = g.hero.heading
	if g.host:
		g.host.queue_free()
		g.host = null
	var w: Array = plan.keeper
	if not g.is_night:
		g.host_name = w[0]
		var h = g.Hero3.new()
		g.add_child(h)
		h.setup(w[1], g.person_mat())
		h.roam = true
		h.position = AT + Vector3(w[2], ground(w[2], w[3]), w[3])
		h.heading = -PI / 2
		h.rotation.y = h.heading
		g.host = h
	talk_i = 0
	g.inside(true)
	visible = true
	g.orbit(1.0, true)
	g.aim_goal()
	g.feed_lamps()
	await Game.fade_to(0.0, 0.6)
	if not below:
		g.hud.title(plan.title, plan.sub, 3.2)
	if not H.seen:
		H.seen = true
		Game.save_game()
	g.busy = false

func leave() -> void:
	if g.busy:
		return
	g.busy = true
	g.hud.hint = ""
	Game.play("click", 0.6)
	await Game.fade_to(1.0, 0.35)
	inside = false
	visible = false
	g.room = ""
	g.pos = g.room_from
	g.vel = Vector3.ZERO
	g.cam_yaw = door.yaw
	g.hero.heading = g.cam_yaw - PI / 2
	g.hero.rotation.y = g.hero.heading
	if g.host:
		g.host.queue_free()
		g.host = null
	g.checkpoint = g.pos
	g.inside(false)
	g.wield(g.weapon)
	g.grass_at = Vector3.INF
	g.paint_t = 0
	g.orbit(1.0, true)
	await Game.fade_to(0.0, 0.45)
	g.busy = false
	g.aim_goal()
	g.remember()

func tick(use: bool, dt: float) -> void:
	var up := ceiling_at(g.pos) - 1.75
	if g.pos.y > up and g.vel.y > 0:
		g.pos.y = up
		g.vel.y = 0
	for q in movers:
		if not is_instance_valid(q[0]):
			continue
		match q[1]:
			"turn":
				q[0].rotation.y += dt * 1.2
				q[0].position.y = q[2].y + 0.08 * sin(g.t * 2 + q[2].x)
			"spin": q[0].rotation.y += dt * q[3]
			"wheel": q[0].rotation.z += dt * q[3]
			"bob": q[0].position.y = q[2].y + 0.12 * sin(g.t * 2.4 + q[2].x)
			"swing": q[0].rotation.z = 0.10 * sin(g.t * 1.3 + q[2].z) * q[3]
			"pulse": pass
			"swim":
				var a: float = g.t * 0.35 * (0.6 + 0.12 * fmod(q[3], 4.0)) + q[3] * 1.7
				var R := 3.0 + fmod(q[3], 3.0) * 0.8
				q[0].position = q[2] + Vector3(cos(a) * R, 0.4 * sin(a * 1.7 + q[3]), sin(a) * R)
				q[0].rotation.y = -a - PI / 2
	for q in coins.duplicate():
		if q[0].position.distance_to(g.pos + Vector3(0, 0.5, 0)) < 1.0:
			g.burst(q[0].position, 10, Color(2, 1.6, 0.5), 2)
			g.earn(3, 0)
			Game.play("pickup", 1.3)
			H.got.append(q[1])
			coins.erase(q)
			q[0].queue_free()
			g.list_todo()
	var key_ := "Tap Use" if g.hud.touch else "Press E"
	var tip := ""
	if g.host:
		var d: float = g.host.position.distance_to(g.pos)
		g.host.pose("idle")
		if d < 6:
			g.host.heading = atan2(-(g.pos.z - g.host.position.z), g.pos.x - g.host.position.x)
		g.host.apply(dt)
		if d < 2.0:
			tip = "%s to talk to %s" % [key_, g.host_name]
			if use and not g.busy:
				use = false
				g.hud.say(hint(), 7.0, g.host_name)
	if tip == "" and not g.busy:
		var best = null
		var bd := 99.0
		for s in spots:
			var d: float = s.p.distance_to(g.pos)
			if d > s.r:
				continue
			if s.has("head") and s.head in H.read:      # what has been read gives way to anything new
				d += 1.5
			if d < bd and (not s.live.is_valid() or s.live.call()):
				bd = d
				best = s
		if best:
			tip = "%s to %s" % [key_, best.tip]
			if use:
				best.do.call()
	g.hud.hint = tip if not g.busy else ""

## What to do now, in the words of whoever looks after the building.
func hint() -> String:
	var l: Array = plan.keeper[4]
	talk_i += 1
	if not H.open:
		return plan.riddle.help if talk_i % 2 == 1 else l[(talk_i / 2) % l.size()]
	if not H.prize:
		return "The last door is open! Go and look what is behind it."
	if joined and not g.delve.has("relic") and talk_i % 2 == 0:
		return "There are stairs in the last room. I never go down there. Something growls in the dark, and it guards a lost power."
	return l[talk_i % l.size()]

func advice() -> String:
	if not H.open:
		return plan.riddle.help
	if not H.prize:
		return "The last door is open! Go through it and look for the treasure chest."
	if H.read.size() < spots.filter(func(q): return q.tip.begins_with("read about")).size():
		return "You have the treasure! There are still old stories to read. Look for the little books floating in the air."
	if H.got.size() < plan.coins.size():
		return "You have the treasure! %d coins are still lying around in the rooms." % (plan.coins.size() - H.got.size())
	return "You have found everything in here. Well done!"

func goal() -> String:
	if not H.open:
		return "%s     %s  %d / %d" % [plan.title.capitalize(), plan.riddle.goal, H.done.size(), plan.riddle.at.size()]
	return "%s     %s" % [plan.title.capitalize(), "Find the treasure" if not H.prize else "Explored" if not joined or g.delve.has("relic") else "The stairs lead down into the dark"]

## The little list on the left while you are in here.
func todo() -> Array:
	var tales := spots.filter(func(q): return q.tip.begins_with("read about")).size()
	var l := [[g.hud.icon(plan.riddle.icon), "%s  %d / %d" % [plan.riddle.short, H.done.size() if not H.open else plan.riddle.at.size(), plan.riddle.at.size()], H.open]]
	l.append([g.hud.icon("i_scroll"), "Old stories  %d / %d" % [mini(tales, H.read.size()), tales], H.read.size() >= tales])
	l.append([g.hud.icon("i_coin"), "Coins  %d / %d" % [H.got.size(), plan.coins.size()], H.got.size() >= plan.coins.size()])
	l.append([g.hud.icon("i_gem"), "Treasure", H.prize])
	if joined:
		l.append([g.hud.icon("r_" + g.id), "Lost power, below", g.delve.has("relic")])
	return l

## The floor plan in the corner of the screen.
func draw_plan(o: Control) -> void:
	var x0 := 1e9
	var z0 := 1e9
	var x1 := -1e9
	var z1 := -1e9
	for r in rooms:
		x0 = minf(x0, r.x0)
		z0 = minf(z0, r.z0)
		x1 = maxf(x1, r.x1)
		z1 = maxf(z1, r.z1)
	var k := minf(150.0 / (x1 - x0), 196.0 / (z1 - z0))
	var size := Vector2(x1 - x0, z1 - z0) * k
	var fr := Rect2(o.size.x - size.x - 52, 22, size.x + 28, size.y + 28)
	g.hud.plan_low = fr.end.y + 42.0
	g.frame_pen(o, fr, Color("6b4526"), Color("d8a552"), 14, 4)
	g.frame_pen(o, fr.grow(-6), Color("f6e6c2"), Color("a87a3c"), 9, 2)
	var to := func(x: float, z: float) -> Vector2: return fr.position + Vector2(14, 14) + Vector2(x - x0, z - z0) * k
	var here := room_at(g.pos.x - AT.x, g.pos.z - AT.z)
	for r in rooms:
		var q := Rect2(to.call(r.x0, r.z0), Vector2(r.x1 - r.x0, r.z1 - r.z0) * k)
		o.draw_rect(q, Color("e2b765") if r == here else Color("cfa978"))
		if r.ya != r.yb:
			for i in range(1, 6):
				o.draw_line(q.position + Vector2(0, q.size.y * i / 6), q.position + Vector2(q.size.x, q.size.y * i / 6), Color("8a6238"), 1)
		o.draw_rect(q, Color("5a3a1e"), false, 2)
	for q in holes:
		var c: Vector2 = to.call(q.c.x, q.c.z)
		var s := Vector2(q.w, T + 0.6) * k if not q.ax else Vector2(T + 0.6, q.w) * k
		var col := Color("e2b765")
		if q.kind == "gate" and not H.open:
			col = Color("b8472f")
		elif q.kind == "out":
			col = Color("3f8a4a")
		o.draw_rect(Rect2(c - s / 2, s), col)
	var h: Vector2 = to.call(g.pos.x - AT.x, g.pos.z - AT.z)
	var a := Vector2(sin(g.cam_yaw), cos(g.cam_yaw))
	for q in [[3.0, Color("3b1a10")], [0.0, Color.WHITE]]:
		var e: float = q[0]
		o.draw_colored_polygon(PackedVector2Array([h + a * (9 + e), h + a.rotated(2.5) * (7 + e), h - a * 2, h + a.rotated(-2.5) * (7 + e)]), q[1])
