extends Node3D
## The inside of a great building: a maze of halls with traps, locks, treasure, monsters, a guardian and a lost power.
const Lore := preload("res://scripts/lore.gd")
const AT := Vector3(4000, 60, 0)
const TALL := 5.4
const LOW := ["torch", "column", "statue"]
var g                                  # the place outside
var id := ""
var rows: Array
var W := 0
var H := 0
var door: Array                        # where the entrance stands outside: x, z, yaw, name, words
var nav := AStarGrid2D.new()
var done := {}                         # saved: what is open, taken and beaten
var built := false
var gates := {}                        # "1" "2" "D" "F" -> {cells, node, solids, open}
var spikes := []
var fires := []
var bowls := []
var lever := {}
var key := {}
var chest := {}
var hidden := {}
var relic := {}
var lampada := []                      # five old lamps, only one is the right one
var urns := []
var coins := []
var gems := []
var guard := {}
var tired := 0
var way_out := {}
var start := Vector3.ZERO
var guard_t := 0.0
var called := 0
var lit := 0
var seen_hall := false
var bolt_t := 0.0

func setup(place, where: String) -> void:
	g = place
	id = where
	var J: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://world/delve.json"))
	rows = J.rows[id]
	door = J.door[id]
	W = rows[0].length()
	H = rows.size()
	if not g.P.has("delve"):
		g.P.delve = {"open": [], "got": [], "dead": []}
	done = g.P.delve

func at(i: float, j: float) -> Vector3:
	return AT + Vector3((i - W * 0.5 + 0.5) * 2.0, 0, (j - H + 0.5) * 2.0)

func cell(p: Vector3) -> Vector2i:
	return Vector2i(clampi(int(floor((p.x - AT.x) / 2.0 + W * 0.5)), 0, W - 1), clampi(int(floor((p.z - AT.z) / 2.0 + H)), 0, H - 1))

func wall(i: int, j: int) -> bool:
	return i < 0 or j < 0 or i >= W or j >= H or rows[j][i] == "#"

func has(k: String) -> bool:
	return k in done.got

# ------------------------------------------------------------ the doorway outside

func doorway() -> void:
	var T: Array = Lore.HALLS[id]
	var y: float = g.top(Vector3(door[0], g.hgt(door[0], door[1]) + 2, door[1]))
	var B := Basis(Vector3.UP, door[2])
	var O := Vector3(door[0], y, door[1])
	var fw := B * Vector3(0, 0, 1)
	O += fw * (3.2 if id == "brazil" else 0.7)     # clear of the wall behind it
	y = g.top(Vector3(O.x, g.hgt(O.x, O.z) + 2, O.z))
	y = minf(y, g.hgt(O.x + fw.x * 1.6, O.z + fw.z * 1.6))
	O.y = y
	var bag := {}
	for q in [[Vector3(-1.75, 1.7, 0.1), Vector3(1.0, 3.8, 2.4)], [Vector3(1.75, 1.7, 0.1), Vector3(1.0, 3.8, 2.4)], [Vector3(0, 3.75, 0.1), Vector3(4.9, 0.9, 2.7)], [Vector3(0, 4.45, 0.0), Vector3(3.4, 0.6, 2.2)]]:
		box(bag, O, q[0], q[1], T[0], T[1], 0.32, B)
	for x in [-1.75, 1.75]:
		box(bag, O, Vector3(x, 0.2, 0.15), Vector3(1.3, 0.6, 2.8), T[4], T[5], 0.4, B)
	box(bag, O, Vector3(0, 0.06, 0.5), Vector3(2.6, 0.12, 2.6), T[2], T[3], 0.3, B)
	box(bag, O, Vector3(0, 1.7, 0.2), Vector3(2.6, 3.6, 0.2), "", "0a0614", 1.0, B)
	pour(bag, "Doorway")
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(2.5, 3.3)
	m.mesh = q
	var mt := ShaderMaterial.new()
	mt.shader = g.shader("shader_type spatial;\nrender_mode unshaded, blend_add, depth_draw_never, shadows_disabled, cull_disabled;\nuniform vec3 c:source_color; void fragment(){ vec2 p=(UV-.5)*vec2(2.,2.); float a=atan(p.y,p.x); float r=length(p); float s=.5+.5*sin(a*3.+r*9.-TIME*1.8); ALBEDO=c*(.18+.55*s*s)*smoothstep(1.05,.1,r); }")
	mt.set_shader_parameter("c", Color(Lore.RELICS[id].color))
	m.material_override = mt
	m.position = O + B * Vector3(0, 1.65, 0.36)
	m.basis = B
	g.add_child(m)
	for x in [-2.9, 2.9]:
		var p: Vector3 = O + B * Vector3(x, 0, 1.5)
		p.y = g.hgt(p.x, p.z)
		if g.push(p + Vector3(0, 0.2, 0), 0.5).distance_to(p + Vector3(0, 0.2, 0)) < 0.05:
			g.thing("brazierlit", p, 0.9)
			g.add_solid("cyl", p.x, p.z, 0.35, 0, 0, p.y - 1, p.y + 1)
			lamp(p + Vector3(0, 1.4, 0), 9.0, 1.6, Color(1, 0.62, 0.28))
	for x in [-1.75, 1.75]:
		var p: Vector3 = O + B * Vector3(x, 0, 0.1)
		g.add_solid("box", p.x, p.z, 0.5, 1.2, door[2], O.y - 3, O.y + 4)
	var pb: Vector3 = O + B * Vector3(0, 0, -0.1)
	g.add_solid("box", pb.x, pb.z, 1.3, 0.3, door[2], O.y - 3, O.y + 4)
	for j in range(-2, 3):
		for i in range(-2, 3):
			var c: Vector2i = g.nav_cell(O + Vector3(i * 2.0, 0, j * 2.0))
			var w: Vector2 = g.nav.get_point_position(c)
			var l := B.inverse() * (Vector3(w.x, O.y, w.y) - O)
			if absf(l.x) < 3.2 and l.z < 1.7 and l.z > -2.2:
				g.nav.set_point_solid(c)
	way_out = {"p": O + fw * 2.6, "yaw": float(door[2])}
	way_out.p.y = g.top(way_out.p + Vector3(0, 1.0, 0))

func lamp(p: Vector3, r: float, k: float, c: Color) -> void:
	g.lamps.append({"p": p, "c": c, "r": r, "k": k, "on": -1.0, "s": randf() * 9})

# ------------------------------------------------------------ bricks

func surf(bag: Dictionary, tx: String, col: String) -> SurfaceTool:
	var k := tx + "|" + col
	if not bag.has(k):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		bag[k] = st
	return bag[k]

func quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, nn: Vector3, uv: Array) -> void:
	for q in [[a, 0], [b, 1], [c, 2], [a, 0], [c, 2], [d, 3]]:
		st.set_normal(nn)
		st.set_uv(uv[q[1]])
		st.set_uv2(Vector2.ZERO)
		st.add_vertex(q[0])

func box(bag: Dictionary, O: Vector3, a: Vector3, z: Vector3, tx: String, col: String, uv := 0.4, B := Basis()) -> void:
	var st := surf(bag, tx, col)
	for f in [[Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)], [Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)], [Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)], [Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)], [Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1)], [Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)]]:
		var h := z * 0.5
		var u: Vector3 = f[1]
		var v: Vector3 = f[2]
		var n0: Vector3 = f[0]
		var w := absf(u.dot(z)) * uv
		var t2 := absf(v.dot(z)) * uv
		var p := []
		for q in [[-1, 1], [1, 1], [1, -1], [-1, -1]]:
			p.append(O + B * (a + n0 * h + u * h * q[0] + v * h * q[1]))
		quad(st, p[0], p[1], p[2], p[3], B * n0, [Vector2(0, 0), Vector2(w, 0), Vector2(w, t2), Vector2(0, t2)])

func pour(bag: Dictionary, nm := "Halls") -> Array:
	var l := []
	for k in bag:
		var a: PackedStringArray = k.split("|")
		var m := ShaderMaterial.new()
		m.shader = g.paint_shader
		g.keep(m)
		m.set_shader_parameter("tex", g.tex(a[0]) if a[0] != "" else g.white_tex())
		m.set_shader_parameter("tint", Color(a[1]))
		if a.size() > 2:
			m.set_shader_parameter("lit", float(a[2]))
		var mi := MeshInstance3D.new()
		mi.mesh = bag[k].commit()
		mi.material_override = m
		mi.name = nm
		g.add_child(mi)
		l.append(mi)
	return l

# ------------------------------------------------------------ building the inside

func build() -> void:
	built = true
	var T: Array = Lore.HALLS[id]
	var r := RandomNumberGenerator.new()
	r.seed = hash(id)
	nav.region = Rect2i(0, 0, W, H)
	nav.cell_size = Vector2(2, 2)
	nav.offset = Vector2(at(0, 0).x, at(0, 0).z)
	nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.update()
	var bag := {}
	var L := {}                          # cells by letter
	for j in H:
		for i in W:
			var c: String = rows[j][i]
			if not L.has(c):
				L[c] = []
			L[c].append(Vector2i(i, j))
			if c in "#cowl":
				nav.set_point_solid(Vector2i(i, j))
			if c in "tb":
				nav.set_point_weight_scale(Vector2i(i, j), 6.0)
			if c == "#":
				continue
			var p := at(i, j)
			var u := Vector2(i, j) * 0.56
			var fl := surf(bag, T[2], T[3])
			quad(fl, p + Vector3(-1, 0, -1), p + Vector3(1, 0, -1), p + Vector3(1, 0, 1), p + Vector3(-1, 0, 1), Vector3.UP, [u, u + Vector2(0.56, 0), u + Vector2(0.56, 0.56), u + Vector2(0, 0.56)])
			var cl := surf(bag, T[9], T[10])
			quad(cl, p + Vector3(-1, TALL, 1), p + Vector3(1, TALL, 1), p + Vector3(1, TALL, -1), p + Vector3(-1, TALL, -1), Vector3.DOWN, [u, u + Vector2(0.5, 0), u + Vector2(0.5, 0.5), u + Vector2(0, 0.5)])
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if not wall(i + d.x, j + d.y):
					continue
				var n0 := Vector3(-d.x, 0, -d.y)
				var sd := Vector3(n0.z, 0, -n0.x)         # to the right when you look at the wall
				var o := p - n0 * 1.0
				var s0: float = (i if d.x == 0 else j) * 0.52
				var pic := r.randf() < 0.16 and not c in "123DF"
				quad(surf(bag, T[0], T[1]), o - sd + Vector3(0, TALL, 0), o + sd + Vector3(0, TALL, 0), o + sd, o - sd, n0, [Vector2(s0, 0), Vector2(s0 + 0.52, 0), Vector2(s0 + 0.52, TALL * 0.26), Vector2(s0, TALL * 0.26)])
				if pic:
					var pp := o + n0 * 0.05
					var frame := surf(bag, T[4], T[5])
					quad(frame, pp - sd * 0.92 + Vector3(0, 3.55, 0), pp + sd * 0.92 + Vector3(0, 3.55, 0), pp + sd * 0.92 + Vector3(0, 1.25, 0), pp - sd * 0.92 + Vector3(0, 1.25, 0), n0, [Vector2(0, 0), Vector2(0.6, 0), Vector2(0.6, 0.7), Vector2(0, 0.7)])
					pp += n0 * 0.03
					quad(surf(bag, T[6], "ffffff"), pp - sd * 0.80 + Vector3(0, 3.43, 0), pp + sd * 0.80 + Vector3(0, 3.43, 0), pp + sd * 0.80 + Vector3(0, 1.37, 0), pp - sd * 0.80 + Vector3(0, 1.37, 0), n0, [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
				var z := Vector3(2.0, 0, 0) if d.x == 0 else Vector3(0, 0, 2.0)
				var th := Vector3(absf(n0.x), 0, absf(n0.z))
				box(bag, Vector3.ZERO, o + n0 * 0.09 + Vector3(0, 0.24, 0), z + th * 0.18 + Vector3(0, 0.48, 0), T[4], T[5], 0.4)
				box(bag, Vector3.ZERO, o + n0 * 0.05 + Vector3(0, TALL - 0.72, 0), z + th * 0.12 + Vector3(0, 0.16, 0), "", T[11], 1.0)
				box(bag, Vector3.ZERO, o + n0 * 0.05 + Vector3(0, 0.58, 0), z + th * 0.10 + Vector3(0, 0.12, 0), "", T[12], 1.0)
				box(bag, Vector3.ZERO, o + n0 * 0.12 + Vector3(0, TALL - 0.35, 0), z + th * 0.24 + Vector3(0, 0.34, 0), T[4], T[5], 0.4)
	# solid walls: long runs, so there are few of them
	for j in H:
		var i := 0
		while i < W:
			if not wall(i, j):
				i += 1
				continue
			var i0 := i
			while i < W and wall(i, j):
				i += 1
			var open := false
			for k in range(i0, i):
				if not wall(k, j - 1) or not wall(k, j + 1):
					open = true
			if open or not wall(i0 - 1, j) or not wall(i, j):
				# cut long runs, because solids are stored in 12 m squares
				var a := i0
				while a < i:
					var b := mini(a + 8, i)
					var c0 := at(a, j)
					var c1 := at(b - 1, j)
					wall_box((c0.x + c1.x) * 0.5, c0.z, (b - a) * 1.0)
					a = b
	floor_plate()
	start = at(L.S[0].x, L.S[0].y) + Vector3(0, 0.05, 0)
	for q in L.get("c", []):
		var p := at(q.x, q.y)
		box(bag, p, Vector3(0, 0.3, 0), Vector3(1.5, 0.6, 1.5), T[4], T[5], 0.4)
		box(bag, p, Vector3(0, TALL * 0.5, 0), Vector3(1.05, TALL, 1.05), T[0], T[1], 0.34, Basis(Vector3.UP, 0.0))
		box(bag, p, Vector3(0, TALL - 0.35, 0), Vector3(1.6, 0.7, 1.6), T[4], T[5], 0.4)
		for y in [[0.85, 11], [1.15, 12], [3.9, 12], [4.2, 11]]:
			box(bag, p, Vector3(0, y[0], 0), Vector3(1.13, 0.24, 1.13), "", T[y[1]], 1.0)
		g.add_solid("box", p.x, p.z, 0.68, 0.68, 0.0, AT.y - 3, AT.y + 8)
	var st_: String = {"egypt": "pharaoh_s", "mexico": "jaguar_s", "florence": "statue", "japan": "foxstatue", "home": "toys"}.get(id, "")
	for q in L.get("o", []):
		var p := at(q.x, q.y)
		if st_ != "" and g.flat.has(st_):
			var m: MeshInstance3D = g.thing(st_, p, {"statue": 1.0, "toys": 0.8}.get(st_, 0.85))
			m.mesh = g.flat[st_]
			m.rotation.y = PI * 0.5 if q.x < W / 2 else -PI * 0.5
			m.material_override = g.solid_mat
		else:
			box(bag, p, Vector3(0, 0.5, 0), Vector3(1.3, 1.0, 1.3), T[4], T[5], 0.4)
			box(bag, p, Vector3(0, 1.7, 0), Vector3(0.8, 1.5, 0.8), T[6], "ffffff", 0.7, Basis(Vector3.UP, 0.78))
		g.add_solid("cyl", p.x, p.z, 0.8, 0, 0, AT.y - 3, AT.y + 4)
	var pool: Array = L.get("w", [])
	if pool.size() > 0:
		var a := at(pool[0].x, pool[0].y)
		var b := at(pool[-1].x, pool[-1].y)
		var mid := (a + b) * 0.5
		var sz := Vector3(b.x - a.x + 2.0, 0, b.z - a.z + 2.0)
		for q in [[Vector3(0, 0.3, sz.z * 0.5 - 0.3), Vector3(sz.x, 0.6, 0.6)], [Vector3(0, 0.3, -sz.z * 0.5 + 0.3), Vector3(sz.x, 0.6, 0.6)], [Vector3(sz.x * 0.5 - 0.3, 0.3, 0), Vector3(0.6, 0.6, sz.z)], [Vector3(-sz.x * 0.5 + 0.3, 0.3, 0), Vector3(0.6, 0.6, sz.z)]]:
			box(bag, mid, q[0], q[1], T[4], T[5], 0.4)
		g.add_solid("box", mid.x, mid.z, sz.x * 0.5, sz.z * 0.5, 0.0, AT.y - 3, AT.y + 0.62)
		water(mid + Vector3(0, 0.42, 0), Vector2(sz.x - 1.0, sz.z - 1.0))
		box(bag, mid, Vector3(0, 0.7, 0), Vector3(1.6, 1.4, 1.6), T[4], T[5], 0.4)
		box(bag, mid, Vector3(0, 2.0, 0), Vector3(0.7, 1.4, 0.7), "goldtile", "ffe9b0", 0.5, Basis(Vector3.UP, 0.78))
		lamp(mid + Vector3(0, 1.4, 0), 9.0, 1.1, Color(Lore.RELICS[id].color))
	for q in L.get("t", []):
		var p := at(q.x, q.y)
		var inn := Vector3(0.35 if wall(q.x - 1, q.y) else -0.35, 0, 0.35 if wall(q.x, q.y - 1) else -0.35) * -1.0
		p += inn * 0.6
		g.thing("brazierlit", p, 1.0)
		g.add_solid("cyl", p.x, p.z, 0.36, 0, 0, AT.y - 3, AT.y + 1.3)
		lamp(p + Vector3(0, 1.6, 0) - inn, 12.0, 1.75, Color(1, 0.64, 0.30))
	pour(bag)
	make_gates(L)
	make_traps(L)
	make_things(L)
	make_monsters(L)

## Walls stop the camera and flying shots this way; people are stopped by keep_out.
func wall_box(x: float, z: float, a: float) -> void:
	var s := ["box", Vector2(x, z), a, 1.0, 0.0, AT.y - 3, AT.y + 12, "wall"]
	for i in range(int(floor((x - a - 2) / 12)), int(floor((x + a + 2) / 12)) + 1):
		for j in range(int(floor((z - 3) / 12)), int(floor((z + 3) / 12)) + 1):
			var k := Vector2i(i, j)
			if not g.boxes.has(k):
				g.boxes[k] = []
			g.boxes[k].append(s)

func keep_out(p: Vector3, rad: float) -> Vector3:
	var c := cell(p)
	if wall(c.x, c.y):
		var best := Vector3.INF
		for r in [1, 2, 3]:
			for j in range(-r, r + 1):
				for i in range(-r, r + 1):
					if not wall(c.x + i, c.y + j) and at(c.x + i, c.y + j).distance_to(p) < best.distance_to(p):
						best = at(c.x + i, c.y + j)
			if best != Vector3.INF:
				break
		if best != Vector3.INF:
			p.x = clampf(p.x, best.x - 1.0 + rad, best.x + 1.0 - rad)
			p.z = clampf(p.z, best.z - 1.0 + rad, best.z + 1.0 - rad)
		return p
	var m := at(c.x, c.y)
	if wall(c.x - 1, c.y):
		p.x = maxf(p.x, m.x - 1.0 + rad)
	if wall(c.x + 1, c.y):
		p.x = minf(p.x, m.x + 1.0 - rad)
	if wall(c.x, c.y - 1):
		p.z = maxf(p.z, m.z - 1.0 + rad)
	if wall(c.x, c.y + 1):
		p.z = minf(p.z, m.z + 1.0 - rad)
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			if wall(c.x + sx, c.y + sz) and not wall(c.x + sx, c.y) and not wall(c.x, c.y + sz):
				var q := Vector2(m.x + sx, m.z + sz)
				var d := Vector2(p.x, p.z) - q
				if d.length() < rad and d.length() > 0.001:
					d = q + d.normalized() * rad
					p.x = d.x
					p.z = d.y
	return p

func floor_plate() -> void:
	var c := AT + Vector3(0, 0, -H * 1.0)
	var e := [Vector2(c.x, c.z), W * 1.0 + 1, H * 1.0 + 1, 0.0, AT.y, AT.y]
	for i in range(int(floor((c.x - W - 2) / 12)), int(floor((c.x + W + 2) / 12)) + 1):
		for j in range(int(floor((c.z - H - 2) / 12)), int(floor((c.z + H + 2) / 12)) + 1):
			var k := Vector2i(i, j)
			if not g.plats.has(k):
				g.plats[k] = []
			g.plats[k].append(e)

func water(p: Vector3, s: Vector2) -> void:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = s
	q.orientation = PlaneMesh.FACE_Y
	m.mesh = q
	var mt := ShaderMaterial.new()
	mt.shader = g.shader("shader_type spatial;\nrender_mode unshaded, shadows_disabled;\nuniform sampler2D waves:repeat_enable,filter_linear_mipmap; uniform vec3 c:source_color; varying vec3 w; void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; } void fragment(){ float a=texture(waves,w.xz*.12+vec2(TIME*.02,TIME*.013)).r; float b=texture(waves,w.xz*.17-vec2(TIME*.018,0.)).g; float l=smoothstep(.10,.0,abs(a-b)); ALBEDO=c*(.32+.25*a)+vec3(.8,1.,1.)*l*.35; }")
	mt.set_shader_parameter("waves", g.tex("waves"))
	mt.set_shader_parameter("c", Color(Lore.RELICS[id].color))
	m.material_override = mt
	m.position = p
	g.add_child(m)

func make_gates(L: Dictionary) -> void:
	var T: Array = Lore.HALLS[id]
	for k in ["1", "2", "D", "F", "Q"]:
		var cs: Array = L.get(k, [])
		if cs.is_empty():
			continue
		var a := at(cs[0].x, cs[0].y)
		var b := at(cs[-1].x, cs[-1].y)
		var mid := (a + b) * 0.5
		var along_x: bool = wall(cs[0].x - 1, cs[0].y)      # the gate spans left to right
		var wide := (absf(b.x - a.x) if along_x else absf(b.z - a.z)) + 2.0
		var G := {"open": k in done.open, "p": mid, "s": [], "nodes": [], "cells": cs, "k": 0.0, "hp": 3}
		var bag := {}
		var B := Basis(Vector3.UP, 0.0 if along_x else PI * 0.5)
		match k:
			"Q":      # not even a crack: only a hollow sound
				box(bag, mid, Vector3(0, TALL * 0.5, 0), Vector3(wide, TALL, 1.99), T[0], T[1], 0.26, B)
				for z in [-1.0, 1.0]:
					for q in [[0.24, 0.48, 0.18, T[4], T[5]], [0.58, 0.12, 0.10, "", T[12]], [TALL - 0.72, 0.16, 0.12, "", T[11]], [TALL - 0.35, 0.34, 0.24, T[4], T[5]]]:
						box(bag, mid, Vector3(0, q[0], z * (1.0 + q[2] * 0.5)), Vector3(wide, q[1], q[2]), q[3], q[4], 0.4, B)
			"F":
				# looks like the wall, but cracked: hit it
				box(bag, mid, Vector3(0, TALL * 0.5, 0), Vector3(wide, TALL, 1.7), T[0], T[1], 0.26, B)
				for q in [[-0.3, 1.0, 0.5], [0.1, 1.55, -0.6], [-0.05, 2.1, 0.45], [0.35, 1.2, -0.3], [0.2, 2.5, 0.7]]:
					for z in [-0.86, 0.86]:
						box(bag, mid + B * Vector3(q[0], q[1], z), Vector3.ZERO, Vector3(0.07, 0.72, 0.03), "", "181018", 1.0, B * Basis(Vector3(0, 0, 1), q[2]))
			"D":
				box(bag, mid, Vector3(0, 1.75, 0), Vector3(wide, 3.5, 0.4), "door_red" if id != "egypt" else "scarabdoor", "ffffff", 1.0 / 3.5, B)
				box(bag, mid, Vector3(0, TALL * 0.5 + 1.75, 0), Vector3(wide, TALL - 3.5, 1.2), T[0], T[1], 0.26, B)
				for z in [-0.26, 0.26]:
					box(bag, mid, Vector3(0, 1.55, z), Vector3(0.7, 0.8, 0.1), "goldtile", "ffe08a", 0.6, B)
			_:
				for q in int(wide / 0.42):
					box(bag, mid, Vector3(-wide * 0.5 + 0.21 + q * 0.42, 1.9, 0), Vector3(0.13, 3.8, 0.13), "", "4a4450", 1.0, B)
				for y in [0.7, 2.0, 3.3]:
					box(bag, mid, Vector3(0, y, 0), Vector3(wide, 0.16, 0.2), "", "6a5a48", 1.0, B)
				var top_ := {}
				box(top_, mid, Vector3(0, TALL * 0.5 + 1.9, 0), Vector3(wide, TALL - 3.8, 1.2), T[0], T[1], 0.26, B)
				pour(top_)
		G.nodes = pour(bag, "Gate")
		G.at = G.nodes.map(func(m): return m.position)
		var s := ["box", Vector2(mid.x, mid.z), wide * 0.5 if along_x else 0.5, 0.5 if along_x else wide * 0.5, 0.0, AT.y - 3, AT.y + 9]
		if k in ["F", "Q"]:
			s[2 if not along_x else 3] = 0.85
		for i in range(int(floor((mid.x - 5) / 12)), int(floor((mid.x + 5) / 12)) + 1):
			for j in range(int(floor((mid.z - 5) / 12)), int(floor((mid.z + 5) / 12)) + 1):
				var kk := Vector2i(i, j)
				if not g.boxes.has(kk):
					g.boxes[kk] = []
				g.boxes[kk].append(s)
		G.s = s
		gates[k] = G
		if G.open:
			swing_open(k, true)
		else:
			for c in cs:
				nav.set_point_solid(c)

func swing_open(k: String, now := false) -> void:
	var G: Dictionary = gates[k]
	G.open = true
	G.s[5] = -900.0
	G.s[6] = -899.0
	for c in G.cells:
		nav.set_point_solid(c, false)
	if not k in done.open:
		done.open.append(k)
	if now or k in ["F", "Q"]:
		for m in G.nodes:
			m.hide()
		G.k = 1.0
	if not now:
		Game.play("rumble", 1.4)
		g.shake = 0.8
		if k in ["F", "Q"]:
			g.burst(G.p + Vector3(0, 1.5, 0), 50, Color(1.2, 1.0, 0.8), 6)
			Game.play("thunder", 1.3)
			g.hud.say("The wall was hollow! There is a room behind it." if k == "F" else "A chamber that is on no map! Five old lamps...", 3.6)
		g.remember()

func make_traps(L: Dictionary) -> void:
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.11
	cone.height = 0.9
	cone.radial_segments = 5
	cone.rings = 1
	var mt := StandardMaterial3D.new()
	mt.albedo_color = Color("b8c0d0")
	mt.roughness = 0.5
	mt.emission_enabled = true
	mt.emission = Color("30343c")
	for q in L.get("^", []):
		var p := at(q.x, q.y)
		var xs := []
		for a in 4:
			for b in 4:
				xs.append(Transform3D(Basis(), Vector3(-0.72 + a * 0.48, 0, -0.72 + b * 0.48)))
		var m: MultiMeshInstance3D = g.many(cone, xs, mt, 0.0, false)
		m.position = p + Vector3(0, -0.6, 0)
		var bag := {}
		box(bag, p, Vector3(0, 0.015, 0), Vector3(1.9, 0.03, 1.9), "darkstone", "8a7a80", 0.5)
		pour(bag)
		spikes.append({"p": p, "n": m, "o": (q.x + q.y * 2) % 4 * 0.45, "hit": false})
	var fm := QuadMesh.new()
	fm.size = Vector2(1.5, 2.9)
	for q in L.get("~", []):
		var p := at(q.x, q.y)
		var n0 := MeshInstance3D.new()
		n0.mesh = fm
		var sm := ShaderMaterial.new()
		sm.shader = g.shader("shader_type spatial;\nrender_mode unshaded, blend_add, depth_draw_never, shadows_disabled, cull_disabled;\nuniform float k=0.; uniform sampler2D waves:repeat_enable; void vertex(){ MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(normalize(cross(vec3(0.,1.,0.),INV_VIEW_MATRIX[2].xyz)),0.),vec4(0.,1.,0.,0.),vec4(normalize(cross(INV_VIEW_MATRIX[0].xyz,vec3(0.,1.,0.))),0.),MODEL_MATRIX[3]); } void fragment(){ vec2 p=vec2(UV.x-.5,1.-UV.y); float n=texture(waves,vec2(UV.x*.6,UV.y*.5+TIME*1.1)).r; float w=(.42-.30*p.y)*k; float a=smoothstep(w,w*.35,abs(p.x+(n-.5)*.25))*smoothstep(1.,.45,p.y/max(k,.01)+(n-.5)*.4); ALBEDO=mix(vec3(1.6,.35,.05),vec3(2.2,1.6,.6),a)*a*step(.02,k); }")
		sm.set_shader_parameter("waves", g.tex("waves"))
		n0.material_override = sm
		n0.position = p + Vector3(0, 1.4, 0)
		n0.extra_cull_margin = 2.0
		g.add_child(n0)
		var bag := {}
		box(bag, p, Vector3(0, 0.03, 0), Vector3(1.0, 0.06, 1.0), "", "2a2026", 1.0)
		box(bag, p, Vector3(0, 0.05, 0), Vector3(0.6, 0.08, 0.6), "", "8a3a1a", 1.0)
		pour(bag)
		fires.append({"p": p, "m": sm, "o": (q.x + q.y) % 2 * 1.5, "k": 0.0})

func make_things(L: Dictionary) -> void:
	for q in L.get("b", []):
		var p := at(q.x, q.y)
		var b := {"p": p, "n": g.thing("brazier", p, 1.25), "fire": null, "k": 0.0, "lit": false}
		g.add_solid("cyl", p.x, p.z, 0.5, 0, 0, AT.y - 3, AT.y + 1.2)
		bowls.append(b)
		if "2" in done.open:
			g.light_fire(b)
			b.lit = true
			lit += 1
	if L.has("a"):
		var p := at(L.a[0].x, L.a[0].y)
		var bag := {}
		box(bag, p, Vector3(0, 0.4, 0), Vector3(0.9, 0.8, 0.9), "darkstone", "c8b8a8", 0.5)
		pour(bag)
		var arm_ := {}
		box(arm_, Vector3.ZERO, Vector3(0, 0.55, 0), Vector3(0.12, 1.1, 0.12), "", "8a6a4a", 1.0)
		box(arm_, Vector3.ZERO, Vector3(0, 1.15, 0), Vector3(0.3, 0.3, 0.3), "goldtile", "ffd86a", 0.6)
		lever = {"p": p, "n": pour(arm_, "Lever"), "k": 0.0}
		for m in lever.n:
			m.position = p + Vector3(0, 0.75, 0)
			m.rotation.z = 0.7
		g.add_solid("box", p.x, p.z, 0.5, 0.5, 0.0, AT.y - 3, AT.y + 1.0)
		if "1" in done.open:
			lever.k = 1.0
	if L.has("k"):
		var p := at(L.k[0].x, L.k[0].y)
		key = {"p": p, "n": null}
		if not has("key"):
			key.n = Node3D.new()
			g.add_child(key.n)
			key.n.position = p + Vector3(0, 1.1, 0)
			var gold := StandardMaterial3D.new()
			gold.albedo_color = Color("ffcf4a")
			gold.metallic = 0.2
			gold.roughness = 0.4
			gold.emission_enabled = true
			gold.emission = Color("6a4a10")
			var ringm := TorusMesh.new()
			ringm.inner_radius = 0.13
			ringm.outer_radius = 0.22
			var bar := BoxMesh.new()
			bar.size = Vector3(0.09, 0.62, 0.09)
			var tooth := BoxMesh.new()
			tooth.size = Vector3(0.2, 0.09, 0.09)
			for q in [[ringm, Vector3(0, 0.35, 0), Vector3(PI / 2, 0, 0)], [bar, Vector3(0, -0.12, 0), Vector3.ZERO], [tooth, Vector3(0.12, -0.38, 0), Vector3.ZERO], [tooth, Vector3(0.12, -0.22, 0), Vector3.ZERO]]:
				var m := MeshInstance3D.new()
				m.mesh = q[0]
				m.position = q[1]
				m.rotation = q[2]
				m.material_override = gold
				key.n.add_child(m)
			g.shine(key.n, Color("ffd76a"), 0.8)
	if L.has("T"):
		var p := at(L.T[0].x, L.T[0].y)
		chest = {"p": p, "n": g.thing("chest", p, 1.3)}
		g.add_solid("box", p.x, p.z, 0.7, 0.55, 0.0, AT.y - 3, AT.y + 0.9)
		if not has("chest"):
			chest.s = g.thing("i_gemc", p + Vector3(0, 1.4, 0), 1.6)
			chest.s.material_override = g.gem_mat
	if L.has("X"):
		var p := at(L.X[0].x, L.X[0].y)
		hidden = {"p": p, "n": null}
		if not has("stone"):
			hidden.n = g.stone_at(p + Vector3(0, 1.1, 0), stone_kind(2))
	if L.has("l") and not g.have("lamp") and not g.is_night:
		for q in L.l:
			var p := at(q.x, q.y)
			var bag := {}
			box(bag, p, Vector3(0, 0.45, 0), Vector3(0.8, 0.9, 0.8), "darkstone", "b8a8c8", 0.5)
			pour(bag)
			g.add_solid("box", p.x, p.z, 0.42, 0.42, 0.0, AT.y - 3, AT.y + 0.95)
			lampada.append({"p": p, "n": null, "real": false})
		deal_lamps()
	var rp := at(L.R[0].x, L.R[0].y)
	var bag := {}
	var T: Array = Lore.HALLS[id]
	box(bag, rp, Vector3(0, 0.2, 0), Vector3(3.0, 0.4, 3.0), T[4], T[5], 0.4)
	box(bag, rp, Vector3(0, 0.75, 0), Vector3(1.1, 1.1, 1.1), T[4], "ffffff", 0.5)
	box(bag, rp, Vector3(0, 1.35, 0), Vector3(1.4, 0.16, 1.4), "goldtile", "ffe08a", 0.5)
	pour(bag)
	g.add_solid("box", rp.x, rp.z, 0.75, 0.75, 0.0, AT.y - 3, AT.y + 1.45)
	relic = {"p": rp, "n": null}
	if not has("relic"):
		relic.n = g.thing("i_orb", rp + Vector3(0, 2.1, 0), 2.4)
		g.shine(relic.n, Color(Lore.RELICS[id].color), 1.2)
	lamp(rp + Vector3(0, 2.3, 1.2), 12.0, 1.5, Color(Lore.RELICS[id].color))
	for q in L.get("u", []):
		var nm := "u%d_%d" % [q.x, q.y]
		if has(nm):
			continue
		var p := at(q.x, q.y)
		var m: MeshInstance3D = g.thing("barrel", p, 1.1)
		var un := "urnA" if (q.x + q.y) % 2 else "jars"
		if g.flat.has(un):
			m.mesh = g.flat[un]
			m.material_override = g.solid_mat
		urns.append({"p": p, "n": m, "id": nm})
	for q in L.get("$", []):
		var nm := "c%d_%d" % [q.x, q.y]
		if has(nm):
			continue
		var m: MeshInstance3D = g.thing("coin_up", at(q.x, q.y) + Vector3(0, 0.7, 0), 1.2)
		m.material_override = g.spin_mat
		coins.append({"p": m.position, "n": m, "id": nm, "gem": false})
	for q in L.get("*", []):
		var nm := "g%d_%d" % [q.x, q.y]
		if has(nm):
			continue
		var m: MeshInstance3D = g.thing("i_gemc", at(q.x, q.y) + Vector3(0, 0.8, 0), 1.5)
		m.material_override = g.gem_mat
		coins.append({"p": m.position, "n": m, "id": nm, "gem": true})

## The gold ones sparkle. The true one is dull, and it snores.
func deal_lamps() -> void:
	var ok := randi() % lampada.size()
	for i in lampada.size():
		var q: Dictionary = lampada[i]
		if q.n:
			q.n.queue_free()
		q.real = i == ok
		q.n = g.thing("i_lamp", q.p + Vector3(0, 1.25, 0), 1.7)
		if q.real:
			var m := StandardMaterial3D.new()
			m.albedo_color = Color("6a5a48")
			m.roughness = 1.0
			q.n.material_override = m
		else:
			g.shine(q.n, Color("ffd76a"), 0.7)

func choose_lamp(q: Dictionary) -> void:
	if q.real:
		var f: Dictionary = g.finds.filter(func(x): return x.id == "lamp")[0]
		f.node = q.n
		q.n.material_override = null
		q.n = null
		for o in lampada:
			if o.n:
				g.burst(o.n.position, 12, Color(2, 1.6, 0.6), 3)
				o.n.queue_free()
				o.n = null
		g.take(f)
		return
	Game.play("thunder", 1.2)
	g.hud.flash = 0.4
	g.hurt(12.0, q.p)
	g.hud.say("A false lamp! Smoke fills the room, and the lamps change places.", 3.6)
	for o in lampada:
		g.burst(o.p + Vector3(0, 1.2, 0), 16, Color(1.2, 0.8, 2.0), 4)
	deal_lamps()
	g.ambush(g.pos, 3, ["mob", "fly"])

func stone_kind(i: int) -> String:
	return ["life", "might", "spirit"][(Lore.ORDER.find(id) + i) % 3]

func make_monsters(L: Dictionary) -> void:
	var ix: int = Lore.ORDER.find(id)
	var names := {"m": "mob", "f": "fast", "y": "fly", "s": "swarm", "B": "big"}
	for c in names:
		for q in L.get(c, []):
			var nm := "%s%d_%d" % [c, q.x, q.y]
			var p := at(q.x, q.y)
			var f: Dictionary = g.make_foe(names[c], p)
			f.p = p
			f.home = p
			f.to = p
			f.where = "delve"
			f.id = nm
			if c == "B":
				f.pows = Lore.GUARDS[id][1].duplicate()
				f.boss = true
				f.grow = 1.22
				f.max *= (2.05 - 0.032 * ix) * (0.75 if id == "baghdad" else 1.0)
				f.dmg *= 1.2 - 0.02 * ix
				f.hp = f.max
				f.shell = 3
				guard = f
			elif not g.is_night and ix < 2:
				f.max *= 0.8            # the first halls sleep a little deeper by day
				f.hp = f.max
				f.dmg *= 0.8
			if nm in done.dead:
				f.dead = true
				f.t = 9.0
			g.foes.append(f)

# ------------------------------------------------------------ in and out

func enter(back := Vector3.INF) -> void:
	g.busy = true
	g.hud.hint = ""
	g.get_off()
	Game.play("rumble", 1.2)
	await Game.fade_to(1.0, 0.45)
	if not built:
		await g.get_tree().process_frame
		build()
	if g.halls and g.room == "hall":
		g.halls.inside = false
		g.halls.visible = false
		if g.host:
			g.host.queue_free()
			g.host = null
	g.room_from = way_out.p
	g.room = "delve"
	g.pos = start if back == Vector3.INF else back
	g.vel = Vector3.ZERO
	g.cam_yaw = PI
	g.cam_pitch = 0.18
	g.hero.heading = g.cam_yaw - PI / 2
	g.hero.rotation.y = g.hero.heading
	g.checkpoint = start
	g.hp = maxf(g.hp, g.max_hp() * 0.6)
	g.inside(true)
	g.wield(g.weapon)
	g.follow = false
	g.orbit(1.0, true)
	g.feed_lamps()
	g.aim_goal()
	await Game.fade_to(0.0, 0.5)
	g.hud.title(String(door[3]).to_upper(), "Monsters live here, and so does a lost power. Light, levers and hollow walls show the way.", 4.6)
	g.busy = false
	g.remember()

func leave() -> void:
	g.busy = true
	g.hud.hint = ""
	Game.play("rumble", 1.4)
	await Game.fade_to(1.0, 0.4)
	calm()
	if g.halls and g.halls.joined:
		await g.halls.enter(true)
		return
	g.room = ""
	g.pos = way_out.p
	g.vel = Vector3.ZERO
	g.cam_yaw = way_out.yaw
	g.hero.heading = g.cam_yaw - PI / 2
	g.hero.rotation.y = g.hero.heading
	g.checkpoint = g.pos
	g.inside(false)
	g.wield(g.weapon)
	g.grass_at = Vector3.INF
	g.paint_t = 0
	g.orbit(1.0, true)
	g.aim_goal()
	await Game.fade_to(0.0, 0.5)
	g.busy = false
	g.remember()

## The guardian forgets you: after a fall, or when you walk out.
func calm(fell := false) -> void:
	if fell and not guard.is_empty() and guard.seen and not guard.dead and tired < 8:
		tired += 1              # every lost fight leaves the guardian a little more tired
		guard.dmg *= 0.94
	g.hud.show_boss = 0.0
	g.hud.boss_name = Lore.BOSS[g.W0.boss].name
	called = 0
	for i in range(g.foes.size() - 1, -1, -1):
		var f: Dictionary = g.foes[i]
		if f.where == "delve":
			if f.extra:
				if f.n:
					f.n.queue_free()
				g.foes.remove_at(i)
			elif not f.dead:
				f.p = f.home
				f.hp = f.max if not f.get("boss", false) else minf(f.max, f.hp + f.max * maxf(0.03, 0.15 - 0.02 * tired))
				f.mode = "idle"
				f.seen = false
				f.shell = 3 if "shell" in f.pows else 0

func road(a: Vector3, b: Vector3) -> PackedVector2Array:
	var ca := free_cell(cell(a))
	var cb := free_cell(cell(b))
	return nav.get_point_path(ca, cb, true)

func free_cell(c: Vector2i) -> Vector2i:
	if not nav.is_point_solid(c):
		return c
	for r in [1, 2]:
		for j in range(-r, r + 1):
			for i in range(-r, r + 1):
				var q := c + Vector2i(i, j)
				if nav.is_in_boundsv(q) and not nav.is_point_solid(q):
					return q
	return c

## Can one point see the other, or is there a wall between?
func clear(a: Vector3, b: Vector3) -> bool:
	var v := b - a
	v.y = 0
	var k := int(v.length() / 0.7) + 1
	for i in range(1, k):
		var c := cell(a + v * (float(i) / k))
		var ch: String = rows[c.y][c.x]
		if ch == "#" or (gates.has(ch) and not gates[ch].open):
			return false
	return true

func near_free(p: Vector3, lo: float, hi: float) -> Vector3:
	for i in 30:
		var a := randf() * TAU
		var q := p + Vector3(cos(a), 0, sin(a)) * randf_range(lo, hi)
		if not nav.is_point_solid(cell(q)) and clear(p, q):
			return Vector3(q.x, AT.y, q.z)
	return Vector3.INF

# ------------------------------------------------------------ every frame inside

func logic(use: bool, dt: float) -> void:
	var tip := ""
	var k := "Tap Use" if g.hud.touch else "Press E"
	var hold := "Hold Use" if g.hud.touch else "Hold E"
	var p: Vector3 = g.pos
	var ix: int = Lore.ORDER.find(id)
	for q in gates.values():
		if q.open and q.k < 1.0:
			q.k = minf(1.0, q.k + dt * 0.8)
			for i in q.nodes.size():
				q.nodes[i].position = q.at[i] - Vector3(0, 4.2 * smoothstep(0, 1, q.k), 0)
				if q.k >= 1.0:
					q.nodes[i].hide()
	if g.pos.y > AT.y + TALL - 1.9 and g.vel.y > 0:      # the ceiling
		g.pos.y = AT.y + TALL - 1.9
		g.vel.y = 0
	traps(dt, ix)
	# coins, gems and jars
	for i in range(coins.size() - 1, -1, -1):
		var q: Dictionary = coins[i]
		if q.p.distance_to(p + Vector3(0, 0.6, 0)) < 1.15:
			g.burst(q.p, 10, Color(2, 1.6, 0.5) if not q.gem else Color(0.5, 1.6, 2.2), 2)
			g.earn(0 if q.gem else 5, 1 if q.gem else 0)
			Game.play("chime" if q.gem else "pickup", 1.3)
			done.got.append(q.id)
			q.n.queue_free()
			coins.remove_at(i)
	if lever.has("p"):
		for m in lever.n:
			m.rotation.z = lerpf(0.7, -0.7, smoothstep(0, 1, lever.k))
		if gates["1"].open:
			lever.k = minf(1.0, lever.k + dt * 2)
		elif lever.p.distance_to(p) < 2.0:
			tip = "%s to pull the lever" % k
			if use:
				use = false
				swing_open("1")
				g.hud.say("Somewhere, a gate has opened.", 3.4)
				g.ambush(p, 2 + ix / 4)
	if key.get("n"):
		key.n.rotation.y += dt * 1.6
		if key.p.distance_to(p) < 1.6:
			done.got.append("key")
			g.burst(key.n.position, 30, Color(2, 1.7, 0.6), 4)
			key.n.queue_free()
			key.n = null
			Game.play("win", 1.2)
			g.hud.say("A golden key! Which door does it open?", 3.4)
			g.ambush(p, 2 + ix / 3)
			g.remember()
	if gates.has("D") and not gates.D.open and gates.D.p.distance_to(p) < 3.0:
		tip = "%s to unlock the door" % k if has("key") else "Locked. There must be a golden key somewhere."
		if use and has("key"):
			use = false
			Game.play("chime")
			swing_open("D")
	if gates.has("F") and not gates.F.open and gates.F.p.distance_to(p) < 3.4 and tip == "":
		tip = "There are cracks in this wall. Hit it!"
	if gates.has("Q") and not gates.Q.open and gates.Q.p.distance_to(p) < 2.3 and tip == "":
		tip = "The wall sounds hollow here..."
	for q in lampada:
		if not q.n:
			continue
		if q.real:
			q.n.rotation.z = 0.05 * sin(g.t * 2.0)       # it snores
		else:
			q.n.rotation.y += dt * 0.8
		if q.p.distance_to(p) < 1.9 and not g.busy:
			tip = "%s to take this lamp" % k
			if use:
				use = false
				choose_lamp(q)
				break
	if not gates["2"].open:
		for b in bowls:
			if b.lit or b.p.distance_to(p) > 2.6:
				continue
			tip = "%s to light it" % hold
			b.k = b.k + dt / 1.0 if g.down(KEY_E, "use") else maxf(0, b.k - dt)
			if b.k >= 1:
				g.light_fire(b)
				b.lit = true
				lit += 1
				Game.play("magic", 1.2)
				g.burst(b.p + Vector3(0, 1.8, 0), 30, Color(2.2, 1.2, 0.4), 4)
				if lit >= bowls.size():
					swing_open("2")
					g.hud.say("All the fires burn. The last gate opens!", 3.6)
				else:
					g.hud.say("Lit %d of %d" % [lit, bowls.size()], 2.0)
					g.ambush(b.p, 2 + ix / 3)
	if chest.has("s") and chest.s:
		chest.s.rotation.y += dt * 1.5
		if chest.p.distance_to(p) < 2.2:
			tip = "%s to open the treasure chest" % k
			if use:
				use = false
				done.got.append("chest")
				chest.s.queue_free()
				chest.s = null
				Game.play("win")
				g.burst(chest.p + Vector3(0, 1, 0), 50, Color(2, 1.7, 0.6), 6)
				g.earn(40 + ix * 8, 4)
				g.hud.say("Treasure!  +%d coins  +4 gems" % (40 + ix * 8), 3.4)
				g.remember()
	if hidden.get("n"):
		hidden.n.rotation.y += dt
		if hidden.p.distance_to(p) < 1.7:
			hidden.n.queue_free()
			hidden.n = null
			done.got.append("stone")
			g.take_stone(stone_kind(2))
	if relic.n:
		relic.n.rotation.y += dt
		if relic.p.distance_to(p) < 2.8:
			if not guard.dead:
				tip = "The guardian protects it"
			else:
				tip = "%s to take the lost power" % k
				if use:
					use = false
					done.got.append("relic")
					relic.n.queue_free()
					relic.n = null
					g.take_relic(id)
	elif relic.p.distance_to(p) < 3.2:
		tip = "%s to go straight back outside" % k
		if use:
			leave()
			return
	if start.distance_to(p) < 2.2 and tip == "":
		tip = "%s to go outside" % k
		if use and not g.busy:
			leave()
			return
	watch_guard(dt, ix)
	g.hud.hint = tip if not g.busy else ""

func traps(dt: float, ix: int) -> void:
	var p: Vector3 = g.pos
	var beat := 2.7 - ix * 0.08
	for q in spikes:
		if absf(q.p.x - p.x) + absf(q.p.z - p.z) > 30:
			continue
		var u := fmod(g.t + q.o, beat)
		var up := smoothstep(0.0, 0.07, u) * (1.0 - smoothstep(0.75, 1.0, u))
		var warn := 0.16 * smoothstep(beat - 0.55, beat - 0.45, u)
		q.n.position.y = AT.y - 0.52 + maxf(up * 0.92, warn)
		if up < 0.5:
			q.hit = false
		elif not q.hit and absf(q.p.x - p.x) < 1.05 and absf(q.p.z - p.z) < 1.05 and p.y < AT.y + 0.55:
			q.hit = true
			if u < 0.12:
				Game.play("slash", 1.4)
			g.hurt(11.0 + ix * 1.6, q.p + Vector3(0.1, 0, 0.1))
	for q in fires:
		if absf(q.p.x - p.x) + absf(q.p.z - p.z) > 34:
			q.m.set_shader_parameter("k", 0.0)
			continue
		var u := fmod(g.t + q.o, 3.2)
		var on := smoothstep(0.35, 0.6, u) * (1.0 - smoothstep(1.35, 1.6, u))
		var hiss := 0.22 * smoothstep(0.0, 0.1, u) * (1.0 - smoothstep(0.5, 0.6, u))
		q.m.set_shader_parameter("k", maxf(on, hiss))
		if on > 0.6 and absf(q.p.x - p.x) < 0.95 and absf(q.p.z - p.z) < 0.95:
			g.hurt(10.0 + ix * 1.5, q.p + Vector3(0.1, 0, 0.1))

## Hitting a cracked wall or a jar.
func strike(at_: Vector3) -> void:
	for w in ["F", "Q"]:
		if gates.has(w) and not gates[w].open and gates[w].p.distance_to(at_) < 2.6:
			gates[w].hp -= 1
			Game.play("thud", 0.7)
			g.burst(gates[w].p.lerp(at_, 0.5) + Vector3(0, 0.6, 0), 14, Color(1.0, 0.9, 0.8), 4)
			if gates[w].hp <= 0:
				swing_open(w)
	for i in range(urns.size() - 1, -1, -1):
		var q: Dictionary = urns[i]
		if q.p.distance_to(at_) < 1.7:
			Game.play("shutter", 1.5)
			g.burst(q.p + Vector3(0, 0.6, 0), 18, Color(1.3, 0.8, 0.5), 4)
			q.n.queue_free()
			done.got.append(q.id)
			urns.remove_at(i)
			var luck := randf()
			if luck < 0.35:
				g.hp = minf(g.max_hp(), g.hp + 18)
				g.food = minf(100.0, g.food + 20)
				g.hud.say("A snack! +18 health", 1.6)
			elif luck < 0.5:
				g.snacks += 1
				g.hud.say("You found a snack for later.", 1.6)
			else:
				g.spill(q.p, 5, int(luck > 0.9))

func watch_guard(dt: float, ix: int) -> void:
	if guard.dead:
		if g.hud.show_boss > 0 and not g.boss_on:
			g.hud.show_boss = 0.0
			g.hud.boss_name = Lore.BOSS[g.W0.boss].name
			g.hud.title("GUARDIAN DEFEATED", "Take the lost power from the stone.", 3.0)
			Game.play("win")
			g.checkpoint = guard.home + Vector3(0, 0.05, 4)
			g.remember()
		return
	if not guard.seen:
		return
	if g.hud.show_boss < 1.0:
		g.hud.boss_name = Lore.GUARDS[id][0]
		g.hud.show_boss = 1.0
		g.hud.title(Lore.GUARDS[id][0], "Guardian of the lost power", 2.8)
		var a: Vector3 = gates["1"].p
		var b: Vector3 = gates["2"].p
		g.checkpoint = (a if a.distance_to(guard.home) < b.distance_to(guard.home) else b) + Vector3(0, 0.05, 3)
		guard_t = 2.5
	g.hud.boss = clampf(guard.hp / guard.max, 0, 1)
	guard_t -= dt * (0.35 if g.slow_t > 0 else 1.0)
	var part: float = guard.hp / guard.max
	if called < 2 and part < [0.62, 0.3][called]:
		called += 1
		Game.play("roar", 0.8)
		g.hud.say("It calls for help!", 2.0)
		g.ambush(g.pos, 2 + ix / 4)
	if guard_t <= 0 and guard.stun <= 0 and guard.root <= 0:
		guard_t = 5.0 - ix * 0.12 - (1.0 if part < 0.4 else 0.0)
		var c := Color(Lore.RELICS[id].color)
		match randi() % (3 if part < 0.75 else 2):
			0:
				Game.play("roar", 1.2)
				for i in 4 + ix / 2:
					var q: Vector3 = near_free(g.pos, 0.2, 6.0) if i > 0 else g.pos
					if q != Vector3.INF:
						g.ring(q, 1.7, 1.05 + i * 0.12, guard.dmg * 0.6, "slam", Vector3.ZERO, 0.0, c)
			1:
				Game.play("roar", 1.4)
				var from: Vector3 = guard.p + Vector3(0, 1.8, 0)
				var v: Vector3 = (g.pos + Vector3(0, 0.9, 0) - from).normalized()
				var n := 3 + ix / 3
				for i in n:
					g.shoot(from, v.rotated(Vector3.UP, (i - (n - 1) / 2.0) * 0.24) * (8.5 + ix * 0.3), guard.dmg * 0.55, "#" + c.to_html(false), 0.3)
			2:
				Game.play("rumble", 1.3)
				for i in 3:
					var a: float = atan2(g.pos.x - guard.p.x, g.pos.z - guard.p.z) + (i - 1) * 0.6
					g.ring(guard.p, 1.1, 1.1, guard.dmg * 0.75, "line", Vector3(sin(a), 0, cos(a)), 16.0, c)

## What is still to do inside, in words.
func goal_text() -> String:
	if has("relic"):
		return "%s     The lost power is yours" % door[3]
	if guard.dead:
		return "Take the lost power from the stone"
	if gates["2"].open and gates["1"].open:
		return "Defeat the guardian"
	if not gates["2"].open and near_open_fires():
		return "Light all the fire bowls     %d / %d" % [lit, bowls.size()]
	return "%s     Find a way deeper inside" % door[3]

## The little list while you are inside.
func todo_rows() -> Array:
	var l := [[g.hud.icon("i_goldkey"), "Golden key", has("key")], [g.hud.icon("i_torch"), "Fire bowls  %d / %d" % [lit, bowls.size()], gates["2"].open], [g.hud.icon("i_lever"), "Lever", gates["1"].open], [g.hud.icon("i_coin"), "Treasure chest", has("chest")]]
	l.append([g.hud.icon("i_crystal"), "Hidden room", has("stone")])
	l.append([g.hud.icon("r_" + id), "Guardian and power", has("relic")])
	return l

func near_open_fires() -> bool:
	return lit > 0 or bowls.any(func(b): return b.p.distance_to(g.pos) < 16)
