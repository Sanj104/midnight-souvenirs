extends RefCounted
## Builds every model from simple shapes, so there are no big files to load.
const SHIRTS := [Color("ff6b5e"), Color("ffb52e"), Color("7a6cf0"), Color("2fbf8f")]
const HATS := [Color("2aa7c9"), Color("f2577d"), Color("ffd23f"), Color("4b4f8f")]
const PACKS := [Color("ffd23f"), Color("ff8a3d"), Color("63c76a"), Color("b07be8")]
static var mats := {}
static var meshes := {}

static func mat(c: Color, glow := 0.0) -> StandardMaterial3D:
	var k := "%s%.2f" % [c.to_html(), glow]
	if not mats.has(k):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.9
		m.metallic_specular = 0.15
		m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
		if c.a < 1.0:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		if glow > 0.0:
			m.emission_enabled = true
			m.emission = c
			m.emission_energy_multiplier = glow
		mats[k] = m
	return mats[k]

static func shape(n: String) -> Mesh:
	if meshes.has(n):
		return meshes[n]
	var m: Mesh
	match n:
		"ball":
			m = SphereMesh.new()
			m.radius = 0.5
			m.height = 1.0
			m.radial_segments = 24
			m.rings = 12
		"box":
			m = BoxMesh.new()
		"tube", "cone", "roof", "taper":
			m = CylinderMesh.new()
			m.height = 1.0
			m.bottom_radius = 0.5
			m.top_radius = {"tube": 0.5, "cone": 0.0, "roof": 0.06, "taper": 0.36}[n]
			m.radial_segments = 4 if n == "roof" else 16
			m.rings = 1
		"pill":
			m = CapsuleMesh.new()
			m.radius = 0.5
			m.height = 2.0
			m.radial_segments = 16
			m.rings = 4
		"ring":
			m = TorusMesh.new()
			m.inner_radius = 0.42
			m.outer_radius = 0.5
			m.rings = 24
			m.ring_segments = 8
	meshes[n] = m
	return m

static func add(parent: Node3D, kind: String, c: Color, pos: Vector3, size := Vector3.ONE, rot := Vector3.ZERO, glow := 0.0) -> MeshInstance3D:
	var i := MeshInstance3D.new()
	i.mesh = shape(kind)
	i.material_override = mat(c, glow)
	i.position = pos
	i.rotation_degrees = rot
	i.scale = size
	if c.a < 1.0:
		i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(i)
	return i

static func pivot(parent: Node3D, pos: Vector3, rot := Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	n.rotation_degrees = rot
	parent.add_child(n)
	return n

## cfg: skin, hair, shirt, pants, hat, pack, style (hat | bun | short | captain | tails), size
static func person(cfg: Dictionary) -> Node3D:
	var root := Node3D.new()
	var b := pivot(root, Vector3.ZERO)
	var skin: Color = cfg.get("skin", Color("f3bd92"))
	var shirt: Color = cfg.get("shirt", Color.CORAL)
	var pants: Color = cfg.get("pants", Color("3d6fb6"))
	var hair: Color = cfg.get("hair", Color("4a2c20"))
	add(b, "pill", shirt, Vector3(0, 0.72, 0), Vector3(0.52, 0.32, 0.42))
	add(b, "ball", pants, Vector3(0, 0.5, 0), Vector3(0.53, 0.34, 0.44))
	var legs := []
	var arms := []
	for s in [-1, 1]:
		var leg := pivot(b, Vector3(0.13 * s, 0.45, 0))
		add(leg, "pill", skin, Vector3(0, -0.18, 0), Vector3(0.15, 0.17, 0.15))
		add(leg, "ball", cfg.get("shoes", Color("fff6e6")), Vector3(0, -0.36, 0.05), Vector3(0.2, 0.15, 0.31))
		legs.append(leg)
		var arm := pivot(b, Vector3(0.25 * s, 0.9, 0), Vector3(0, 0, 18 * s))
		add(arm, "pill", shirt, Vector3(0, -0.07, 0), Vector3(0.17, 0.1, 0.17))
		add(arm, "pill", skin, Vector3(0, -0.2, 0), Vector3(0.125, 0.15, 0.125))
		add(arm, "ball", skin, Vector3(0, -0.36, 0), Vector3(0.16, 0.16, 0.16))
		arms.append(arm)
	var head := pivot(b, Vector3(0, 1.0, 0))
	add(head, "ball", skin, Vector3(0, 0.36, 0), Vector3(0.86, 0.76, 0.78))
	add(head, "ball", skin, Vector3(0, 0.33, 0.39), Vector3(0.1, 0.09, 0.1))
	var eyes := []
	for s in [-1, 1]:
		add(head, "ball", skin, Vector3(0.42 * s, 0.33, 0), Vector3(0.14, 0.18, 0.12))
		var eye := pivot(head, Vector3(0.16 * s, 0.41, 0.335))
		add(eye, "ball", Color.WHITE, Vector3.ZERO, Vector3(0.2, 0.25, 0.1))
		add(eye, "ball", Color("2b1d1a"), Vector3(-0.015 * s, -0.01, 0.04), Vector3(0.115, 0.16, 0.05))
		add(eye, "ball", Color.WHITE, Vector3(0.02, 0.035, 0.062), Vector3(0.04, 0.05, 0.02))
		eyes.append(eye)
		add(head, "ball", Color("f58f86"), Vector3(0.27 * s, 0.25, 0.27), Vector3(0.13, 0.08, 0.06))
		add(head, "box", hair, Vector3(0.17 * s, 0.6, 0.315), Vector3(0.17, 0.04, 0.05), Vector3(-15, 0, -9 * s))
	add(head, "ball", Color("8c2f39"), Vector3(0.02, 0.19, 0.345), Vector3(0.17, 0.075, 0.05), Vector3(8, 0, 6))
	add(head, "ball", hair, Vector3(0, 0.47, -0.07), Vector3(0.92, 0.72, 0.8))
	match cfg.get("style", "short"):
		"hat":
			var h: Color = cfg.get("hat", HATS[0])
			add(head, "ball", h, Vector3(0, 0.6, -0.04), Vector3(0.96, 0.6, 0.88))
			add(head, "tube", h.darkened(0.15), Vector3(0, 0.62, 0.38), Vector3(0.6, 0.05, 0.44), Vector3(10, 0, 0))
			add(head, "ball", Color("fff6e6"), Vector3(0, 0.92, -0.04), Vector3(0.12, 0.1, 0.12))
			for x in [-0.22, 0.0, 0.2]:
				add(head, "cone", hair, Vector3(x, 0.25, -0.42), Vector3(0.2, 0.26, 0.16), Vector3(-130, 0, x * 60))
		"bun":
			add(head, "ball", hair, Vector3(0, 0.95, -0.12), Vector3(0.36, 0.34, 0.36))
		"tails":
			for s in [-1, 1]:
				add(head, "ball", Color("ffd23f"), Vector3(0.42 * s, 0.6, -0.1), Vector3(0.13, 0.13, 0.13))
				add(head, "ball", hair, Vector3(0.56 * s, 0.48, -0.1), Vector3(0.26, 0.46, 0.26), Vector3(0, 0, 18 * s))
		"captain":
			add(head, "tube", Color("22335c"), Vector3(0, 0.78, 0), Vector3(0.74, 0.2, 0.7))
			add(head, "ball", Color.WHITE, Vector3(0, 0.9, 0), Vector3(0.96, 0.22, 0.92))
			add(head, "ball", Color("ffd23f"), Vector3(0, 0.8, 0.36), Vector3(0.14, 0.14, 0.06))
			add(head, "ball", Color("f4f1ea"), Vector3(0, 0.1, 0.26), Vector3(0.62, 0.36, 0.34))
		_:
			for x in [-0.2, 0.0, 0.2]:
				add(head, "cone", hair, Vector3(x, 0.84, 0.05), Vector3(0.24, 0.24, 0.24), Vector3(25, 0, -x * 90))
	if cfg.has("pack"):
		add(b, "pill", cfg.pack, Vector3(0, 0.76, -0.31), Vector3(0.44, 0.25, 0.28))
		add(b, "pill", (cfg.pack as Color).darkened(0.15), Vector3(0, 0.64, -0.44), Vector3(0.3, 0.12, 0.13))
	root.scale = Vector3.ONE * cfg.get("size", 1.0)
	root.set_meta("p", {"body": b, "legs": legs, "arms": arms, "head": head, "eyes": eyes})
	return root

static func hero() -> Node3D:
	var d: Dictionary = Engine.get_main_loop().root.get_node("Game").data
	return person({"style": "hat", "shirt": SHIRTS[d.shirt], "hat": HATS[d.hat], "pack": PACKS[d.pack], "pants": Color("355c9e")})

## mode: idle | walk | swim | air | sit
static func animate(p: Node3D, t: float, mode: String, speed := 1.0) -> void:
	var m: Dictionary = p.get_meta("p")
	var b: Node3D = m.body
	var sw := 0.0
	b.rotation.x = lerp_angle(b.rotation.x, 1.0 if mode == "swim" else 0.0, 0.15)
	b.position.y = 0.0
	b.scale = Vector3(1, 1.0 + sin(t * 2.4) * 0.015, 1)
	match mode:
		"walk":
			sw = sin(t * 11.0 * speed) * 0.8
			b.position.y = absf(cos(t * 11.0 * speed)) * 0.07
		"swim":
			sw = sin(t * 7.0) * 0.6
		"air":
			sw = 0.7
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		m.legs[i].rotation.x = -1.45 if mode == "sit" else sw * s
		m.arms[i].rotation.x = -2.3 - sw * s if mode == "swim" else (-2.4 if mode == "air" else -sw * s)
	m.head.rotation.z = sin(t * 1.7) * 0.04
	var blink := fmod(t + float(p.get_instance_id() % 7), 3.6) < 0.12
	for e in m.eyes:
		e.scale.y = 0.12 if blink else 1.0

static func shadow_creature(parent: Node3D) -> Node3D:
	var n := pivot(parent, Vector3.ZERO)
	add(n, "ball", Color("15111f"), Vector3(0, 0.35, 0), Vector3(0.62, 0.7, 0.56))
	for s in [-1, 1]:
		add(n, "cone", Color("15111f"), Vector3(0.17 * s, 0.73, 0), Vector3(0.2, 0.32, 0.18), Vector3(0, 0, -16 * s))
		add(n, "ball", Color("fff3a0"), Vector3(0.12 * s, 0.42, 0.25), Vector3(0.12, 0.16, 0.07), Vector3.ZERO, 2.0)
	return n

static func shell(parent: Node3D, c: Color, glow := 0.0) -> Node3D:
	var n := pivot(parent, Vector3.ZERO)
	for i in 5:
		var a := (i - 2) * 0.42
		add(n, "ball", c if i % 2 == 0 else c.lightened(0.45), Vector3(sin(a) * 0.17, 0.08 + cos(a) * 0.17, 0), Vector3(0.14, 0.4, 0.14), Vector3(0, 0, -rad_to_deg(a)), glow)
	add(n, "ball", c.lightened(0.45), Vector3.ZERO, Vector3(0.2, 0.1, 0.12), Vector3.ZERO, glow)
	return n
