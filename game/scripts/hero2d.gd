extends Node2D
## The 2D hero: painted parts on a skeleton. Every move is a set of joint angles that blend into each other.
const ART := "res://art2d/"
# lean, head, front arm, front elbow, back arm, back elbow, front thigh, front knee, back thigh, back knee
const POSE := {
	"idle": [3, 0, 10, 26, -8, 22, 11, 10, -10, 8], "guard": [9, -4, 48, 82, 18, 98, 27, 28, -24, 22],
	"up": [8, -10, 128, 40, 60, 50, 62, 82, -12, 42], "fall": [4, 8, 84, 30, 70, 36, 34, 40, -20, 34], "glide": [-3, 4, 166, 10, 34, 30, 16, 34, -14, 26],
	"land": [30, -10, 30, 50, -20, 40, 78, 112, 8, 96], "tuck": [48, 30, 70, 112, 60, 112, 112, 132, 100, 126],
	"crouch": [24, -14, 40, 80, 14, 90, 80, 112, 8, 92], "block": [4, 6, 74, 112, 66, 116, 30, 36, -26, 28],
	"a1w": [-10, 6, -70, 96, 40, 70, 12, 20, -26, 26], "a1": [24, -14, 96, 4, -46, 60, 50, 40, -38, 8],
	"a2w": [26, -16, -20, 30, 30, 80, 40, 60, -20, 34], "a2": [-10, 10, 168, 6, -30, 60, 26, 14, -22, 14],
	"a3w": [18, -8, 150, 60, 60, 60, 60, 100, -14, 24], "a3": [-24, 18, 60, 60, -60, 50, 104, 4, -8, 18],
	"hurt": [-24, -22, 62, 40, 50, 30, 26, 30, -16, 34], "down": [-6, -10, 120, 20, 100, 24, 14, 22, 4, 30],
	"shell": [-8, -12, 104, 92, -20, 70, 30, 22, -26, 16], "coral": [-6, -18, 172, 8, 158, 12, 26, 24, -24, 20],
	"netw": [-18, 8, -130, 20, 60, 50, 12, 22, -34, 40], "net": [28, -16, 100, 6, -40, 40, 56, 48, -40, 8],
	"float": [-6, -26, 42, 14, -46, 12, 14, 30, -4, 42], "win": [-7, -14, 174, 4, -14, 62, 10, 8, -12, 8], "reach": [14, 10, 82, 14, 10, 40, 22, 24, -20, 18]}
var parts := {}
var glows := []
var ang := []
var goal := []
var hip: Node2D
var night := 0.0
var power := 0.0
var face := 1.0
var vel := Vector2.ZERO
var phase := 0.0
var t := 0.0
var spin := 0.0
var scarf: Line2D
var scarf_core: Line2D
var locks := []
var chains := {}
var blade: Line2D
var aura: Sprite2D
var pendant: Sprite2D
var flap_a := 0.0
var grounded := true
var hand_world := Vector2.ZERO
var tip_world := Vector2.ZERO
var arms_back := []

func _ready() -> void:
	ang = POSE["idle"].duplicate()
	goal = ang.duplicate()
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ART + "hero.json"))
	aura = soft(Color(0.2, 0.7, 1, 0), 2.4)
	aura.position = Vector2(0, -105)
	add_child(aura)
	scarf = ribbon(Color("7d1528"), 17)
	scarf_core = ribbon(Color("d8344a"), 7)
	hip = Node2D.new()
	add_child(hip)
	var far := Color(0.62, 0.66, 0.78)
	joint("uarmB", "uarm", hip, meta, far)
	joint("farmB", "farm", parts["uarmB"], meta, far)
	joint("thighB", "thigh", hip, meta, far)
	joint("shinB", "shin", parts["thighB"], meta, far)
	joint("footB", "foot", parts["shinB"], meta, far)
	joint("pack", "pack", hip, meta)
	joint("flap", "flap", hip, meta)
	joint("thighF", "thigh", hip, meta)
	joint("shinF", "shin", parts["thighF"], meta)
	joint("footF", "foot", parts["shinF"], meta)
	joint("torso", "torso", hip, meta)
	joint("head", "head", parts["torso"], meta)
	pendant = Sprite2D.new()
	pendant.texture = load(ART + "i_moon.png")
	pendant.scale = Vector2.ONE * 0.15
	pendant.position = Vector2(11, -45)
	parts["torso"].add_child(pendant)
	var pg := soft(Color(0.6, 0.9, 1, 0.8), 0.24)
	pg.position = Vector2(11, -45)
	pg.name = "PG"
	parts["torso"].add_child(pg)
	joint("uarmF", "uarm", hip, meta)
	joint("farmF", "farm", parts["uarmF"], meta)
	blade = Line2D.new()
	blade.width = 15
	var c := Curve.new()
	c.add_point(Vector2(0, 0.5))
	c.add_point(Vector2(0.25, 1))
	c.add_point(Vector2(1, 0))
	blade.width_curve = c
	blade.points = PackedVector2Array([Vector2(1, 38), Vector2(2, 62), Vector2(5, 86), Vector2(12, 112)])
	blade.default_color = Color(0.75, 0.96, 1)
	blade.material = add_mat()
	blade.modulate.a = 0
	parts["farmF"].add_child(blade)
	for i in 3:
		var l := ribbon(Color("3a2422"), 7 - i)
		l.top_level = true
		locks.append(l)
	apply(0)

static func add_mat() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return m

static func soft(c: Color, s: float) -> Sprite2D:
	var g := Sprite2D.new()
	g.texture = load(ART + "soft.png")
	g.material = add_mat()
	g.modulate = c
	g.scale = Vector2.ONE * s
	return g

func ribbon(c: Color, w: float) -> Line2D:
	var l := Line2D.new()
	l.width = w
	l.default_color = c
	l.joint_mode = Line2D.LINE_JOINT_ROUND
	l.begin_cap_mode = Line2D.LINE_CAP_ROUND
	var cv := Curve.new()
	cv.add_point(Vector2(0, 0.75))
	cv.add_point(Vector2(0.4, 1))
	cv.add_point(Vector2(1, 0.15))
	l.width_curve = cv
	l.top_level = true
	add_child(l)
	return l

func joint(n: String, tex: String, parent: Node2D, meta: Dictionary, tint := Color.WHITE) -> void:
	var j := Node2D.new()
	parent.add_child(j)
	parts[n] = j
	for g in ["", "_g"]:
		var p: String = ART + tex + g + ".png"
		if not ResourceLoader.exists(p):
			continue
		var s := Sprite2D.new()
		s.texture = load(p)
		s.centered = false
		s.position = Vector2(meta[tex][0], meta[tex][1])
		s.scale = Vector2.ONE / float(meta[tex][2])
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		if g == "":
			s.self_modulate = tint
		else:
			s.material = add_mat()
			glows.append(s)
		j.add_child(s)

func pose(n: String) -> void:
	goal = POSE[n]

## Running and walking come from one cycle; amp 0 = walk, 1 = full run.
func stride(amp: float) -> void:
	var s := sin(phase)
	var c := cos(phase)
	var A := lerpf(27, 50, amp)
	var K := lerpf(40, 86, amp)
	goal = [lerpf(4, 17, amp), -lerpf(2, 8, amp), -lerpf(24, 52, amp) * s + 6, lerpf(28, 86, amp), lerpf(24, 52, amp) * s + 6, lerpf(28, 86, amp),
		A * s + 6, 9 + K * maxf(0, c), -A * s + 6, 9 + K * maxf(0, -c)]

func apply(dt: float, rate := 15.0) -> void:
	t += dt
	var k := 1 - exp(-rate * dt)
	for i in 10:
		ang[i] = lerpf(ang[i], goal[i], k)
	var br := sin(t * 2.2) * 1.2
	var a := func(i): return deg_to_rad(ang[i])
	var P := parts
	P["torso"].rotation = a.call(0) + deg_to_rad(br * 0.5)
	P["head"].position = Vector2(0, -60 - br * 0.4)
	P["head"].rotation = a.call(1)
	var sh: Vector2 = Vector2(0, -53).rotated(P["torso"].rotation)
	for s in [["F", 2, 6, Vector2(1, 0), Vector2(4, 0)], ["B", 4, 8, Vector2(-3, 1), Vector2(-3, 0)]]:
		P["uarm" + s[0]].position = sh + s[3]
		P["uarm" + s[0]].rotation = P["torso"].rotation - a.call(s[1])
		P["farm" + s[0]].position = Vector2(0, 33)
		P["farm" + s[0]].rotation = -a.call(s[1] + 1)
		P["thigh" + s[0]].position = s[4]
		P["thigh" + s[0]].rotation = -a.call(s[2])
		P["shin" + s[0]].position = Vector2(0, 46)
		P["shin" + s[0]].rotation = a.call(s[2] + 1)
		P["foot" + s[0]].position = Vector2(-1, 45)
		var g: float = P["thigh" + s[0]].rotation + P["shin" + s[0]].rotation
		P["foot" + s[0]].rotation = -g * 0.8 if grounded else -g * 0.35 + 0.35
	P["pack"].rotation = P["torso"].rotation
	flap_a = lerpf(flap_a, clampf(absf(vel.x) * 0.0016 - vel.y * 0.0009 + sin(t * 3) * 0.04, -0.3, 1.1), 1 - exp(-8 * dt))
	P["flap"].position = Vector2(-3, -2)
	P["flap"].rotation = flap_a + P["torso"].rotation * 0.3
	# hips drop until the lower foot rests on the ground, which gives the body weight
	var low := 0.0
	for s in ["F", "B"]:
		var th: Node2D = P["thigh" + s]
		var kn := th.position + Vector2(0, 46).rotated(th.rotation)
		low = maxf(low, (kn + Vector2(0, 57).rotated(th.rotation + P["shin" + s].rotation)).y)
	hip.position.y = lerpf(hip.position.y, -low if grounded else -96.0, 1 - exp(-26 * dt)) if dt > 0 else -low
	hip.rotation = spin
	hip.position.x = 0
	if spin != 0:
		hip.position.y = -58
	scale.x = face
	for g in glows:
		g.modulate.a = night * (0.62 + 0.3 * sin(t * 3)) + power * night
	aura.modulate.a = night * 0.16 + power * 0.5
	P["torso"].get_node("PG").modulate.a = 0.25 + night * 0.5 + power * 0.8
	pendant.modulate = Color(0.8, 0.85, 0.95).lerp(Color(1.6, 1.9, 2.2), clampf(night + power, 0, 1))
	hand_world = P["farmF"].to_global(Vector2(1, 38))
	tip_world = P["farmF"].to_global(Vector2(12, 112))
	cloth(dt)

func cloth(dt: float) -> void:
	var neck: Vector2 = parts["torso"].to_global(Vector2(-5, -58))
	sim("scarf", neck, 13, 9.0, dt, 260, 1.0)
	scarf.points = chains["scarf"].p
	scarf_core.points = chains["scarf"].p
	scarf.modulate.a = night
	scarf_core.modulate.a = night * 0.8
	scarf.visible = night > 0.02
	scarf_core.visible = scarf.visible
	for i in 3:
		var at: Vector2 = parts["head"].to_global(Vector2(-11 - i, -22 + i * 5))
		sim("l%d" % i, at, 6, 5.5 + i * 0.6, dt, 420, 0.5)
		locks[i].points = chains["l%d" % i].p
		locks[i].modulate = get_parent().modulate if get_parent() is CanvasItem else Color.WHITE

func sim(n: String, at: Vector2, count: int, gap: float, dt: float, grav: float, wind: float) -> void:
	if not chains.has(n) or (chains[n].p[0] as Vector2).distance_to(at) > 220:
		var p := PackedVector2Array()
		for i in count:
			p.append(at + Vector2(-face * i * gap, i * 2))
		chains[n] = {"p": p, "o": p.duplicate()}
	var c: Dictionary = chains[n]
	if dt <= 0:
		return
	var d := minf(dt, 0.033)
	for i in range(1, count):
		var v: Vector2 = (c.p[i] - c.o[i]) * 0.93
		c.o[i] = c.p[i]
		var w := (-420.0 * wind + 260 * wind * sin(t * 5 - i * 0.6)) * face + 200 * sin(t * 2.3 + i) * wind
		c.p[i] += v + Vector2(w, grav + 170 * wind * sin(t * 6.5 - i * 0.75)) * d * d
	c.p[0] = at
	for r in 4:
		for i in range(1, count):
			var q: Vector2 = c.p[i] - c.p[i - 1]
			c.p[i] = c.p[i - 1] + q.normalized() * minf(q.length(), gap)
