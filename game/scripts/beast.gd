extends Node3D
## Creatures that do not walk like people: four legs, many legs, or wings.
static var book := {}
var model := ""
var info := {}
var parts := {}
var legs := []
var mat: ShaderMaterial
var body: Node3D
var t := randf() * 9
var phase := 0.0
var speed := 0.0
var spin := 0.0
var heading := 0.0
var roam := true
var state := "idle"
var goal := [0.0]
var low := 0.0
var stretch := 0.0
var eyes := []
const C := 0.01

func setup(n: String, m: ShaderMaterial, _wear := false) -> void:
	if book.is_empty():
		book = JSON.parse_string(FileAccess.get_file_as_string("res://world/beasts.json"))
	model = n
	mat = m
	info = book[n]
	var found := {}
	var src: Node = load("res://world/mon/%s.glb" % n).instantiate()
	for q in src.find_children("*", "MeshInstance3D", true, false):
		found[String(q.name).to_lower()] = q.mesh
	src.free()
	body = Node3D.new()
	add_child(body)
	var k: float = C / 0.0085     # the sculptor works in its own units
	piece("body", found.body, body, Vector3.ZERO)
	body.scale = Vector3.ONE * k
	var hold: Node3D = parts.body
	match info.rig:
		"quad":
			hold = piece("head", found.head, body, Vector3(info.head[0], info.head[1], 0) * 0.0085)
			piece("jaw", found.jaw, hold, Vector3.ZERO)
			piece("tail", found.tail, body, Vector3(info.tail[0], info.tail[1], 0) * 0.0085)
			for q in info.legs:
				for s in [-1.0, 1.0]:
					leg(found, Vector3(q[0], -2, q[1] * s) * 0.0085, 0.0)
		"crab":
			var pairs := int(info.n / 2)
			for i in pairs:
				for s in [-1.0, 1.0]:
					var a: float = lerpf(-0.75, 0.75, i / float(maxi(1, pairs - 1)))
					leg(found, Vector3(sin(a) * info.r * 0.9, 0, cos(a) * info.r * s) * 0.0085, -s * (PI / 2 - a * 0.8))
			if info.claw:
				for s in [-1.0, 1.0]:
					var a := piece("arm%d" % int(s), found.arm, body, Vector3(info.r * 0.8, 0, info.r * 0.8 * s) * 0.0085)
					a.rotation.y = -0.35 * s
		"fly":
			if found.has("wing"):
				for s in [-1.0, 1.0]:
					var w := piece("wing%d" % int(s), found.wing, body, Vector3(0, 4, 5 * s) * 0.0085)
					w.scale.z = s
			if info.glow != "" and Game.light == 0:
				var o := OmniLight3D.new()
				o.light_color = Color(info.glow)
				o.light_energy = 1.6
				o.omni_range = 5
				o.shadow_enabled = false
				body.add_child(o)
	var em := StandardMaterial3D.new()
	em.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	em.albedo_color = Color(info.eye)
	for s in [-1.0, 1.0]:
		var e := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = info.es * 0.0085
		sm.height = sm.radius * 2
		sm.radial_segments = 10
		sm.rings = 5
		e.mesh = sm
		e.material_override = em
		e.position = Vector3(info.eyes[0], info.eyes[1], info.eyes[2] * s) * 0.0085
		hold.add_child(e)
		eyes.append(e)
	set_meta("eye", em)
	apply(0)

func piece(n: String, m: Mesh, to: Node3D, p: Vector3) -> MeshInstance3D:
	var i := MeshInstance3D.new()
	i.mesh = m
	i.material_override = mat
	i.position = p
	to.add_child(i)
	parts[n] = i
	return i

func leg(found: Dictionary, p: Vector3, yaw: float) -> void:
	var hold := Node3D.new()
	hold.position = p
	hold.rotation.y = yaw
	body.add_child(hold)
	var a := MeshInstance3D.new()
	a.mesh = found.leg
	a.material_override = mat
	hold.add_child(a)
	var b := MeshInstance3D.new()
	b.mesh = found.shank
	b.material_override = mat
	b.position = (Vector3(-2, -info.knee, 0) if info.rig == "quad" else Vector3(18, 9, 0)) * 0.0085
	a.add_child(b)
	legs.append([a, b])

func pose(n: String) -> void:
	state = "wind" if n in ["a1w", "a2w", "a3w"] else ("hit" if n in ["a1", "a2", "a3"] else n)

func stride(_a: float) -> void:
	state = "go"

func eye_tint(_c: Color) -> void:
	pass

func apply(dt: float, _rate := 14.0) -> void:
	t += dt
	var k := 1 - exp(-14 * dt) if dt > 0 else 1.0
	low = lerpf(low, {"wind": 1.0, "down": 1.6, "hurt": 0.5}.get(state, 0.0), k)
	stretch = lerpf(stretch, 1.0 if state == "hit" else 0.0, k * 1.4 if k < 0.6 else k)
	var h: float = info.h * 0.0085
	var kk := C / 0.0085
	match info.rig:
		"quad":
			var run := clampf(speed / 6.0, 0, 1)
			body.position.y = (h + 0.02 - low * 0.13 * h / 0.5 + absf(sin(phase)) * 0.05 * run + stretch * 0.12) * kk
			body.rotation.z = -low * 0.12 + stretch * 0.22 + sin(phase * 2) * 0.05 * run - (0.0 if state != "down" else 0.1)
			body.rotation.x = 1.4 * smoothstep(0, 1, spin / 1.5) if spin != 0 else 0.0
			for i in 4:
				var ph: float = phase + [0.0, PI, PI, 0.0][i] + (0.6 if i < 2 else 0.0) * run
				var A := lerpf(0.42, 0.85, run) if state == "go" else 0.0
				var up := maxf(0, cos(ph)) * A
				var front := i < 2
				legs[i][0].rotation.z = lerp_angle(legs[i][0].rotation.z, sin(ph) * A * 0.8 + low * (0.7 if front else -0.7) + stretch * (1.1 if front else -0.9), k)
				legs[i][1].rotation.z = lerp_angle(legs[i][1].rotation.z, -up * 1.2 - low * (1.2 if front else -1.2) + stretch * (0.2 if front else 0.3), k)
			parts.head.rotation.z = lerpf(parts.head.rotation.z, sin(t * 1.7) * 0.05 - low * 0.25 + stretch * 0.15, k)
			parts.jaw.rotation.z = lerpf(parts.jaw.rotation.z, -0.1 - low * 0.45 - stretch * 0.7, k)
			parts.tail.rotation = Vector3(0, sin(t * 3 + phase) * (0.2 + 0.3 * low), 0.15 + stretch * 0.4)
		"crab":
			body.position.y = (h * (1 - 0.25 * low) + 0.05 * stretch + absf(sin(phase * 2)) * 0.02) * kk
			body.rotation.z = low * 0.25 - stretch * 0.3
			body.rotation.x = PI * smoothstep(0, 1, spin / 1.5) if spin != 0 else 0.0
			for i in legs.size():
				var ph := phase * 2 + (0.0 if (i / 2 + i % 2) % 2 == 0 else PI)
				var A := 0.35 if state == "go" else 0.04
				legs[i][0].rotation.y = sin(ph) * A
				legs[i][0].rotation.z = maxf(0, cos(ph)) * A + 0.05 * sin(t * 2 + i)
			for s in [-1, 1]:
				if parts.has("arm%d" % s):
					parts["arm%d" % s].rotation.z = lerpf(parts["arm%d" % s].rotation.z, 0.1 + 0.7 * low - 0.4 * stretch, k)
		"fly":
			body.position.y = (1.35 + sin(t * 2.3) * 0.12 + low * 0.5 - stretch * 0.45) * kk if state != "down" else maxf(0.2, body.position.y - dt * 4)
			body.rotation.z = -clampf(speed * 0.04, 0, 0.3) + low * 0.5 - stretch * 0.6
			body.rotation.x = spin
			for s in [-1, 1]:
				if parts.has("wing%d" % s):
					parts["wing%d" % s].rotation.x = -s * sin(t * (11 if model != "wasp" else 40)) * (0.75 if model != "wasp" else 0.35)
	rotation.y = lerp_angle(rotation.y, heading, 1 - exp(-11 * dt)) if dt > 0 else heading
