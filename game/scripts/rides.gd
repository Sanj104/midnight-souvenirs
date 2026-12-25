extends RefCounted
## Bicycles, scooters and snow scooters, and the glowing charms. All shaped here from simple solids with painted colours.
const KINDS := {"bike": {"name": "bicycle", "speed": 13.0, "seat": 0.86, "color": "e0483c"}, "scooter": {"name": "scooter", "speed": 16.0, "seat": 0.80, "color": "38b6b0"}, "snow": {"name": "snow scooter", "speed": 15.0, "seat": 0.80, "color": "e8862e"}}
const WHERE := {"maldives": ["bike", "scooter"], "norway": ["snow", "snow"], "florence": ["scooter", "bike"], "japan": ["bike", "bike"], "london": ["bike", "scooter"], "home": ["bike", "bike"]}
const GIFTS := {"swift": {"name": "Swift Feet", "text": "You run like the wind!", "time": 20.0, "color": "35c8ff"}, "magnet": {"name": "Coin Magnet", "text": "Coins and gems fly to you!", "time": 25.0, "color": "ff5a4d"}, "double": {"name": "Lucky Star", "text": "Every coin counts double!", "time": 25.0, "color": "ffc52e"}}

var v := PackedVector3Array()
var n := PackedVector3Array()
var c := PackedColorArray()
var ix := PackedInt32Array()

func add(m: Mesh, at: Transform3D, col: Color) -> void:
	var a := m.surface_get_arrays(0)
	var base := v.size()
	var nb := at.basis.inverse().transposed()
	var k := col.srgb_to_linear()
	for p in a[Mesh.ARRAY_VERTEX]:
		v.append(at * p)
		c.append(k)
	for q in a[Mesh.ARRAY_NORMAL]:
		n.append((nb * q).normalized())
	for i in a[Mesh.ARRAY_INDEX]:
		ix.append(base + i)

func done(mat: Material, parent: Node3D, at := Vector3.ZERO) -> MeshInstance3D:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_COLOR] = c
	a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	v = PackedVector3Array()
	n = PackedVector3Array()
	c = PackedColorArray()
	ix = PackedInt32Array()
	var i := MeshInstance3D.new()
	i.mesh = m
	i.material_override = mat
	i.position = at
	parent.add_child(i)
	return i

func tube(a: Vector3, b: Vector3, r: float, col: Color, r2 := -1.0) -> void:
	var m := CylinderMesh.new()
	m.bottom_radius = r
	m.top_radius = r if r2 < 0 else r2
	m.height = a.distance_to(b)
	m.radial_segments = 10
	m.rings = 1
	var y := (b - a).normalized()
	var x := y.cross(Vector3(0, 0, 1) if absf(y.z) < 0.9 else Vector3(1, 0, 0)).normalized()
	add(m, Transform3D(Basis(x, y, x.cross(y)), (a + b) / 2), col)

func blob(p: Vector3, s: Vector3, col: Color, turn := 0.0) -> void:
	var m := SphereMesh.new()
	m.radius = 0.5
	m.height = 1.0
	m.radial_segments = 16
	m.rings = 10
	add(m, Transform3D(Basis(Vector3(0, 0, 1), turn).scaled_local(s), p), col)

func brick(p: Vector3, s: Vector3, col: Color, turn := 0.0) -> void:
	var m := BoxMesh.new()
	m.size = s
	add(m, Transform3D(Basis(Vector3(0, 0, 1), turn), p), col)

func hoop(r: float, w: float, col: Color, p := Vector3.ZERO) -> void:
	var m := TorusMesh.new()
	m.outer_radius = r
	m.inner_radius = r - w
	m.rings = 26
	m.ring_segments = 8
	add(m, Transform3D(Basis(Vector3(1, 0, 0), PI / 2), p), col)

func vehicle(kind: String, mat: Material) -> Dictionary:
	var root := Node3D.new()
	var K: Dictionary = KINDS[kind]
	var body := Color(K.color)
	var dark := Color("2a2d38")
	var steel := Color("c9d2dc")
	var cream := Color("fff0d2")
	var leather := Color("7a4526")
	var wheels := []
	var fork := Node3D.new()
	root.add_child(fork)
	if kind == "bike":
		var R := 0.34
		var bb := Vector3(0.02, 0.30, 0)
		var seat := Vector3(-0.16, 0.76, 0)
		var head := Vector3(0.40, 0.80, 0)
		for q in [[bb, seat], [bb, Vector3(0.44, 0.66, 0)], [Vector3(-0.13, 0.68, 0), head]]:
			tube(q[0], q[1], 0.024, body)
		for s in [-0.05, 0.05]:
			tube(bb + Vector3(0, 0, s * 0.6), Vector3(-0.52, R, s), 0.014, body)
			tube(seat + Vector3(0.02, -0.1, s * 0.5), Vector3(-0.52, R, s), 0.013, body)
		blob(seat + Vector3(-0.02, 0.05, 0), Vector3(0.30, 0.09, 0.19), leather)
		blob(seat + Vector3(-0.11, 0.05, 0), Vector3(0.17, 0.10, 0.25), leather)
		hoop(0.10, 0.02, steel, bb + Vector3(0, 0, 0.05))
		brick(Vector3(-0.50, 0.72, 0), Vector3(0.34, 0.025, 0.2), steel)
		for s in [-0.09, 0.09]:
			tube(Vector3(-0.56, 0.71, s), Vector3(-0.52, R, s * 0.6), 0.01, steel)
		var g := TorusMesh.new()
		for a in 9:   # rear mudguard
			var u := 0.5 + a * 0.24
			blob(Vector3(-0.52, R, 0) + Vector3(cos(u), sin(u), 0) * (R + 0.045), Vector3(0.1, 0.03, 0.085), body, u + PI / 2)
		done(mat, root)
		fork.position = Vector3(0.40, 0, 0)
		for s in [-0.055, 0.055]:
			tube(Vector3(0.02, 0.70, s), Vector3(0.17, R, s), 0.014, steel)
		tube(Vector3(0.02, 0.68, 0), Vector3(-0.03, 0.98, 0), 0.02, steel)
		tube(Vector3(-0.02, 0.98, -0.25), Vector3(-0.02, 0.98, 0.25), 0.014, steel)
		for s in [-0.25, 0.25]:
			tube(Vector3(-0.02, 0.98, s), Vector3(-0.15, 0.95, s * 1.05), 0.022, leather)
		brick(Vector3(0.17, 0.86, 0), Vector3(0.24, 0.18, 0.32), Color("c98f4e"))   # basket
		brick(Vector3(0.17, 0.955, 0), Vector3(0.27, 0.03, 0.35), Color("8a5a2c"))
		blob(Vector3(0.12, 0.72, 0), Vector3(0.1, 0.1, 0.1), Color("ffe9a0"))
		done(mat, fork)
		for q in [[root, Vector3(-0.52, R, 0)], [fork, Vector3(0.17, R, 0)]]:
			hoop(R, 0.045, dark)
			hoop(R - 0.04, 0.018, steel)
			for a in 8:
				tube(Vector3.ZERO, Vector3(cos(a * PI / 4), sin(a * PI / 4), 0) * (R - 0.05), 0.005, steel)
			tube(Vector3(0, 0, -0.045), Vector3(0, 0, 0.045), 0.03, steel)
			wheels.append(done(mat, q[0], q[1]))
	else:
		var snow := kind == "snow"
		var R := 0.24
		brick(Vector3(0.12, 0.27, 0), Vector3(0.62, 0.07, 0.34), dark)
		blob(Vector3(-0.42, 0.46, 0), Vector3(0.78, 0.46, 0.42), body, -0.1)
		blob(Vector3(-0.30, 0.30, 0), Vector3(0.6, 0.24, 0.36), body.darkened(0.15))
		blob(Vector3(-0.32, 0.72, 0), Vector3(0.66, 0.16, 0.34), leather)
		blob(Vector3(-0.16, 0.73, 0), Vector3(0.36, 0.13, 0.28), leather.lightened(0.08))
		blob(Vector3(-0.80, 0.54, 0), Vector3(0.09, 0.10, 0.18), Color("ff4a3a"))
		brick(Vector3(-0.68, 0.74, 0), Vector3(0.30, 0.03, 0.26), steel)
		brick(Vector3(-0.68, 0.87, 0), Vector3(0.30, 0.22, 0.30), cream)
		brick(Vector3(-0.68, 0.99, 0), Vector3(0.32, 0.03, 0.32), body)
		blob(Vector3(0.46, 0.60, 0), Vector3(0.16, 0.86, 0.50), body, 0.24)
		blob(Vector3(0.40, 0.58, 0), Vector3(0.10, 0.70, 0.36), cream, 0.24)
		tube(Vector3(-0.30, 0.20, 0.22), Vector3(-0.72, 0.26, 0.22), 0.045, steel)
		if snow:
			for a in 12:
				var u := a / 11.0
				brick(Vector3(lerpf(-0.78, 0.05, u), 0.07, 0), Vector3(0.06, 0.13, 0.30), dark)
			brick(Vector3(-0.36, 0.15, 0), Vector3(0.9, 0.1, 0.26), dark)
		done(mat, root)
		fork.position = Vector3(0.44, 0, 0)
		tube(Vector3(0.10, 0.32, 0), Vector3(-0.08, 1.02, 0), 0.035, steel)
		blob(Vector3(-0.05, 0.98, 0), Vector3(0.24, 0.17, 0.26), body)
		blob(Vector3(0.07, 0.97, 0), Vector3(0.09, 0.15, 0.15), Color("fff0b0"))
		tube(Vector3(-0.10, 1.03, -0.30), Vector3(-0.10, 1.03, 0.30), 0.016, steel)
		for s in [-0.27, 0.27]:
			tube(Vector3(-0.10, 1.03, s * 0.8), Vector3(-0.13, 1.03, s * 1.15), 0.028, dark)
			tube(Vector3(-0.09, 1.03, s * 0.8), Vector3(-0.03, 1.20, s), 0.008, steel)
			blob(Vector3(-0.03, 1.22, s), Vector3(0.03, 0.09, 0.13), steel)
		if snow:
			for s in [-0.2, 0.2]:
				tube(Vector3(0.10, 0.36, s * 0.4), Vector3(0.10, 0.06, s), 0.025, steel)
				brick(Vector3(0.10, 0.035, s), Vector3(0.70, 0.04, 0.11), cream)
				brick(Vector3(0.50, 0.095, s), Vector3(0.18, 0.035, 0.11), cream, 0.75)
		else:
			blob(Vector3(0.10, R + 0.16, 0), Vector3(0.46, 0.20, 0.19), body, -0.15)
		done(mat, fork)
		if not snow:
			for q in [[root, Vector3(-0.50, R, 0)], [fork, Vector3(0.12, R, 0)]]:
				hoop(R, 0.10, dark)
				tube(Vector3(0, 0, -0.05), Vector3(0, 0, 0.05), R - 0.08, cream)
				for a in 5:
					tube(Vector3(cos(a * TAU / 5), sin(a * TAU / 5), 0) * 0.08 + Vector3(0, 0, -0.056), Vector3(cos(a * TAU / 5), sin(a * TAU / 5), 0) * 0.08 + Vector3(0, 0, 0.056), 0.022, steel)
				wheels.append(done(mat, q[0], q[1]))
	return {"kind": kind, "n": root, "fork": fork, "wheels": wheels, "speed": K.speed, "seat": K.seat, "name": K.name, "roll": 0.34 if kind == "bike" else 0.24}

## A charm: a small solid symbol inside a coloured ring.
func charm(kind: String, mat: Material) -> Node3D:
	var root := Node3D.new()
	var col := Color(GIFTS[kind].color)
	match kind:
		"swift":
			for q in [[Vector3(0.10, 0.30, 0), Vector3(-0.13, 0.0, 0)], [Vector3(-0.13, 0.0, 0), Vector3(0.13, 0.02, 0)], [Vector3(0.13, 0.02, 0), Vector3(-0.10, -0.32, 0)]]:
				tube(q[0], q[1], 0.055, Color("fff6c8"))
				blob(q[0], Vector3.ONE * 0.11, Color("fff6c8"))
				blob(q[1], Vector3.ONE * 0.11, Color("fff6c8"))
		"magnet":
			for k in 11:
				var a := PI + k * PI / 10
				blob(Vector3(cos(a), sin(a), 0) * 0.17 + Vector3(0, -0.02, 0), Vector3(0.14, 0.14, 0.14), Color("e8372c"))
			for s in [-0.17, 0.17]:
				tube(Vector3(s, -0.02, 0), Vector3(s, 0.14, 0), 0.07, Color("e8372c"))
				tube(Vector3(s, 0.14, 0), Vector3(s, 0.25, 0), 0.07, Color("f4f6fa"))
		"double":
			var pts := []
			for k in 10:
				pts.append(Vector3(sin(k * PI / 5), cos(k * PI / 5), 0) * (0.32 if k % 2 == 0 else 0.14))
			for k in 10:
				var p: Vector3 = pts[k]
				var q: Vector3 = pts[(k + 1) % 10]
				for s in [-1.0, 1.0]:
					var f := Vector3(0, 0, 0.12 * s)
					var tri := [p, f, q] if s > 0 else [q, f, p]
					var nn := (tri[2] - tri[0] as Vector3).cross(tri[1] - tri[0]).normalized()
					if nn.z * s < 0:
						nn = -nn
					for e in tri:
						ix.append(v.size())
						v.append(e)
						n.append(nn)
						c.append(Color("ffcf38").srgb_to_linear())
	hoop(0.50, 0.05, col)
	done(mat, root)
	return root
