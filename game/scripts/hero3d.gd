extends Node3D
## 3D characters: sculpted parts on the same skeleton and poses as the 2D battle hero.
const POSE := preload("res://scripts/hero2d.gd").POSE
const U := 0.0085
var model := "hero"
var parts := {}
var ang := []
var goal := []
var hip: Node3D
var mat: ShaderMaterial
var t := randf() * 9
var phase := 0.0
var speed := 0.0
var vy := 0.0
var grounded := true
var face := 1.0
var yaw := 0.0
var turn := 0.42              # how far the character is turned toward the camera
var night := 0.0
var power := 0.0
var seat := 0.0                # height of the saddle while riding
var spin := 0.0
var cloth := false
var chains := {}
var ribbon: MeshInstance3D
var pendant: MeshInstance3D
var eyes := []
var roam := false             # open world: turn to any heading instead of left and right
var heading := 0.0
var blade: MeshInstance3D

static var known := {}

# ------------------------------------------------------------ real people: one skinned body on the same thirteen joints
const JOINTS := ["hip", "torso", "head", "uarmF", "farmF", "uarmB", "farmB", "thighF", "shinF", "footF", "thighB", "shinB", "footB"]
const LAMPS := "
global uniform float night_g; global uniform sampler2D lamps_g : filter_nearest, repeat_disable;
vec3 lampglow(vec3 w, vec3 n){ vec3 s = vec3(0.); for(int i=0;i<14;i++){ vec4 p = texelFetch(lamps_g, ivec2(i,0), 0); vec4 c = texelFetch(lamps_g, ivec2(i,1), 0); if(c.a < .01) break; vec3 d = p.xyz - w; float l = dot(d,d); if(l > p.w*p.w) continue; l = sqrt(l); float f = clamp(1. - l/p.w, 0., 1.); f *= f; s += c.rgb*c.a*f*(.3+.7*clamp(dot(n, d/max(l,.001))*.7+.3, 0., 1.)); } return s; }
"
const SKIN_LIGHT := "
void light(){ float nl = dot(NORMAL, LIGHT); float k = smoothstep(-.02,.10,nl)*mix(ATTENUATION,1.,.10); vec3 shade = mix(vec3(.50,.44,.58), vec3(.98), k); DIFFUSE_LIGHT += shade*mix(max(ATTENUATION,.35),1.,.2)*LIGHT_COLOR*.3183*.92; }"
const LINE := "shader_type spatial; render_mode unshaded, cull_front, shadows_disabled; global uniform float night_g; varying vec3 c; void vertex(){ vec4 v = MODELVIEW_MATRIX*vec4(VERTEX,1.); vec3 n = normalize(MODELVIEW_NORMAL_MATRIX*NORMAL); v.xyz += n*clamp(-v.z*.0008, .0010, .007); POSITION = COLOR.a < .5 ? vec4(0.,0.,-9.,1.) : PROJECTION_MATRIX*v; } void fragment(){ ALBEDO = mix(vec3(.10,.045,.05), vec3(.012,.012,.03), night_g); }"
static var body_shader: Shader
static var eye_shader: Shader
static var hair_shader: Shader
static var extra_shader: Shader
static var line_mat: ShaderMaterial
static var line_plain: ShaderMaterial
static var family := {}
var human := false
var skel: Skeleton3D
var skin_mesh: MeshInstance3D
var mats := []
var o := {}
var L1 := 0.391
var L2 := 0.489

static func code(s: String) -> Shader:
	var q := Shader.new()
	q.code = s.replace("void vertex(){", BEND) if own_bend else s
	return q

# ---- Phones: bodies are bent by our own shader. Some phone chips (PowerVR) crash in the engine's way of doing it.
const ROWS := 128
const BEND := "global uniform sampler2D bones_g : filter_nearest, repeat_disable; uniform float row = 0.;
void joint_(inout vec4 x, inout vec4 y, inout vec4 z, float b, float q, int r){ int i = int(b*255.+.5)*3; x += texelFetch(bones_g, ivec2(i,r), 0)*q; y += texelFetch(bones_g, ivec2(i+1,r), 0)*q; z += texelFetch(bones_g, ivec2(i+2,r), 0)*q; }
void vertex(){ { vec4 x_ = vec4(0.); vec4 y_ = vec4(0.); vec4 z_ = vec4(0.); int r_ = int(row+.5); vec4 b_ = CUSTOM0; vec3 q_ = CUSTOM1.xyz / max(dot(CUSTOM1.xyz, vec3(1.)), .01);
joint_(x_,y_,z_,b_.x,q_.x,r_); joint_(x_,y_,z_,b_.y,q_.y,r_); joint_(x_,y_,z_,b_.z,q_.z,r_);
vec4 v_ = vec4(VERTEX, 1.); vec3 n_ = NORMAL; VERTEX = vec3(dot(x_,v_), dot(y_,v_), dot(z_,v_)); NORMAL = normalize(vec3(dot(x_.xyz,n_), dot(y_.xyz,n_), dot(z_.xyz,n_))); } "
static var own_bend := false
static var bone_data := PackedFloat32Array()
static var bone_tex: ImageTexture
static var bone_free := []
static var bone_new := false
var row := -1
var binds := []      # for every joint of the skin: the bone, and how it lay when the skin was made
var glow_eye: ShaderMaterial

static func start_bones(on: bool) -> void:
	own_bend = on
	bone_data.resize(ROWS * 39 * 4 if on else 4)
	bone_free = range(1, ROWS)
	bone_tex = ImageTexture.create_from_image(bone_image())
	RenderingServer.global_shader_parameter_set("bones_g", bone_tex)
	if on:
		RenderingServer.frame_pre_draw.connect(func():
			if bone_new:
				bone_new = false
				bone_tex.update(bone_image()))

static func bone_image() -> Image:
	return Image.create_from_data(39 if own_bend else 1, ROWS if own_bend else 1, false, Image.FORMAT_RGBAF, bone_data.to_byte_array())

## (The three strongest joints of every point: the fourth number does not arrive on the web.)
## The same body, with the joint numbers and weights stored where our own shader can read them.
static func plain_mesh(src: Mesh) -> ArrayMesh:
	var out := ArrayMesh.new()
	for s in src.get_surface_count():
		var a := src.surface_get_arrays(s)
		var n: int = a[Mesh.ARRAY_VERTEX].size()
		var b := PackedByteArray()
		var w := PackedByteArray()
		b.resize(n * 4)
		w.resize(n * 4)
		for i in n * 4:
			b[i] = int(a[Mesh.ARRAY_BONES][i])
			w[i] = roundi(a[Mesh.ARRAY_WEIGHTS][i] * 255.0)
		a[Mesh.ARRAY_BONES] = null
		a[Mesh.ARRAY_WEIGHTS] = null
		a[Mesh.ARRAY_TANGENT] = null
		a[Mesh.ARRAY_CUSTOM0] = b
		a[Mesh.ARRAY_CUSTOM1] = w
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
		out.surface_set_material(s, src.surface_get_material(s))
	return out

func own_skin(K: Dictionary) -> void:
	if not K.has("plain"):
		K.plain = plain_mesh(skin_mesh.mesh)
	var sk: Skin = skin_mesh.skin
	for i in sk.get_bind_count():
		var b := sk.get_bind_bone(i)
		binds.append([b if b >= 0 else skel.find_bone(sk.get_bind_name(i)), sk.get_bind_pose(i)])
	skin_mesh.skeleton = NodePath("")
	skin_mesh.skin = null
	skin_mesh.mesh = K.plain
	row = bone_free.pop_back() if not bone_free.is_empty() else 0
	var line := line_mat.duplicate()
	line.set_shader_parameter("row", float(row))
	mats = mats.map(func(m):
		var c: ShaderMaterial = m.duplicate()
		c.set_shader_parameter("row", float(row))
		c.next_pass = line
		return c)

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and row > 0:
		bone_free.append(row)

func write_bones() -> void:
	if row < 0:
		return
	var at := row * 39 * 4
	for q in binds:
		var x: Transform3D = skel.get_bone_global_pose(q[0]) * q[1]
		for r in 3:
			bone_data[at] = x.basis.x[r]
			bone_data[at + 1] = x.basis.y[r]
			bone_data[at + 2] = x.basis.z[r]
			bone_data[at + 3] = x.origin[r]
			at += 4
	bone_new = true
	if glow_eye:
		glow_eye.set_shader_parameter("c", (get_meta("eye") as StandardMaterial3D).albedo_color)

var villain := false
static var old_look := false
static func is_human(n: String) -> bool:
	if old_look: return false
	return ResourceLoader.exists("res://world/hum/%s.glb" % n)

## Everything one person is made of, read once and shared.
static func person(n: String) -> Dictionary:
	if family.has(n):
		return family[n]
	if not body_shader:
		body_shader = code("shader_type spatial;\n" + LAMPS + "
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic; uniform float aura = 0.; varying vec3 w; varying float sk;
void vertex(){ w = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; sk = COLOR.g; }
void fragment(){ vec3 a = texture(tex, UV).rgb; ALBEDO = a*mix(1., COLOR.r, .5); ROUGHNESS = 1.; SPECULAR = 0.; vec3 nw = (INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz; float rim = smoothstep(.62,.72,1.-clamp(dot(NORMAL,VIEW),0.,1.))*.35; EMISSION = a*lampglow(w,nw) + a*rim*mix(vec3(.16),vec3(.20,.34,.62),night_g)*smoothstep(-.3,.8,nw.y) + a*.10*night_g + rim*aura*vec3(.2,.9,1.3); }" + SKIN_LIGHT)
		eye_shader = code("shader_type spatial;\n" + LAMPS + "
uniform sampler2D tex : source_color, filter_linear_mipmap; varying vec3 w; varying vec3 c;
void vertex(){ w = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; c = pow(COLOR.rgb, vec3(1.7)); }
void fragment(){ vec4 t = texture(tex, UV); vec3 a = mix(t.rgb*1.05, t.rgb*c*2.6, t.a); ALBEDO = a; ROUGHNESS = .12; SPECULAR = .5; vec3 nw = (INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz; EMISSION = a*lampglow(w,nw)*.8 + a*.10; vec3 r = reflect(-VIEW, NORMAL); EMISSION += vec3(.75)*smoothstep(.93,.96,dot(normalize(r), normalize(vec3(-.35,.62,.7)))); }")
		hair_shader = code("shader_type spatial;\nrender_mode cull_disabled;\n" + LAMPS + "
varying vec3 w; varying vec3 c;
void vertex(){ w = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; c = pow(COLOR.rgb, vec3(1.0)); }
void fragment(){ if(!FRONT_FACING) NORMAL = -NORMAL; ALBEDO = c; ROUGHNESS = 1.; SPECULAR = 0.; vec3 nw = (INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz; float rim = smoothstep(.62,.74,1.-clamp(dot(NORMAL,VIEW),0.,1.))*.3; EMISSION = c*lampglow(w,nw) + (c+.03)*rim*mix(vec3(.25),vec3(.25,.40,.70),night_g)*smoothstep(-.2,.7,nw.y) + c*.12*night_g; }" + SKIN_LIGHT)
		extra_shader = hair_shader
		if not line_mat:
			line_mat = ShaderMaterial.new(); line_mat.shader = code(LINE)
	var ms := []
	for q in [[body_shader, "res://world/hum/%s.jpg" % n], [eye_shader, ""], [hair_shader, ""], [extra_shader, ""]]:
		var m := ShaderMaterial.new()
		m.shader = q[0]
		if q[1] != "":
			m.set_shader_parameter("tex", load(q[1]))
		m.next_pass = line_mat
		ms.append(m)
	var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://world/hum/%s.json" % n))
	var joints := {}
	for k in info.o:
		joints[k] = Vector3(info.o[k][0], info.o[k][1], info.o[k][2])
	family[n] = {"scene": load("res://world/hum/%s.glb" % n), "mats": ms, "o": joints, "top": info.top}
	return family[n]

func become(n: String) -> void:
	human = true
	var K := person(n)
	o = K.o
	mats = K.mats
	L1 = o.thighF.y - o.shinF.y
	L2 = o.shinF.y
	var rig: Node3D = K.scene.instantiate()
	add_child(rig)
	skel = rig.find_children("*", "Skeleton3D", true, false)[0]
	skin_mesh = rig.find_children("*", "MeshInstance3D", true, false)[0]
	if own_bend:
		own_skin(K)
	for i in skin_mesh.mesh.get_surface_count():
		var nm: String = skin_mesh.mesh.surface_get_material(i).resource_name
		skin_mesh.set_surface_override_material(i, mats[["body", "eye", "hair", "extra"].find(nm)])
		if nm == "eye":   # a villain: glowing eyes and its own hit flash
			var em := StandardMaterial3D.new()
			em.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			em.cull_mode = BaseMaterial3D.CULL_DISABLED
			em.albedo_color = Color(GLOW[n][0]) if GLOW.has(n) else Color.WHITE
			skin_mesh.set_surface_override_material(i, em)
			if own_bend:
				glow_eye = ShaderMaterial.new()
				glow_eye.shader = code("shader_type spatial; render_mode unshaded, cull_disabled; uniform vec4 c : source_color = vec4(1.); void vertex(){ } void fragment(){ ALBEDO = c.rgb; }")
				glow_eye.set_shader_parameter("row", float(row))
				skin_mesh.set_surface_override_material(i, glow_eye)
			set_meta("eye", em)
			villain = true
	if villain:
		mats = mats.duplicate()
		mats[0] = mats[0].duplicate()
		for i in skin_mesh.mesh.get_surface_count():
			if skin_mesh.mesh.surface_get_material(i).resource_name == "body":
				skin_mesh.set_surface_override_material(i, mats[0])
	skin_mesh.extra_cull_margin = 1.0
	for q in [["torso", "hip"], ["head", "torso"], ["uarmF", "hip"], ["farmF", "uarmF"], ["uarmB", "hip"], ["farmB", "uarmB"], ["thighF", "hip"], ["shinF", "thighF"], ["footF", "shinF"], ["thighB", "hip"], ["shinB", "thighB"], ["footB", "shinB"]]:
		var d := Node3D.new()
		(hip if q[1] == "hip" else parts[q[1]]).add_child(d)
		d.position = o[q[0]] - o[q[1]]
		parts[q[0]] = d
	if not villain:
		set_meta("eye", StandardMaterial3D.new())

## Moves the joints, then hands them to the skin.
func move_body(dt: float) -> void:
	var a := func(i): return deg_to_rad(ang[i])
	var P := parts
	var br := sin(t * 1.7)
	var lean: float = a.call(0) * 0.8 + br * 0.008
	var sway := sin(phase) * clampf(speed / 3, 0, 1)
	P.torso.rotation = Vector3(0, -sway * 0.13, -lean)
	P.head.position = o.head - o.torso
	P.head.rotation = Vector3(0.03 * sin(t * 0.6), sway * 0.11 + 0.10 * sin(t * 0.45) * float(speed < 0.3), -a.call(1) + lean * 0.35)
	var low := 0.0
	for s in ["F", "B"]:
		var side := 1.0 if s == "F" else -1.0
		var ai := 2 if s == "F" else 4
		var li := 6 if s == "F" else 8
		var sh: Vector3 = o["uarm" + s] - o.hip
		P["uarm" + s].position = P.torso.basis * sh + Vector3(0, br * 0.003, 0)
		P["uarm" + s].rotation = Vector3(-0.05 * side, -sway * 0.13, -lean + a.call(ai))
		P["farm" + s].rotation.z = a.call(ai + 1)
		P["thigh" + s].rotation.z = a.call(li)
		P["shin" + s].rotation.z = -a.call(li + 1)
		var g: float = P["thigh" + s].rotation.z + P["shin" + s].rotation.z
		P["foot" + s].rotation.z = -g * (0.9 if grounded else 0.35) - (0.0 if grounded else 0.3)
		low = maxf(low, L1 * cos(a.call(li)) + L2 * cos(g))
	hip.position.y = lerpf(hip.position.y, low if grounded else (L1 + L2) * 0.95, 1 - exp(-26 * dt)) if dt > 0 else low
	hip.rotation.z = -spin
	if spin != 0:
		hip.position.y = (L1 + L2) * 0.55 if absf(spin) < 1.35 or act_spin else 0.14
	if seat > 0:
		hip.position.y = seat
	rotation.y = lerp_angle(rotation.y, heading, 1 - exp(-13 * dt)) if dt > 0 else heading
	var sk := skel
	sk.set_bone_pose_position(0, hip.position)
	sk.set_bone_pose_rotation(0, hip.quaternion)
	for i in range(1, 13):
		var d: Node3D = P[JOINTS[i]]
		sk.set_bone_pose_position(i, d.position)
		sk.set_bone_pose_rotation(i, d.quaternion)
	if own_bend:
		write_bones()
	if cloth or villain:
		mats[0].set_shader_parameter("aura", power if not villain else float(mat.get_shader_parameter("aura") if mat.get_shader_parameter("aura") != null else 0.0))

var act_spin := false

## The sculpted parts of one character, read from disk only once.
static func shapes(n: String) -> Dictionary:
	if known.has(n):
		return known[n]
	var file := "res://world/ppl/%s.glb" % n
	if not ResourceLoader.exists(file):
		file = "res://world/mon/%s.glb" % n
	if not ResourceLoader.exists(file):
		file = "res://world/%s.glb" % n
	var src: Node = load(file).instantiate()
	var found := {}
	for q in src.find_children("*", "MeshInstance3D", true, false):
		found[String(q.name).to_lower()] = q.mesh
	src.free()
	known[n] = found
	return found

func setup(n: String, m: ShaderMaterial, wear := false) -> void:
	model = n
	mat = m
	cloth = wear
	ang = POSE["idle"].duplicate()
	goal = ang.duplicate()
	hip = Node3D.new()
	add_child(hip)
	if is_human(n):
		become(n)
		if wear:
			make_blade()
		apply(0)
		return
	var found := shapes(n)
	for s in ["B", "F"]:
		part("uarm" + s, found.uarm, hip)
		part("farm" + s, found.farm, parts["uarm" + s])
		part("thigh" + s, found.thigh, hip)
		part("shin" + s, found.shin, parts["thigh" + s])
		part("foot" + s, found.foot, parts["shin" + s])
	part("torso", found.torso, hip)
	part("head", found.face, parts["torso"])
	if found.has("hair"):
		part("hair", found.hair, parts["head"])
	if found.has("flap"):
		part("flap", found.flap, hip)
	if found.has("weapon"):
		part("weapon", found.weapon, parts["farmF"])
	if found.has("pack"):
		part("pack", found.pack, parts["torso"])
	draw_face(n)
	if cloth:
		ribbon = MeshInstance3D.new()
		ribbon.mesh = ImmediateMesh.new()
		ribbon.top_level = true
		ribbon.material_override = mat
		add_child(ribbon)
		pendant = MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 2.6 * U
		sm.height = 5.2 * U
		pendant.mesh = sm
		var pm := StandardMaterial3D.new()
		pm.albedo_color = Color("dff6ff")
		pm.emission_enabled = true
		pm.emission = Color("6fe0ff")
		pendant.material_override = pm
		pendant.position = Vector3(16.6, 41, 0) * U
		parts["torso"].add_child(pendant)
		make_blade()
	apply(0)

func make_blade() -> void:
	blade = MeshInstance3D.new()
	var bm := PrismMesh.new()
	bm.size = Vector3(0.1, 0.92, 0.025)
	blade.mesh = bm
	var bt := StandardMaterial3D.new()
	bt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bt.albedo_color = Color(0.7, 1.7, 2.2, 0.0)
	bt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	blade.material_override = bt
	blade.position = Vector3(2, -92, 0) * U
	blade.rotation.z = PI
	blade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parts["farmF"].add_child(blade)

## Looks: eye colour and style, brow colour and mood, mouth.
const LOOKS := {"kai": ["brown_m", "dark_bold", "calm"], "mira": ["brown_f", "dark_up", "grin"], "leo": ["blue_m", "fair_calm", "grin"], "zara": ["dark_f", "dark_up", "smile"], "yuki": ["dark_f", "dark_calm", "smile"], "finn": ["green_m", "red_bold", "smile"],
	"noor": ["gold_f", "dark_calm", "lips"], "mateo": ["dark_m", "dark_up", "grin"], "amara": ["brown_f", "dark_calm", "smile"], "luna": ["grey_f", "fair_calm", "calm"], "rafi": ["dark_o", "white_up", "smile"], "m1": ["dark_f", "dark_up", "smile"], "m2": ["brown_m", "dark_up", "grin"], "m3": ["dark_f", "dark_calm", "lips"],
	"n1": ["blue_f", "fair_up", "smile"], "n2": ["blue_o", "fair_bold", "calm"], "n3": ["grey_o", "white_up", "smile"], "b1": ["dark_m", "dark_up", "grin"], "b2": ["green_f", "dark_calm", "smile"], "b3": ["brown_o", "white_calm", "smile"], "e1": ["dark_o", "dark_bold", "calm"], "e2": ["gold_f", "dark_up", "lips"], "e3": ["dark_m", "dark_calm", "smile"],
	"d1": ["dark_o", "dark_bold", "smile"], "d2": ["green_f", "dark_calm", "lips"], "d3": ["brown_m", "dark_up", "grin"], "f1": ["brown_f", "brown_up", "lips"], "f2": ["dark_o", "brown_bold", "smile"], "f3": ["blue_f", "fair_calm", "lips"], "x1": ["dark_f", "dark_up", "grin"], "x2": ["dark_o", "dark_bold", "smile"], "x3": ["green_m", "brown_bold", "calm"],
	"j1": ["dark_f", "dark_calm", "lips"], "j2": ["dark_m", "dark_calm", "calm"], "j3": ["dark_o", "white_up", "smile"], "l1": ["grey_o", "brown_bold", "stern"], "l2": ["green_f", "red_up", "smile"], "l3": ["brown_o", "dark_calm", "smile"], "mum": ["brown_f", "dark_up", "smile"], "dad": ["brown_o", "dark_up", "grin"]}

func flat(tx: String, size: float, p: Vector3, side: float, turn_a: float, tilt := 0.0) -> MeshInstance3D:
	var em := StandardMaterial3D.new()
	em.albedo_texture = load("res://world/face/%s.png" % tx)
	em.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	em.alpha_scissor_threshold = 0.45
	em.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	em.cull_mode = BaseMaterial3D.CULL_DISABLED
	em.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var e := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(size, size) * U
	e.mesh = qm
	e.material_override = em
	e.position = p * U
	e.rotation = Vector3(tilt, atan2(cos(turn_a), sin(turn_a) * side), 0)
	e.scale.x = side if side != 0 else 1.0
	e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parts["head"].add_child(e)
	flats.append(em)
	return e

var flats := []

func draw_face(n: String) -> void:
	var k := 1.34
	var look: Array = LOOKS.get(n, [])
	if GLOW.has(n):
		var em := StandardMaterial3D.new()
		em.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		em.albedo_color = Color(GLOW[n][0])
		for s in [-1.0, 1.0]:
			var e := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = GLOW[n][1] * U
			sm.height = sm.radius * 1.5
			sm.radial_segments = 10
			sm.rings = 5
			e.mesh = sm
			e.material_override = em
			e.position = Vector3(GLOW[n][2], GLOW[n][3], GLOW[n][4] * s) * 1.34 * U
			parts["head"].add_child(e)
		set_meta("eye", em)
		return
	if look.is_empty():
		if FLAT_EYES.has(n) or not ResourceLoader.exists("res://world/ppl/%s.glb" % n):
			for s in [-1.0, 1.0]:
				eyes.append(flat("eye_brown_m", 9.6, Vector3(12.7, 19.8, 6.7 * s), s, 0.62))
		set_meta("eye", flats[0] if flats.size() > 0 else StandardMaterial3D.new())
		return
	for s in [-1.0, 1.0]:
		eyes.append(flat("eye_" + look[0], 16.4, Vector3(13.1, 17.0, 6.0 * s) * k, s, 0.50))
		flat("brow_" + look[1], 10.4, Vector3(13.1, 25.4, 5.9 * s) * k, s, 0.50)
	flat("mouth_" + look[2], 9.6, Vector3(13.35, 9.4, 0) * k, 0.0, 0.0)
	set_meta("eye", flats[0])

const GLOW := {"drowner": ["7fffe0", 3.4, 13.6, 17, 6], "drownbig": ["ffd23f", 3.4, 13.6, 17, 6], "draugr": ["7fe8ff", 3.2, 13.6, 18, 6], "troll": ["ffe03f", 3.0, 13.8, 21, 6], "woodling": ["8fff9a", 3.6, 13.4, 18, 6], "barkbrute": ["8fff9a", 3.6, 13.4, 18, 6], "mummy": ["ffb83a", 3.4, 13.2, 18.8, 5.6], "tombguard": ["ffd25a", 3.4, 13.8, 18, 6], "sandman": ["c86aff", 3.4, 13.8, 19, 6], "brass": ["ff7a2a", 3.6, 13.8, 20, 6],
	"inkknight": ["ff4a6a", 3.6, 14.4, 19, 6], "livestatue": ["ffe08a", 3.2, 13.6, 18, 6], "stonewar": ["5affc0", 3.0, 14.4, 16, 6], "serpgolem": ["5affc0", 3.6, 15.4, 25, 6], "samurai": ["8fd8ff", 3.4, 14.2, 17, 6], "ogre": ["ffe03f", 3.6, 13.8, 19, 6], "clocksol": ["8fe0ff", 3.2, 13.8, 17, 6], "ironsent": ["ffb04a", 3.4, 14.8, 13.4, 5], "toysol": ["b06aff", 3.4, 13.8, 16, 6], "shadowk": ["c89aff", 3.8, 14.8, 18, 6],
	"giant": ["7ff4ff", 3.8, 14, 19, 6], "rootking": ["8fff6a", 4.2, 14, 19, 6], "pharaoh": ["ffd23f", 3.8, 14, 18, 6], "sorcerer": ["d06aff", 3.8, 13.8, 18, 6], "sandgiant": ["d06aff", 4.4, 14, 20, 6], "conductor": ["8ff0ff", 4.0, 14, 18, 6], "phantom": ["8ff0ff", 3.0, 14.6, 20, 7], "keeper": ["ffffff", 4.6, 15.6, 19, 6.4]}
const FLAT_EYES := {"hero": 1, "npc_cook": 1, "npc_shop": 1, "npc_fish": 1, "npc_walk": 1}

## Puts a weapon in the front hand.
func hold(m: Mesh) -> void:
	if parts.has("held"):
		parts["held"].queue_free()
		parts.erase("held")
	if not m:
		return
	var i := MeshInstance3D.new()
	i.mesh = m
	i.position = Vector3(1.5, -36, 1) * U if not human else o.handF - o.farmF + Vector3(0.02, -0.045, 0)
	if human:
		i.scale = Vector3.ONE * 0.85
	i.rotation = Vector3(0, 0, -1.9)
	parts["farmF"].add_child(i)
	parts["held"] = i

func eye_tint(c: Color) -> void:
	for f in flats:
		f.albedo_color = c

func part(n: String, m: Mesh, parent: Node3D) -> void:
	var i := MeshInstance3D.new()
	i.mesh = m
	i.material_override = mat
	parent.add_child(i)
	parts[n] = i

func pose(n: String) -> void:
	goal = POSE[n]

func stride(amp: float) -> void:
	var s := sin(phase)
	var c := cos(phase)
	var A := lerpf(27, 50, amp)
	var K := lerpf(40, 86, amp)
	goal = [lerpf(4, 16, amp), -lerpf(2, 8, amp), -lerpf(24, 50, amp) * s + 6, lerpf(24, 84, amp), lerpf(24, 50, amp) * s + 6, lerpf(24, 84, amp),
		A * s + 6, 9 + K * maxf(0, c), -A * s + 6, 9 + K * maxf(0, -c)]

func apply(dt: float, rate := 14.0) -> void:
	t += dt
	var k := 1 - exp(-rate * dt)
	for i in 10:
		ang[i] = lerpf(ang[i], goal[i], k)
	if human:
		move_body(dt)
		return
	var a := func(i): return deg_to_rad(ang[i])
	var P := parts
	var br := sin(t * 2.2)
	var lean: float = a.call(0) + br * 0.01
	P["torso"].rotation.z = -lean
	P["torso"].rotation.y = -sin(phase) * 0.12 * clampf(speed / 3, 0, 1)
	P["head"].position = Vector3(0, 59 + br * 0.5, 0) * U
	P["head"].rotation = Vector3(0, -0.12 - P["torso"].rotation.y, -a.call(1))
	var sh := Vector3(0, 51, 0).rotated(Vector3(0, 0, 1), -lean) * U
	var low := 0.0
	for s in ["F", "B"]:
		var side := 1.0 if s == "F" else -1.0
		var ai := 2 if s == "F" else 4
		var li := 6 if s == "F" else 8
		P["uarm" + s].position = sh + Vector3(0, 0, 18.5 * side) * U
		P["uarm" + s].rotation = Vector3(-0.13 * side, 0, -lean + a.call(ai))
		P["farm" + s].position = Vector3(0, -32, 0) * U
		P["farm" + s].rotation.z = a.call(ai + 1)
		P["thigh" + s].position = Vector3(0, 0, 7.4 * side) * U
		P["thigh" + s].rotation = Vector3(-0.03 * side, 0, a.call(li))
		P["shin" + s].position = Vector3(0, -46, 0) * U
		P["shin" + s].rotation.z = -a.call(li + 1)
		P["foot" + s].position = Vector3(-0.5, -45, 0) * U
		var g: float = P["thigh" + s].rotation.z + P["shin" + s].rotation.z
		P["foot" + s].rotation.z = -g * (0.85 if grounded else 0.35) - (0.0 if grounded else 0.3)
		low = maxf(low, 46 * cos(a.call(li)) + 57.5 * cos(g))
	if P.has("flap"):
		P["flap"].rotation.z = lerp_angle(P["flap"].rotation.z, -clampf(speed * 0.1 + sin(t * 3) * 0.03 - vy * 0.06, -0.2, 0.75) - lean * 0.3, 1 - exp(-8 * dt))
	hip.position.y = lerpf(hip.position.y, low * U if grounded else 0.84, 1 - exp(-26 * dt)) if dt > 0 else low * U
	hip.rotation.z = -spin if roam else spin
	if spin != 0 and roam:
		hip.position.y = 0.5
	if seat > 0:
		hip.position.y = seat
	var want := -turn if face > 0 else PI + turn
	yaw = lerpf(yaw, want, 1 - exp(-11 * dt)) if dt > 0 else want
	rotation.y = lerp_angle(rotation.y, heading, 1 - exp(-13 * dt)) if roam else yaw
	var blink := 0.08 if fmod(t, 3.7) < 0.12 else 1.0
	for e in eyes:
		e.scale.y = blink
	if pendant:
		pendant.material_override.emission_energy_multiplier = 0.3 + 2.2 * night + 4 * power
	if cloth and dt > 0:
		drape(dt)

const SCARF := {"kai": "2f6fd0", "mira": "d8343f", "leo": "3f9a6a", "zara": "8a5fc0", "yuki": "7ec8e3", "finn": "e0a53a", "noor": "e8c15a", "mateo": "e8743a", "amara": "f2c140", "luna": "9fd8ff"}
const TAIL := {"mira": "3a2a26"}

## Scarf and ponytail are chains of points pulled by wind, gravity and movement.
func drape(dt: float) -> void:
	var fwd := Vector3(cos(rotation.y), 0, -sin(rotation.y)) if roam else Vector3(face, 0, 0)
	var zz := fwd.cross(Vector3.UP) if roam else Vector3(0, 0, 1)
	var im: ImmediateMesh = ribbon.mesh
	im.clear_surfaces()
	var sc := Color(SCARF.get(model, "c92a3e"))
	var hc := Color(TAIL.get(model, "5a352e"))
	var sets := [["scarf", parts["torso"].to_global(Vector3(-7, 57, 5) * U), 15, 0.088, 0.125, sc, sc.darkened(0.35), 1.0],
		["scarf2", parts["torso"].to_global(Vector3(-7, 55, -5) * U), 12, 0.082, 0.105, sc.darkened(0.12), sc.darkened(0.45), 1.15],
		["tail", parts["head"].to_global(Vector3(-27, 45, 0) * U), 10, 0.066, 0.15, hc, hc.darkened(0.3), 0.55]]
	if not TAIL.has(model):
		sets.pop_back()
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in sets:
		var n: int = s[2]
		if not chains.has(s[0]) or (chains[s[0]][0][0] as Vector3).distance_to(s[1]) > 1.6:
			var p := []
			for i in n:
				p.append(s[1] - fwd * i * s[3] - Vector3(0, 0.01 * i, 0))
			chains[s[0]] = [p, p.duplicate()]
		var c: Array = chains[s[0]]
		var d := minf(dt, 0.033)
		for i in range(1, n):
			var v: Vector3 = (c[0][i] - c[1][i]) * 0.94
			c[1][i] = c[0][i]
			var w: float = s[7]
			c[0][i] += v + ((-fwd if roam else Vector3.LEFT) * (3.4 - 1.9 * sin(t * 2.6 - i * 0.5)) * w + Vector3(0, -3.4 + 1.5 * w * sin(t * 5.2 - i * 0.8), 0) + zz * 1.4 * w * sin(t * 4.1 - i * 0.7)) * d * d
		c[0][0] = s[1]
		for r in 4:
			for i in range(1, n):
				var q: Vector3 = c[0][i] - c[0][i - 1]
				if q.length() > s[3]:
					c[0][i] = c[0][i - 1] + q.normalized() * s[3]
		for i in n - 1:
			var u0 := float(i) / (n - 1)
			var u1 := float(i + 1) / (n - 1)
			var shape := func(u): return s[4] * (0.65 + 0.35 * sin(minf(1, u * 2.4) * PI / 2)) * (1 - pow(u, 5) * 0.75) if s[0] != "tail" else s[4] * sin(PI * (0.16 + 0.84 * u)) * 1.1
			var a0: Vector3 = c[0][i]
			var a1: Vector3 = c[0][i + 1]
			var dir := (a1 - a0).normalized()
			var up := zz.cross(dir).normalized()
			if up.y < 0:
				up = -up
			var thick := 0.03 if s[0] != "tail" else 0.05
			for sd in [1, -1]:
				var z: Vector3 = zz * (thick * sd * 0.5)
				var h0: Vector3 = up * shape.call(u0) * 0.5
				var h1: Vector3 = up * shape.call(u1) * 0.5
				var P := [a0 - h0, a0 + z, a0 + h0, a1 - h1, a1 + z, a1 + h1]
				for tr in [[0, 3, 4], [0, 4, 1], [1, 4, 5], [1, 5, 2]]:
					var nn: Vector3 = (zz * (0.8 * sd) + up * (0.6 if tr[2] in [5, 2] else -0.45)).normalized()
					for j in (tr if sd > 0 else [tr[0], tr[2], tr[1]]):
						im.surface_set_normal(nn)
						im.surface_set_color(s[5].lerp(s[6], 0.5 + 0.5 * sin(float(i) * 1.1 + j)) if j in [1, 4] else s[6])
						im.surface_add_vertex(P[j])
	im.surface_end()
