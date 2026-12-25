import re
p='/home/claude/gen/place_new.gd'; s=open(p).read()
def r(a,b,n=1):
    global s
    assert a in s,a[:110]; s=s.replace(a,b,n)
BUMP='''	float lumi = dot(a, vec3(.3,.5,.2)); float near = 1.-smoothstep(9., 34., -VERTEX.z); if(near > 0.){ vec3 px = dFdx(VERTEX), py = dFdy(VERTEX); float hx = dFdx(lumi), hy = dFdy(lumi); vec3 r1 = cross(py, NORMAL), r2 = cross(NORMAL, px); float det = dot(px, r1); vec3 gg = sign(det)*(hx*r1 + hy*r2); NORMAL = normalize(abs(det)*NORMAL - .030*near*gg); }
'''
r('mix(mix(vec3(.74,.62,.50),vec3(1.,.84,.66),smoothstep(.35,.9,mv)),vec3(1.),snowy)','mix(mix(vec3(.80,.80,.74),vec3(1.10,1.06,.98),smoothstep(.35,.9,mv)),vec3(1.),snowy)')
r('	ALBEDO=a; ROUGHNESS=1.; vec3 L=lampglow',BUMP+'	AO=.72+.28*nn.y; ALBEDO=a; ROUGHNESS=1.; vec3 L=lampglow')
r('(Color(0.87, 0.82, 0.74) if i == 0 and id == "maldives" else Color.WHITE)','(Color(1.06, 1.02, 0.96) if i == 0 and id == "maldives" else Color.WHITE)')
r('Vector3(0.86, 0.66, 0.50)','Vector3(1.0, 1.0, 1.0)')
r('env.adjustment_saturation = 0.94','env.adjustment_saturation = 0.98')
# ------- people
r('	Game.data.where = "place"\n','	Game.data.where = "place"\n	home_at = HOUSES\n')
r('	lamp_tex = ImageTexture.create_from_image(lamp_img)\n','	lamp_tex = ImageTexture.create_from_image(lamp_img)\n	RenderingServer.global_shader_parameter_set("lamps_g", lamp_tex)\n')
r('	nd.set_meta("lod", k)\n','	nd.set_meta("lod", k)\n	if nd.human:\n		nd.skin_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if k < 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF\n		return\n')
r('Vector3.ONE * (0.86 if model in Lore.KIDS else 1.0)','Vector3.ONE * (0.86 if model in Lore.KIDS and not p.human else 1.0)')
r('		Hero3.shapes(f.model)\n	for f in W0.foes','		if Hero3.is_human(f.model):\n			Hero3.person(f.model)\n		else:\n			Hero3.shapes(f.model)\n	name_folk()\n	for f in W0.foes')
r('func little_keeper()','''## Everybody has a name. A child who looks like your own traveller becomes someone else.
func name_folk() -> void:
	var F: Dictionary = Lore.NAMES[id]
	var used := {"f": 0, "m": 0}
	for f in folk:
		if f.model == Game.data.hero:
			f.model = "leo" if Game.data.hero != "leo" else "finn"
			Hero3.person(f.model)
		if f.model in Lore.KIDS:
			f.name = Lore.HEROES[f.model].name
		elif f.model in ["mum", "dad"]:
			f.name = f.model.capitalize()
		else:
			var g := "f" if f.model in Lore.WOMEN else "m"
			f.name = F[g][used[g] % F[g].size()]
			used[g] += 1

func little_keeper()''')
r('		if d < 11:\n			q.n.heading','		if d < 11 and escort.is_empty():\n			q.n.heading')
r('hud.say(f.say[k] if k < f.say.size() else gossip(), 6.0, "A friendly local")','hud.say(f.say[k] if k < f.say.size() else gossip(), 6.0, f.name)')
r('				tip = "%s to talk" % key\n				if use:','''				if parcel_for(f):
					tip = "%s to give the parcel to %s" % [key, f.name]
					if use:
						use = false
						give_parcel(f)
					break
				tip = "%s to talk to %s" % [key, f.name]
				if use:''')
# ------- three small tasks: fetch, riddle, parcel. Each ends with a walk to one hidden thing.
r('hud.goal = "Look for the %s for %s     %d / %d" % [errand.g.label, errand.g.who, errand.got, errand.g.spots.size()]','hud.goal = task_line()')
r('func begin_errand(','''func parcel_for(f: Dictionary) -> bool:
	return not errand.is_empty() and errand.has("to") and errand.got == 0 and errand.to == f

func give_parcel(f: Dictionary) -> void:
	busy = true
	hud.hint = ""
	await speak(f.name, "A parcel from %s? How kind of you to carry it! Tell %s I say thank you." % [errand.g.who, errand.g.who])
	Game.play("win")
	earn(5, 0)
	errand.got = 1
	busy = false
	aim_goal()

func task_line() -> String:
	var who: String = errand.g.who
	if errand.has("to"):
		return "Take the parcel to %s" % errand.to.name if errand.got == 0 else "Go back to %s" % who
	return "Find the %s for %s     %d / %d" % [errand.g.label, who, errand.got, errand.need] if errand.got < errand.need else "Go back to %s" % who

## Someone in town who is a short walk away from the person who sends the parcel.
func parcel_friend(q: Dictionary) -> Dictionary:
	var best := {}
	var score := 1e9
	for f in folk:
		if f.walk or f.model in Lore.KIDS or f.model in ["mum", "dad"]:
			continue
		var d := Vector2(f.at[0] - q.p.x, f.at[1] - q.p.z).length()
		if absf(d - 45.0) < score and d > 12 and road(q.p, Vector3(f.at[0], 0, f.at[1])).size() > 1:
			score = absf(d - 45.0)
			best = f
	return best

func begin_errand(''')
r('	errand = {"q": q, "g": g, "got": got.size(), "things": []}\n	for i in g.spots.size():','''	errand = {"q": q, "g": g, "got": got.size(), "things": [], "need": 1}
	if g.type == "talk":
		errand.to = parcel_friend(q)
		return
	errand.need = g.spots.size()
	for i in g.spots.size():''')
r('		errand.things.append(m)\n','		shine(m, Color("9fe8ff"), 0.8)\n		errand.things.append(m)\n')
r('			await speak(g.who, g.text)\n			tell(q)\n		"riddle":','''			if not errand.is_empty() and errand.q == q:
				if errand.got >= errand.need:
					errand = {}
					earn(10, 0)
					Game.play("win")
					await speak(g.who, "You delivered it already? Wonderful! Now it is my turn to help you.")
					await speak(g.who, g.text)
					tell(q)
					start_escort(q)
				else:
					await speak(g.who, "The parcel is for %s. Look %s." % [errand.to.name, from_here(Vector3(errand.to.at[0], 0, errand.to.at[1]))])
			elif not errand.is_empty():
				await speak(g.who, "I see you are already helping someone. Come back after!")
			else:
				var fr := parcel_friend(q)
				if fr.is_empty():
					await speak(g.who, g.text)
					tell(q)
					start_escort(q)
				else:
					await speak(g.who, "Hello! Could you do a small job for me? Please take this parcel to %s, %s. Then I will show you something hidden." % [fr.name, from_here(Vector3(fr.at[0], 0, fr.at[1]))])
					begin_errand(q, [])
		"riddle":''')
r('				await speak(g.who, g.done)\n				tell(q)\n			else:','				await speak(g.who, g.done)\n				tell(q)\n				start_escort(q)\n			else:')
r('		elif g.type == "lead":\n			await speak(g.who, "Lost? Come, I will show you again.")','		elif g.type != "stone":\n			await speak(g.who, "Lost? Come, I will show you again.")')
s=s.replace('errand.things.size() - errand.got','errand.need - errand.got').replace('errand.got >= errand.things.size()','errand.got >= errand.need')
r('range(errand.things.size()).filter(func(i): return not errand.things[i].visible)}','range(errand.things.size()).filter(func(i): return not errand.things[i].visible) if errand.things.size() > 0 else range(errand.got)}')
r('"text": "Find the %s. You have %d of %d. They cannot be far from %s." % [errand.g.label, errand.got, errand.things.size(), errand.g.who]','"text": task_line() + ". It cannot be far."')
r('	if escort.i >= escort.path.size():\n','''	if escort.i >= escort.path.size() and not escort.get("said", false):
		escort.said = true
		hud.say("Here we are! Look, it shines right there. That is all I can show you.", 5.0, q.g.who)
	if escort.i >= escort.path.size():
''')
# ------- shine
r('func set_finds() -> void:','''var shine_shader: Shader
var ring_shader: Shader
## Rays of light, a glowing ring and rising sparks, so nobody mistakes a treasure for scenery.
func shine(n0: Node3D, c: Color, k := 1.0) -> void:
	if not shine_shader:
		shine_shader = shader("shader_type spatial;\\nrender_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;\\nuniform vec3 c : source_color; uniform float k = 1.;\\nvoid vertex(){ MODELVIEW_MATRIX = VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0]*k, INV_VIEW_MATRIX[1]*k, INV_VIEW_MATRIX[2]*k, MODEL_MATRIX[3]); }\\nvoid fragment(){ vec2 p = UV*2.-1.; float r = length(p); float a = atan(p.y,p.x); float ray = pow(abs(sin(a*4.+TIME*.7)),6.)*.6 + pow(abs(sin(a*5.-TIME*.5)),9.)*.6; float g = exp(-r*4.2)*1.1 + ray*smoothstep(1.,.12,r)*.42; float tw = pow(max(0.,sin(TIME*2.6)),14.); g += tw*(smoothstep(.035,0.,abs(p.x))*smoothstep(1.,0.,abs(p.y)) + smoothstep(.035,0.,abs(p.y))*smoothstep(1.,0.,abs(p.x)))*1.3; ALBEDO = c*g*(.8+.2*sin(TIME*3.))*smoothstep(1.,.8,r); }")
		ring_shader = shader("shader_type spatial;\\nrender_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;\\nuniform vec3 c : source_color;\\nvoid fragment(){ float r = length(UV*2.-1.); float w = fract(TIME*.45); float g = smoothstep(.10,0.,abs(r-w*.95))*(1.-w) + smoothstep(.05,0.,abs(r-.55))*.5 + smoothstep(.6,0.,r)*.25; ALBEDO = c*g; }")
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(2.6, 2.6)
	q.mesh = qm
	var m := ShaderMaterial.new()
	m.shader = shine_shader
	m.set_shader_parameter("c", c)
	m.set_shader_parameter("k", k)
	q.material_override = m
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	q.extra_cull_margin = 3.0
	n0.add_child(q)
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(2.4, 2.4) * k / n0.scale.x
	g.mesh = pm
	var m2 := ShaderMaterial.new()
	m2.shader = ring_shader
	m2.set_shader_parameter("c", c)
	g.material_override = m2
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var gy := top(n0.position + Vector3(0, 0.3, 0)) + 0.12
	g.position = Vector3(0, clampf((gy - n0.position.y) / n0.scale.x, -2.0, 0.0), 0)
	n0.add_child(g)
	var s := CPUParticles3D.new()
	s.amount = 14
	s.lifetime = 1.6
	s.local_coords = false
	s.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	s.emission_sphere_radius = 0.45 * k
	s.direction = Vector3.UP
	s.spread = 20
	s.gravity = Vector3(0, 0.25, 0)
	s.initial_velocity_min = 0.3
	s.initial_velocity_max = 0.8
	s.scale_amount_min = 0.4
	s.scale_amount_max = 1.0
	var sm := SphereMesh.new()
	sm.radius = 0.028
	sm.height = 0.056
	sm.radial_segments = 6
	sm.rings = 3
	s.mesh = sm
	var mm := StandardMaterial3D.new()
	mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mm.albedo_color = c.lightened(0.5) * 1.6
	s.material_override = mm
	n0.add_child(s)

func set_finds() -> void:''')
r('1.5 if not weapon_kind else 1.15)\n','1.5 if not weapon_kind else 1.15)\n			shine(q.node, Color("ffd76a") if not weapon_kind else Color("8fe0ff"), 1.15)\n')
r('					m.visible = false\n','					m.visible = false\n					shine(m, Color("ffe08a"), 0.9)\n')
r('room_chest.n = thing("w_" + W0.secret.item, at + Vector3(0, 1.6, 0), 1.3)','room_chest.n = thing("w_" + W0.secret.item, at + Vector3(0, 1.6, 0), 1.3)\n			shine(room_chest.n, Color("ffd76a"), 1.2)')
# ------- houses
r('	place_rides()\n','	make_doors()\n	place_rides()\n')
r('	if room == "" and not busy:\n		var e := Vector2(W0.secret.enter[0]','''	if room == "" and not busy and tip == "" and riding.is_empty():
		for d in doors:
			if d.p.distance_to(pos) < 1.7:
				tip = "%s to go inside" % key
				if use:
					use = false
					enter_house(d)
				break
	if room == "" and not busy:
		var e := Vector2(W0.secret.enter[0]''')
r('	if room != "":\n		room_logic(use, dt)','	if room == "house":\n		house_logic(use, dt)\n	elif room != "":\n		room_logic(use, dt)')
r('''	if room != "":
		env.ambient_light_color = Color(Lore.ROOMS[id].light)''','''	if room == "house":
		env.ambient_light_color = Color("fff0dc")
		env.ambient_light_energy = 0.52
		env.fog_density = 0.0
	elif room != "":
		env.ambient_light_color = Color(Lore.ROOMS[id].light)''')
r('func aim_goal() -> void:\n','func aim_goal() -> void:\n	list_todo()\n	if room == "house":\n		hud.goal = "Inside %s" % inside_name\n		return\n')
r('"room": room != "" and not boss_on','"room": room != "" and room != "house" and not boss_on')
r('	N.gifts = gifts\n','	if room == "house":\n		N.x = room_from.x\n		N.y = room_from.y\n		N.z = room_from.z\n		N.yaw = house_yaw\n	N.gifts = gifts\n')
r('# ------------------------------------------------------------ sleep\n','''# ------------------------------------------------------------ houses you can walk into

const HOUSES := Vector3(3000, 60, 0)
const HOMES := ["houseA", "houseB", "shopA", "shopB", "shopC", "cafe", "cabinA", "cabinB", "cabinC", "cabinD", "cabinE", "stiltA", "stiltB", "stiltC", "stiltD", "mudA", "mudB", "mudC", "mudD", "souqA", "souqB", "souqC", "souqD", "casaA", "casaB", "casaC", "casaD", "casitaA", "casitaB", "casitaC", "casitaD", "machiyaA", "machiyaB", "machiyaC", "machiyaD", "terrA", "terrB", "terrC", "terrD", "terrE", "homehouse", "nbA", "nbB", "nbC", "nbD"]
var doors := []
var home_at := Vector3(3000, 60, 0)
var built := {}
var loot := []
var host: Node3D
var host_name := ""
var host_i := 0
var inside_name := ""
var house_yaw := 0.0
var home_shaders := {}

func make_doors() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 77
	for i in W0.place.size():
		var p: Array = W0.place[i]
		if not p[0] in HOMES or not kit.has(p[0]):
			continue
		var K: Dictionary = kit[p[0]]
		if K.solid.is_empty() or K.solid[0][0] != "box":
			continue
		var b: Array = K.solid[0]
		var t3 := Transform3D(Basis(Vector3.UP, p[4]).scaled(Vector3.ONE * p[5]), Vector3(p[1], p[2], p[3]))
		var best := Vector3.INF
		for dx in [0.0, -1.0, 1.0, -2.0, 2.0]:      # the free piece of front wall
			if absf(dx) > b[3] - 0.6:
				continue
			var q: Vector3 = t3 * Vector3(b[1] + dx, 0, b[2] + b[4] + 0.85)
			q.y = top(Vector3(q.x, p[2] + 2.2, q.z))
			if absf(q.y - p[2]) < 2.6 and q.y > 0.1 and push(q + Vector3(0, 0.1, 0), 0.34).distance_to(q + Vector3(0, 0.1, 0)) < 0.25:
				best = q
				break
		if best != Vector3.INF:
			doors.append({"p": best, "yaw": p[4], "i": i, "kind": p[0], "v": r.randi() % 3})

func enter_house(d: Dictionary) -> void:
	busy = true
	hud.hint = ""
	get_off()
	Game.play("click", 0.7)
	await Game.fade_to(1.0, 0.3)
	room_from = pos
	house_yaw = atan2(sin(d.yaw), cos(d.yaw))
	home_at = HOUSES + Vector3(d.v * 48.0, 0, 0)
	if not built.has(d.v):
		built[d.v] = true
		build_home(d.v)
	room = "house"
	var F: Dictionary = Lore.NAMES[id]
	var women: bool = d.i % 2 == 0
	host_name = F.f[(d.i * 3 + 1) % F.f.size()] if women else F.m[(d.i * 5 + 2) % F.m.size()]
	inside_name = "%s's house" % host_name if not String(d.kind).begins_with("shop") else "%s's shop" % host_name
	pos = home_at + Vector3(0, 0.05, 2.5)
	vel = Vector3.ZERO
	cam_yaw = PI
	cam_pitch = 0.16
	hero.heading = cam_yaw - PI / 2
	hero.rotation.y = hero.heading
	for q in loot:
		q.queue_free()
	loot.clear()
	if not P.has("homes"):
		P.homes = []
	if not d.i in P.homes:
		P.homes.append(d.i)
		var spots := [[-2.6, 0.9], [2.4, 1.5], [0.2, -0.4], [-1.2, -2.0], [2.9, -1.2]]
		for k in 5:
			var m := thing("coin_up" if k < 4 or d.i % 3 > 0 else "i_gemc", home_at + Vector3(spots[k][0], 0.55, spots[k][1]), 1.0 if k < 4 or d.i % 3 > 0 else 1.4)
			m.material_override = spin_mat if k < 4 or d.i % 3 > 0 else gem_mat
			m.set_meta("gem", k == 4 and d.i % 3 == 0)
			loot.append(m)
	if host:
		host.queue_free()
	var pool: Array = W0.guests.filter(func(g): return (g in Lore.WOMEN) == women and not g in Lore.KIDS)
	if pool.is_empty():
		pool = ["m1"] if women else ["m2"]
	host = Hero3.new()
	add_child(host)
	host.setup(pool[d.i % pool.size()], person_mat())
	host.roam = true
	host.position = home_at + Vector3(1.5, 0, -1.5)
	host.heading = -PI / 2
	host.rotation.y = host.heading
	host_i = 0
	inside(true)
	orbit(1.0, true)
	aim_goal()
	feed_lamps()
	await Game.fade_to(0.0, 0.4)
	busy = false

func leave_house() -> void:
	busy = true
	hud.hint = ""
	Game.play("click", 0.6)
	await Game.fade_to(1.0, 0.3)
	room = ""
	pos = room_from
	vel = Vector3.ZERO
	cam_yaw = house_yaw
	hero.heading = cam_yaw - PI / 2
	hero.rotation.y = hero.heading
	inside(false)
	grass_at = Vector3.INF
	paint_t = 0
	orbit(1.0, true)
	await Game.fade_to(0.0, 0.4)
	busy = false
	aim_goal()
	remember()

func house_logic(use: bool, dt: float) -> void:
	var key := "Tap Use" if hud.touch else "Press E"
	var l := pos - home_at
	var tip := ""
	if host:
		var d := host.position.distance_to(pos)
		host.pose("idle")
		if d < 5:
			host.heading = atan2(-(pos.z - host.position.z), pos.x - host.position.x)
		host.apply(dt)
		if d < 1.9:
			tip = "%s to talk to %s" % [key, host_name]
			if use and not busy:
				use = false
				var lines := ["Come in, come in! Make yourself at home.", "I dropped some coins on the floor. Keep them if you find them!", gossip()]
				hud.say(lines[host_i % 3], 6.0, host_name)
				host_i += 1
	for q in loot.duplicate():
		if q.position.distance_to(pos + Vector3(0, 0.5, 0)) < 0.95:
			var gem: bool = q.get_meta("gem")
			burst(q.position, 10, Color(2, 1.6, 0.5) if not gem else Color(0.5, 1.6, 2.2), 2)
			earn(0 if gem else 3, 1 if gem else 0)
			Game.play("chime" if gem else "pickup", 1.3)
			loot.erase(q)
			q.queue_free()
	if l.z > 1.9 and absf(l.x) < 1.2 and tip == "":
		tip = "%s to go outside" % key
		if use and not busy:
			leave_house()
	hud.hint = tip if not busy else ""

## One furnished room, in the style of the country.
func build_home(v: int) -> void:
	var H: Dictionary = Lore.HOMES[id]
	var r := RandomNumberGenerator.new()
	r.seed = hash(id) + v * 31
	var O := HOUSES + Vector3(v * 48.0, 0, 0)
	var X := 4.0
	var Z := 3.2
	var Y := 3.0
	var bag := {}
	var put := func(a: Vector3, z: Vector3, tx: String, col: String, uv := 0.5, turn := 0.0) -> void:
		var k := tx + "|" + col
		if not bag.has(k):
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			bag[k] = st
		var st: SurfaceTool = bag[k]
		var B := Basis(Vector3.UP, turn)
		for f in [[Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)], [Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)], [Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)], [Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)], [Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1)], [Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)]]:
			var h := z * 0.5
			var w := absf((f[1] as Vector3).dot(z))
			var t2 := absf((f[2] as Vector3).dot(z))
			for q in [[-1, -1], [1, 1], [1, -1], [-1, -1], [-1, 1], [1, 1]]:
				var c: Vector3 = f[0] * h + (f[1] as Vector3) * h * q[0] + (f[2] as Vector3) * h * q[1]
				st.set_normal(B * (f[0] as Vector3))
				st.set_uv(Vector2((q[0] * 0.5 + 0.5) * w * uv, (0.5 - q[1] * 0.5) * t2 * uv) + Vector2(a.x + a.z, a.y) * 0.13)
				st.set_uv2(Vector2.ZERO)
				st.add_vertex(O + a + B * c)
	var ball := func(a: Vector3, z: Vector3, tx: String, col: String) -> void:
		var k := tx + "|" + col
		if not bag.has(k):
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			bag[k] = st
		var st: SurfaceTool = bag[k]
		var sm := SphereMesh.new()
		sm.radius = 0.5
		sm.height = 1.0
		sm.radial_segments = 18
		sm.rings = 10
		var A := sm.get_mesh_arrays()
		var ib := Basis.from_scale(z)
		for i in A[Mesh.ARRAY_INDEX]:
			st.set_normal((ib.inverse() * (A[Mesh.ARRAY_NORMAL][i] as Vector3)).normalized())
			st.set_uv(A[Mesh.ARRAY_TEX_UV][i])
			st.set_uv2(Vector2.ZERO)
			st.add_vertex(O + a + ib * (A[Mesh.ARRAY_VERTEX][i] as Vector3))
	# the shell
	put.call(Vector3(0, -0.1, 0), Vector3(X * 2, 0.2, Z * 2), H.floor[0], H.floor[1], 0.45)
	put.call(Vector3(0, Y + 0.1, 0), Vector3(X * 2, 0.2, Z * 2), H.wood[0], H.wood[1], 0.4)
	put.call(Vector3(0, Y / 2, -Z - 0.1), Vector3(X * 2, Y, 0.2), H.wall[0], H.wall[1], 0.4)
	put.call(Vector3(0, Y / 2, Z + 0.1), Vector3(X * 2, Y, 0.2), H.wall[0], H.wall[1], 0.4)
	put.call(Vector3(-X - 0.1, Y / 2, 0), Vector3(0.2, Y, Z * 2), H.wall[0], H.wall[1], 0.4)
	put.call(Vector3(X + 0.1, Y / 2, 0), Vector3(0.2, Y, Z * 2), H.wall[0], H.wall[1], 0.4)
	for x in [-2.6, 0.0, 2.6]:
		put.call(Vector3(x, Y - 0.1, 0), Vector3(0.2, 0.2, Z * 2), "darkwood", "ffffff", 0.6)
	for q in [[Vector3(0, 0.07, -Z + 0.02), Vector3(X * 2, 0.14, 0.05)], [Vector3(-X + 0.02, 0.07, 0), Vector3(0.05, 0.14, Z * 2)], [Vector3(X - 0.02, 0.07, 0), Vector3(0.05, 0.14, Z * 2)]]:
		put.call(q[0], q[1], H.wood[0], H.wood[1], 0.6)
	# the door behind you
	put.call(Vector3(0, 1.05, Z - 0.02), Vector3(1.0, 2.1, 0.08), H.door, "ffffff", 0.7)
	for x in [-0.58, 0.58]:
		put.call(Vector3(x, 1.1, Z - 0.03), Vector3(0.14, 2.2, 0.12), "darkwood", "ffffff", 0.7)
	put.call(Vector3(0, 2.2, Z - 0.03), Vector3(1.3, 0.14, 0.12), "darkwood", "ffffff", 0.7)
	ball.call(Vector3(0.38, 1.0, Z - 0.09), Vector3(0.08, 0.08, 0.08), "", "d8b050")
	# windows with daylight behind them
	var wins := [[Vector3(-X + 0.01, 1.6, -0.6), PI / 2], [Vector3(-1.9 if v != 1 else 1.9, 1.65, -Z + 0.01), 0.0]]
	for w in wins:
		var g := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(1.3, 1.2)
		g.mesh = qm
		var gm := ShaderMaterial.new()
		gm.shader = shader("shader_type spatial;\\nrender_mode unshaded, shadows_disabled;\\nuniform sampler2D tex : source_color; void fragment(){ vec3 a = texture(tex, vec2(.2)+UV*.6).rgb; ALBEDO = a*1.35; }")
		gm.set_shader_parameter("tex", load("res://art2d/photo_%s.jpg" % id))
		g.material_override = gm
		g.position = O + w[0]
		g.rotation.y = w[1]
		add_child(g)
		var side := Vector3(cos(w[1]), 0, -sin(w[1]))
		var out := Vector3(sin(w[1]), 0, cos(w[1]))
		for q in [[side * 0.68, Vector3(0.10, 1.36, 0.10)], [side * -0.68, Vector3(0.10, 1.36, 0.10)], [Vector3(0, 0.64, 0), Vector3(1.46, 0.10, 0.10)], [Vector3(0, -0.64, 0), Vector3(1.6, 0.08, 0.22)], [Vector3.ZERO, Vector3(0.05, 1.24, 0.05)], [Vector3.ZERO, Vector3(1.3, 0.05, 0.05)]]:
			put.call(w[0] + q[0] + out * 0.04, q[1], "whitewood", "ffffff", 0.8, w[1])
		for sd in [-1.0, 1.0]:
			for k in 4:
				put.call(w[0] + side * sd * (0.66 + k * 0.085) + out * (0.11 + 0.03 * (k % 2)), Vector3(0.09, 1.7, 0.05), "", H.cloth[k % 2], 1.0, w[1])
		put.call(w[0] + Vector3(0, 0.90, 0) + out * 0.12, Vector3(2.2, 0.05, 0.05), "darkwood", "ffffff", 1.0, w[1])
		lamps.append({"p": O + w[0] + out * 0.9, "c": Color(0.82, 0.92, 1.0), "r": 5.2, "k": 1.15, "on": -1.0, "s": 0.0})
	# rug
	var rug := MeshInstance3D.new()
	var rp := PlaneMesh.new()
	rp.size = Vector2(3.0, 2.0)
	rug.mesh = rp
	var rm := ShaderMaterial.new()
	rm.shader = paint_shader
	keep(rm)
	rm.set_shader_parameter("tex", tex(H.rug))
	rug.material_override = rm
	rug.position = O + Vector3(-0.2, 0.012, 0.2)
	add_child(rug)
	var solid := func(a: Vector3, z: Vector3) -> void:
		add_solid("box", O.x + a.x, O.z + a.z, z.x / 2, z.z / 2, 0, O.y - 1, O.y + a.y + z.y / 2)
	# bed
	var bx := -X + 0.75 if v != 1 else X - 0.75
	var bz := -Z + 1.15
	put.call(Vector3(bx, 0.22, bz), Vector3(1.2, 0.30, 2.1), H.wood[0], H.wood[1], 0.7)
	put.call(Vector3(bx, 0.60, bz - 1.05), Vector3(1.25, 0.95, 0.10), "darkwood", "ffffff", 0.7)
	put.call(Vector3(bx, 0.46, bz + 0.02), Vector3(1.12, 0.22, 1.96), "plaster", "f6f2ea", 1.0)
	put.call(Vector3(bx, 0.52, bz + 0.34), Vector3(1.20, 0.18, 1.36), "", H.cloth[0], 1.0)
	put.call(Vector3(bx, 0.535, bz - 0.30), Vector3(1.21, 0.17, 0.16), "", H.cloth[1], 1.0)
	ball.call(Vector3(bx, 0.64, bz - 0.74), Vector3(0.84, 0.24, 0.42), "", "fbf8f0")
	solid.call(Vector3(bx, 0.4, bz), Vector3(1.3, 0.8, 2.2))
	# table and chairs
	var tb := Vector3(-0.6, 0, -1.5) if v == 0 else (Vector3(-1.9, 0, -1.2) if v == 1 else Vector3(-0.2, 0, -2.0))
	put.call(tb + Vector3(0, 0.74, 0), Vector3(1.25, 0.06, 0.8), H.wood[0], H.wood[1], 0.8)
	for x in [-0.54, 0.54]:
		for z in [-0.32, 0.32]:
			put.call(tb + Vector3(x, 0.37, z), Vector3(0.07, 0.74, 0.07), "darkwood", "ffffff", 1.0)
	solid.call(tb + Vector3(0, 0.4, 0), Vector3(1.25, 0.8, 0.8))
	for x in [-0.95, 0.95]:
		put.call(tb + Vector3(x, 0.44, 0), Vector3(0.42, 0.05, 0.42), "darkwood", "ffffff", 1.0)
		put.call(tb + Vector3(x * 1.2, 0.72, 0), Vector3(0.05, 0.55, 0.40), "darkwood", "ffffff", 1.0)
		for a in [-0.17, 0.17]:
			for c in [-0.17, 0.17]:
				put.call(tb + Vector3(x + a, 0.21, c), Vector3(0.05, 0.42, 0.05), "darkwood", "ffffff", 1.0)
		put.call(tb + Vector3(x, 0.48, 0), Vector3(0.36, 0.05, 0.36), "", H.cloth[1], 1.0)
	ball.call(tb + Vector3(-0.25, 0.83, 0.05), Vector3(0.36, 0.13, 0.36), "", "e9e2d2")
	for k in 5:
		ball.call(tb + Vector3(-0.25 + 0.09 * cos(k * 1.26), 0.91, 0.05 + 0.09 * sin(k * 1.26)), Vector3(0.11, 0.11, 0.11), "", ["c8402f", "e0902f", "d8b83a", "8aa83a", "b8402f"][k])
	ball.call(tb + Vector3(0.32, 0.84, -0.1), Vector3(0.15, 0.20, 0.15), "", H.cloth[0])
	put.call(tb + Vector3(0.12, 0.785, 0.22), Vector3(0.24, 0.03, 0.17), "", "7a3a2a", 1.0, 0.4)
	# shelf with books and jars
	var sx := X - 0.24 if v != 1 else -X + 0.24
	var sz := 0.6 if v != 1 else 1.4
	for y in [0.06, 0.62, 1.12, 1.62, 2.1]:
		put.call(Vector3(sx, y, sz), Vector3(0.40, 0.05, 1.5), H.wood[0], H.wood[1], 0.8)
	for z in [-0.75, 0.75]:
		put.call(Vector3(sx, 1.05, sz + z), Vector3(0.42, 2.1, 0.06), H.wood[0], H.wood[1], 0.8)
	for y in [0.09, 0.65, 1.15, 1.65]:
		var z := -0.66
		while z < 0.62:
			if r.randf() < 0.72:
				var w := r.randf_range(0.03, 0.07)
				var h := r.randf_range(0.24, 0.36)
				put.call(Vector3(sx, y + h / 2, sz + z + w / 2), Vector3(0.24, h, w), "", ["7a2f2a", "2f4a6a", "3f5a3a", "8a6a3a", "5a3a5a", "a88a5a", "c9b48a"][r.randi() % 7], 1.0)
				z += w + 0.004
			else:
				ball.call(Vector3(sx, y + 0.13, sz + z + 0.12), Vector3(0.2, 0.26, 0.2), "", ["b8764a", "4a7a86", "d8cba8", "7a4a34"][r.randi() % 4])
				z += 0.27
	solid.call(Vector3(sx, 1.0, sz), Vector3(0.5, 2.0, 1.6))
	# hearth or kitchen corner
	var hx := 2.5 if v != 1 else -0.2
	if H.fire:
		put.call(Vector3(hx, 0.75, -Z + 0.30), Vector3(1.7, 1.5, 0.6), H.stone, "ffffff", 0.7)
		put.call(Vector3(hx, 2.3, -Z + 0.22), Vector3(1.1, 1.7, 0.44), H.stone, "ffffff", 0.7)
		put.call(Vector3(hx, 1.53, -Z + 0.34), Vector3(1.95, 0.10, 0.74), "darkwood", "ffffff", 0.7)
		put.call(Vector3(hx, 0.50, -Z + 0.59), Vector3(0.95, 0.9, 0.04), "", "15100e", 1.0)
		for k in 3:
			put.call(Vector3(hx - 0.2 + k * 0.2, 0.14, -Z + 0.68), Vector3(0.6, 0.11, 0.11), "bark", "ffffff", 1.0, 0.5 - k * 0.5)
		for k in 5:
			var fl := thing("i_orb", O + Vector3(hx - 0.24 + k * 0.12, 0.28 + 0.07 * (k % 2), -Z + 0.68), 0.55)
			fl.scale = Vector3(0.35, 0.8 + 0.4 * (k % 2), 0.35)
			fl.material_override = flame_mat()
		lamps.append({"p": O + Vector3(hx, 0.7, -Z + 1.1), "c": Color(1, 0.52, 0.2), "r": 5.5, "k": 1.9, "on": -1.0, "s": randf() * 9})
	else:
		put.call(Vector3(hx, 0.45, -Z + 0.32), Vector3(2.0, 0.9, 0.62), H.stone, "ffffff", 0.7)
		put.call(Vector3(hx, 0.93, -Z + 0.33), Vector3(2.1, 0.06, 0.68), H.wood[0], H.wood[1], 0.8)
		for k in 4:
			ball.call(Vector3(hx - 0.75 + k * 0.45, 1.08, -Z + 0.3), Vector3(0.26, 0.24 + 0.08 * (k % 2), 0.26), "", ["a8603a", "3f6a7a", "c9b48a", "8a3a2a"][k])
		put.call(Vector3(hx, 1.75, -Z + 0.16), Vector3(1.8, 0.05, 0.30), H.wood[0], H.wood[1], 0.8)
		for k in 5:
			ball.call(Vector3(hx - 0.7 + k * 0.34, 1.90, -Z + 0.16), Vector3(0.17, 0.25, 0.17), "", ["d8cba8", "7a4a34", "4a7a56", "b8863a", "5a4a6a"][k])
	solid.call(Vector3(hx, 0.6, -Z + 0.35), Vector3(2.0, 1.2, 0.8))
	# pictures, plant, lamp
	for q in [[Vector3(0.5 if v != 1 else -2.9, 1.8, -Z + 0.03), "paintA"], [Vector3(-2.6 if v != 1 else 2.6, 1.8, Z - 0.03), "paintB"]]:
		put.call(q[0], Vector3(0.95, 0.70, 0.05), "", "8a6a34", 1.0)
		var pq := MeshInstance3D.new()
		var pm := QuadMesh.new()
		pm.size = Vector2(0.82, 0.57)
		pq.mesh = pm
		var pt := ShaderMaterial.new()
		pt.shader = paint_shader
		keep(pt)
		pt.set_shader_parameter("tex", tex(q[1]))
		pt.set_shader_parameter("bumpy", 0.0)
		pq.material_override = pt
		pq.position = O + q[0] + Vector3(0, 0, 0.03 if q[0].z < 0 else -0.03)
		pq.rotation.y = 0.0 if q[0].z < 0 else PI
		add_child(pq)
	var px := -X + 0.5 if v != 1 else X - 0.5
	ball.call(Vector3(px, 0.2, Z - 0.55), Vector3(0.46, 0.44, 0.46), "plaster", "b5653f")
	var lf := MeshInstance3D.new()
	lf.mesh = leaf_mesh([[0, 0.4, 0, 0.42], [0.12, 0.75, 0.05, 0.34], [-0.1, 0.65, -0.1, 0.30]], r, 7)
	lf.material_override = leafy("leaf_dark")
	lf.position = O + Vector3(px, 0.3, Z - 0.55)
	add_child(lf)
	add_solid("cyl", O.x + px, O.z + Z - 0.55, 0.3, 0, 0, O.y - 1, O.y + 1)
	put.call(Vector3(0, Y - 0.35, -0.2), Vector3(0.02, 0.5, 0.02), "", "2a2420", 1.0)
	ball.call(Vector3(0, Y - 0.68, -0.2), Vector3(0.34, 0.30, 0.34), "", "ffe9b8")
	lamps.append({"p": O + Vector3(0, Y - 0.85, -0.2), "c": Color(1, 0.78, 0.48), "r": 6.5, "k": 1.25, "on": -1.0, "s": 0.0})
	for k in bag:
		var st: SurfaceTool = bag[k]
		var a: PackedStringArray = k.split("|")
		var m := ShaderMaterial.new()
		m.shader = paint_shader
		keep(m)
		m.set_shader_parameter("tex", tex(a[0]) if a[0] != "" else white_tex())
		m.set_shader_parameter("tint", Color(a[1]))
		if a[1] == "ffe9b8":
			m.set_shader_parameter("lit", 1.4)
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = m
		add_child(mi)
	# walls to bump into and a floor to stand on
	for q in [[0, -Z - 0.5, X + 1, 0.5], [0, Z + 0.5, X + 1, 0.5], [-X - 0.5, 0, 0.5, Z + 1], [X + 0.5, 0, 0.5, Z + 1]]:
		add_solid("box", O.x + q[0], O.z + q[1], q[2], q[3], 0, O.y - 3, O.y + 6)
	var e := [Vector2(O.x, O.z), X + 1, Z + 1, 0.0, O.y, O.y]
	for i in range(int(floor((O.x - 6) / 12)), int(floor((O.x + 6) / 12)) + 1):
		for j in range(-1, 1):
			var kk := Vector2i(i, j)
			if not plats.has(kk):
				plats[kk] = []
			plats[kk].append(e)

func white_tex() -> Texture2D:
	return ImageTexture.create_from_image(Image.create_from_data(1, 1, false, Image.FORMAT_RGB8, PackedByteArray([255, 255, 255])))

# ------------------------------------------------------------ what to do: the little list and the help box

func list_todo() -> void:
	var l := []
	if boss_on or finds.is_empty():
		hud.todo = []
		return
	if not is_night:
		for f in finds:
			if f.slot < 3:
				l.append([hud.icon(item_name(f.id)), f.name, have(f.id)])
		var helped := guides.filter(func(q): return q.g.type != "stone" and (q.f.told or have(q.f.id))).size()
		l.append([hud.icon("i_teddy"), "Help people  %d / %d" % [helped, guides.filter(func(q): return q.g.type != "stone").size()], helped >= 3])
		l.append([hud.icon("w_" + Lore.WEAPONS[id][0]), "Weapons  %d" % weapons_here().size(), weapons_here().size() >= 2])
		l.append([hud.icon("i_nightlight"), "Sleep", false])
	else:
		for q in trials:
			l.append([hud.icon({"seal": "i_crystal", "fires": "i_torch", "collect": "i_mapbit", "order": "i_orb"}[q.kind]), q.name + ("  %d / %d" % [q.got, q.bits.size()] if q.kind in ["fires", "collect"] and not q.done else ""), q.done])
		l.append([hud.icon("i_nightlight"), Lore.BOSS[W0.boss].name.capitalize(), false])
	hud.todo = l

func open_help() -> void:
	var rows := []
	if not is_night:
		var pics := []
		var names := []
		for f in finds:
			if f.slot < 3:
				pics.append([hud.icon(item_name(f.id)), have(f.id)])
				names.append(f.name)
		rows.append({"pics": pics, "head": "1.  Find these 3 souvenirs", "text": "%s. They shine and sparkle, so look for the light." % ", ".join(PackedStringArray(names)), "done": found_count() == 3, "known": true})
		rows.append({"pics": [[hud.icon("i_teddy"), false]], "head": "2.  Help 3 people", "text": "Look for \\"Needs your help\\" under a name. Do the small job. Then that person walks with you and shows you one hidden thing.", "done": false, "known": true})
		rows.append({"pics": [[hud.icon("i_scroll"), false]], "head": "3.  Read the old carved stones", "text": "They give clues. Your diary keeps every clue. Press Tab to read it.", "done": false, "known": true})
		rows.append({"pics": [[hud.icon("w_" + Lore.WEAPONS[id][0]), have(Lore.WEAPONS[id][0])], [hud.icon("i_coin"), false], [hud.icon("i_gemc"), false]], "head": "4.  Collect extra things", "text": "Weapons make the night easier. Coins buy the next ticket. You can walk into houses too, and there are coins inside.", "done": false, "known": true})
		rows.append({"pics": [[hud.icon("i_nightlight"), false]], "head": "5.  Go to bed", "text": "When you have all 3 souvenirs, sleep at %s. Then the night begins." % bed_name(), "done": false, "known": true})
	else:
		var n := 1
		for q in trials:
			rows.append({"pics": [[hud.icon({"seal": "i_crystal", "fires": "i_torch", "collect": "i_mapbit", "order": "i_orb"}[q.kind]), q.done]], "head": "%d.  %s" % [n, q.name], "text": {"seal": "Beat the big guardian first. Then stand at the glowing stone and hold E until it breaks.", "fires": "Find every fire bowl. Stand next to it and hold E until it burns.", "collect": "Find all the shining pieces. Walk over them. Then bring them to the stone table and press E.", "order": "Watch which stones light up. Then step on them in the same order. Do it 3 times."}[q.kind], "done": q.done, "known": true})
			n += 1
		var pw: Array = Lore.POWERS[id]
		rows.append({"pics": [[hud.icon("i_" + pw[0].item), false], [hud.icon("i_" + pw[1].item), false], [hud.icon("i_" + pw[2].item), false]], "head": "4.  Face %s" % Lore.BOSS[W0.boss].name.capitalize(), "text": "The way opens after all 3 jobs. Its armour breaks when you use the right souvenir: keys 1, 2 and 3. Then hit it fast.", "done": false, "known": true})
		rows.append({"pics": [[hud.icon("i_teddy"), false]], "head": "Stay safe", "text": "Left click hits. Right click blocks. C rolls away. F eats a snack and gives health back.", "done": false, "known": true})
	await hud.diary("What to do today" if not is_night else "What to do tonight", rows, "Let's go!")

# ------------------------------------------------------------ sleep
''')
# help opens by itself the first time, H later
r('	elif P.stage == 0 and found_count() == 0 and N.is_empty() and not quiet:\n','	elif N.is_empty() and not quiet:\n		show_help = true\n	if false:\n')
r('	var tab := tap(KEY_TAB, "diary")\n','	var tab := tap(KEY_TAB, "diary")\n	var want_help := tap(KEY_H, "help") or (show_help and not busy and not hud.asking)\n	todo_t -= raw\n	if todo_t < 0:\n		todo_t = 1.0\n		list_todo()\n')
r('	if tab and not busy and not leaving:\n		diary_on = true\n		await open_diary()','	if (tab or want_help) and not busy and not leaving:\n		show_help = false\n		diary_on = true\n		await (open_help() if want_help else open_diary())')
r('var diary_on := false\n','var diary_on := false\nvar show_help := false\nvar todo_t := 0.0\n')
r('	hud.say(Lore.NIGHT[id], 6.0)','	hud.say(Lore.NIGHT[id], 6.0)\n	show_help = not quiet')
r('"Open my diary", ','"What do I do?", "Open my diary", ')
r('		elif a == 1:\n			await open_diary()\n		elif a == 2:','		elif a == 1:\n			await open_help()\n		elif a == 2:\n			await open_diary()\n		elif a == 3:')
r('		elif a == 3:\n			Game.switch_music()','		elif a == 4:\n			Game.switch_music()')
r('"map" if a == 4 else "place"','"map" if a == 5 else "place"'); r('"map" if a == 4 else "menu"','"map" if a == 5 else "menu"')
# bikes sized for real children
r('		add_child(r.n)\n		var fwd','		add_child(r.n)\n		if hero.human:\n			r.n.scale = Vector3.ONE * 0.80\n			r.seat *= 0.80\n		var fwd')
r('	var a := 0.391\n	var b := 0.445\n','	var a: float = hero.L1 if hero.human else 0.391\n	var b: float = hero.L2 * 0.93 if hero.human else 0.445\n	if hero.human:\n		dx *= 0.80\n		dy *= 0.80\n')
r('reach_leg(q[0], 0.06 + 0.13 * cos(-u), r.seat - 0.31 - 0.13 * sin(-u))','reach_leg(q[0], 0.06 + 0.13 * cos(-u), 0.86 - 0.31 - 0.13 * sin(-u))')
s=s.replace('r.seat - 0.33)','0.80 - 0.33)')
# overlay: names above heads, handsome maps
r('	for q in numbers:\n		if cam.is','''	if not busy and room in ["", "house"] and not boss_on:
		name_tags(o)
	for q in numbers:
		if cam.is''')
a=s.index('	var big: bool = hud.big_map'); b=s.index('	var h := to.call(pos) as Vector2'); s=s[:a]+'''	var big: bool = hud.big_map
	var R := 80.0 if not big else (minf(s.x, s.y) - 150.0) / 2
	var at := Vector2(s.x - R - 26, R + 26 + (54 if hud.show_boss > 0 else 0)) if not big else s / 2 + Vector2(0, 22)
	var span := 250.0 if not big else 900.0
	var cp := Vector2(pos.x, pos.z) if not big else Vector2.ZERO
	var shade := Color.WHITE if not is_night else Color(0.50, 0.58, 0.92)
	if big:
		o.draw_rect(Rect2(Vector2.ZERO, s), Color(0.02, 0.05, 0.14, 0.62))
		var fr := Rect2(at - Vector2(R + 22, R + 22), Vector2(R + 22, R + 22) * 2)
		frame_pen(o, fr, Color("6b4526"), Color("d8a552"), 20, 5)
		frame_pen(o, fr.grow(-10), Color("f6e6c2"), Color("a87a3c"), 12, 2)
		o.draw_texture_rect(map_tex, Rect2(at - Vector2(R, R), Vector2(R, R) * 2), false, shade)
		o.draw_rect(Rect2(at - Vector2(R, R), Vector2(R, R) * 2), Color("5a3a1e"), false, 3)
		for k in range(1, 6):
			var g := -R + k * R / 3
			o.draw_line(at + Vector2(g, -R), at + Vector2(g, R), Color(1, 1, 1, 0.10), 1)
			o.draw_line(at + Vector2(-R, g), at + Vector2(R, g), Color(1, 1, 1, 0.10), 1)
		var tw: float = hud.cinzel.get_string_size(W0.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x + 80
		var tr := Rect2(at.x - tw / 2, at.y - R - 58, tw, 50)
		frame_pen(o, tr, Color("b8472f"), Color("ffe3a6"), 25, 3)
		o.draw_string(hud.cinzel, tr.position + Vector2(0, 36), W0.name, HORIZONTAL_ALIGNMENT_CENTER, tw, 30, Color.WHITE)
		var c0 := at + Vector2(R - 62, -R + 66)
		o.draw_circle(c0, 46, Color(0.99, 0.94, 0.82, 0.92), true, -1, true)
		o.draw_arc(c0, 46, 0, TAU, 48, Color("8a5a2a"), 3, true)
		for k in 8:
			var v := Vector2.from_angle(k * PI / 4 - PI / 2)
			var l := 32.0 if k % 2 == 0 else 18.0
			var n2 := v.orthogonal() * 6
			o.draw_colored_polygon(PackedVector2Array([c0 + v * l, c0 + n2, c0 - n2]), Color("c8402f") if k == 0 else Color("6b4526"))
		for q in [["N", Vector2(0, -36)], ["E", Vector2(38, 5)], ["S", Vector2(0, 45)], ["W", Vector2(-38, 5)]]:
			o.draw_string(hud.cinzel, c0 + q[1] + Vector2(-10, 0), q[0], HORIZONTAL_ALIGNMENT_CENTER, 20, 14, Color("3b2a1e"))
	else:
		var pts := PackedVector2Array()
		var uv := PackedVector2Array()
		for i in 64:
			var v := Vector2.from_angle(i * TAU / 64)
			pts.append(at + v * R)
			uv.append((cp + v * span / 2 + Vector2(half, half)) / 900.0)
		o.draw_circle(at + Vector2(0, 3), R + 8, Color(0, 0, 0, 0.35), true, -1, true)
		o.draw_circle(at, R + 7, Color("6b4526"), true, -1, true)
		o.draw_colored_polygon(pts, Color("2b5f86"))
		o.draw_polygon(pts, PackedColorArray([shade]), uv, map_tex)
		o.draw_arc(at, R + 1, 0, TAU, 64, Color("ffd98a"), 3, true)
		o.draw_circle(at + Vector2(0, -R - 1), 11, Color("b8472f"), true, -1, true)
		o.draw_string(hud.cinzel, at + Vector2(-10, -R + 4), "N", HORIZONTAL_ALIGNMENT_CENTER, 20, 13, Color.WHITE)
	var to := func(p: Vector3) -> Vector2: return at + ((Vector2(p.x, p.z) - cp) / (span / 2) * R).limit_length(R * (1.0 if not big else 1.4))
'''+s[b:]
r('	o.draw_colored_polygon(PackedVector2Array([h + a * 11, h + a.rotated(2.5) * 9, h - a * 3, h + a.rotated(-2.5) * 9]), Color.WHITE)','''	var z := 1.0 if not big else 1.5 + 0.12 * sin(t * 4)
	if big:
		o.draw_circle(h, 20 + 3 * sin(t * 4), Color(1, 0.86, 0.3, 0.30), true, -1, true)
	for q in [[4.0, Color("3b1a10")], [0.0, Color("ffef9a") if big else Color.WHITE]]:
		var k: float = q[0]
		o.draw_colored_polygon(PackedVector2Array([h + a * (12 + k) * z, h + a.rotated(2.5) * (10 + k) * z, h - a * 3 * z, h + a.rotated(-2.5) * (10 + k) * z]), q[1])
	if big:
		var w := 56.0
		frame_pen(o, Rect2(h + Vector2(-w / 2, 22), Vector2(w, 24)), Color("173a5e"), Color("ffe3a6"), 12, 2)
		o.draw_string(hud.cinzel, h + Vector2(-w / 2, 40), "You", HORIZONTAL_ALIGNMENT_CENTER, w, 15, Color.WHITE)

func frame_pen(o: Control, q: Rect2, bg: Color, edge: Color, rad: int, w: int) -> void:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.border_color = edge
	b.set_border_width_all(w)
	b.set_corner_radius_all(rad)
	o.draw_style_box(b, q)

## Names float over people as you come near.
func name_tags(o: Control) -> void:
	var l := []
	if room == "house":
		if host:
			l.append([host, host_name, "", 0.0])
	elif not is_night:
		for f in folk:
			if f.n and f.n.visible:
				l.append([f.n, f.name, "Give the parcel here" if parcel_for(f) else "", 0.0])
		for q in guides:
			if q.n and is_instance_valid(q.n) and q.n.visible:
				var open: bool = not q.f.told and not have(q.f.id)
				l.append([q.n, q.g.who, ("Needs your help" if errand.is_empty() or errand.q != q else ("Waiting for you" if errand.got < errand.need else "Come and talk to me")) if open else "Your friend", 1.0])
	for q in l:
		q.append(q[0].position.distance_to(pos))
	l = l.filter(func(q): return q[4] < (9.0 if q[2] == "" else 16.0))
	l.sort_custom(func(a, b): return a[4] < b[4])
	for q in l.slice(0, 5):
		var tall: float = q[0].o.head.y + 0.42 if q[0].human else 1.9
		var at: Vector3 = q[0].position + Vector3(0, tall, 0)
		if cam.is_position_behind(at):
			continue
		var c := cam.unproject_position(at)
		var al := clampf(((9.0 if q[2] == "" else 16.0) - q[4]) / 2.0, 0, 1)
		var w: float = hud.cinzel.get_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 30
		var tone: Color = hud.tone(q[1])
		frame_pen(o, Rect2(c - Vector2(w / 2, 30), Vector2(w, 30)), Color(tone, 0.92 * al), Color(1, 0.96, 0.84, al), 14, 2)
		o.draw_string(hud.cinzel, c - Vector2(w / 2, 9), q[1], HORIZONTAL_ALIGNMENT_CENTER, w, 18, Color(1, 1, 1, al))
		if q[2] != "":
			var w2: float = hud.spectral.get_string_size(q[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 22
			var hot: bool = q[2] != "Your friend"
			frame_pen(o, Rect2(c + Vector2(-w2 / 2, 3), Vector2(w2, 22)), Color("ffd23f", al) if hot else Color("dff0d8", al), Color(1, 1, 1, al), 11, 1)
			o.draw_string(hud.spectral, c + Vector2(-w2 / 2, 19), q[2], HORIZONTAL_ALIGNMENT_CENTER, w2, 15, Color(0.23, 0.14, 0.08, al))''')
r('	if room != "":\n		return\n	var big','	if room != "":\n		return\n	var big')
open(p,'w').write(s)
# ---------------- lore
q='/home/claude/MidnightSouvenirs/scripts/lore.gd'; L=open(q).read()
if 'const NAMES' not in L: L+='''
const WOMEN := ["m1", "m3", "n1", "b2", "e2", "d2", "f1", "f3", "x1", "j1", "l2", "mum", "mira", "zara", "yuki", "amara", "noor", "luna"]
const NAMES := {"maldives": {"f": ["Leena", "Mariyam", "Sana", "Coral", "Nadia"], "m": ["Adam", "Hassan", "Ismail", "Reef", "Zain"]}, "norway": {"f": ["Signe", "Freya", "Liv", "Solveig", "Maja"], "m": ["Lars", "Erik", "Olav", "Magnus", "Nils"]}, "brazil": {"f": ["Bianca", "Marina", "Rosa", "Lucia", "Paula"], "m": ["Rafael", "Bruno", "Pedro", "Caio", "Mario"]}, "egypt": {"f": ["Layla", "Amina", "Dalia", "Mona", "Salwa"], "m": ["Omar", "Tarek", "Youssef", "Sami", "Farid"]}, "baghdad": {"f": ["Zaina", "Hala", "Rania", "Samira", "Farah"], "m": ["Idris", "Jamal", "Khalil", "Nabil", "Rashid"]}, "florence": {"f": ["Chiara", "Elena", "Sofia", "Lucia", "Francesca"], "m": ["Marco", "Paolo", "Matteo", "Luca", "Enzo"]}, "mexico": {"f": ["Carmen", "Elena", "Ximena", "Lupita", "Isabel"], "m": ["Carlos", "Miguel", "Pablo", "Javier", "Luis"]}, "japan": {"f": ["Aiko", "Yumi", "Sakura", "Emi", "Naoko"], "m": ["Takeshi", "Ren", "Sora", "Daichi", "Hiro"]}, "london": {"f": ["Alice", "Emma", "Charlotte", "Grace", "Lily"], "m": ["Arthur", "Henry", "George", "Oliver", "Jack"]}, "home": {"f": ["Anna", "Kate", "Julia", "Ruth", "Ellie"], "m": ["Tom", "Ben", "Peter", "Sam", "Will"]}}
## The look of the rooms inside: textures with a colour, two cloth colours, rug, fireplace.
const HOMES := {"maldives": {"wall": ["plaster", "f3e6cc"], "floor": ["planks", "ffffff"], "wood": ["whitewood", "ffffff"], "door": "bluewood", "cloth": ["2f7f96", "f0e2c0"], "rug": "rug", "fire": false, "stone": "palestone"}, "norway": {"wall": ["planks", "e8d2b0"], "floor": ["greywood", "ffffff"], "wood": ["planks", "c9a98a"], "door": "redwood", "cloth": ["a8342f", "f0e8da"], "rug": "carpetR", "fire": true, "stone": "greystone"}, "brazil": {"wall": ["greenwood", "f0f0e0"], "floor": ["planks", "d8c0a0"], "wood": ["planks", "ffffff"], "door": "greenwood", "cloth": ["d8a02f", "3f8a5a"], "rug": "rug", "fire": false, "stone": "mudbrick"}, "egypt": {"wall": ["plaster", "dcb988"], "floor": ["palestone", "ffffff"], "wood": ["planks", "d8b890"], "door": "bluewood", "cloth": ["2f6a8a", "d8a84a"], "rug": "carpetB", "fire": false, "stone": "sandstone"}, "baghdad": {"wall": ["plaster", "e2c9a4"], "floor": ["bluetile", "d8d0c8"], "wood": ["darkwood", "e8d0b8"], "door": "darkwood", "cloth": ["7a2f5a", "d8a84a"], "rug": "carpetR", "fire": false, "stone": "palestone"}, "florence": {"wall": ["plaster", "e6c48c"], "floor": ["pave", "ffffff"], "wood": ["darkwood", "ffffff"], "door": "greenwood", "cloth": ["8f3a34", "e8d8b0"], "rug": "carpetR", "fire": true, "stone": "palestone"}, "mexico": {"wall": ["plaster", "e09a7a"], "floor": ["pave", "f0e0d0"], "wood": ["planks", "ffffff"], "door": "bluewood", "cloth": ["c8386a", "38a0a0"], "rug": "rug", "fire": false, "stone": "mudbrick"}, "japan": {"wall": ["plaster", "ece2cc"], "floor": ["thatch", "e8e0c0"], "wood": ["darkwood", "ffffff"], "door": "darkwood", "cloth": ["34466e", "d8cba8"], "rug": "carpetB", "fire": false, "stone": "greystone"}, "london": {"wall": ["greenwood", "c8d8c8"], "floor": ["floor", "ffffff"], "wood": ["darkwood", "ffffff"], "door": "redwood", "cloth": ["7a2f34", "d8c090"], "rug": "carpetR", "fire": true, "stone": "brick"}, "home": {"wall": ["plaster", "cfe0ea"], "floor": ["floor", "ffffff"], "wood": ["whitewood", "ffffff"], "door": "bluewood", "cloth": ["4a78a8", "f0e2c8"], "rug": "carpetB", "fire": true, "stone": "brick"}}
'''
open(q,'w').write(L)
# ---------------- HUD
q='/home/claude/MidnightSouvenirs/scripts/hud2d.gd'; s=open(q).read()
r('var can_ride := false\n','var can_ride := false\nvar todo := []                # the little list: [picture, words, done]\n')
r('		charms(s)\n','		charms(s)\n		if not big_map and not asking:\n			todo_card(s)\n')
r('## Each charm shows a dial','''func todo_card(s: Vector2) -> void:
	if todo.is_empty() or s.y < 480:
		return
	var h := 34.0
	var w := 236.0
	var o := Vector2(22, 66 if show_play < 0.5 else 164)
	if touch:
		o.y += 130
	card(Rect2(o, Vector2(w, 34 + h * todo.size())), Color("fff5dc", 0.90), Color("d59a3e"), 16, 3)
	card(Rect2(o + Vector2(10, -13), Vector2(108, 28)), Color("b8472f"), Color("ffe3a6"), 13, 2)
	paint.draw_string(cinzel, o + Vector2(10, 7), "To do", HORIZONTAL_ALIGNMENT_CENTER, 108, 16, Color.WHITE)
	if not touch:
		paint.draw_string(spectral, o + Vector2(w - 86, 16), "H = help", HORIZONTAL_ALIGNMENT_RIGHT, 74, 14, Color("8a6a48"))
	var y := o.y + 24
	for q in todo:
		if q[0]:
			paint.draw_texture_rect(q[0], Rect2(o.x + 10, y, 30, 30), false, Color.WHITE if q[2] else Color(1, 1, 1, 0.92))
		var fs := fit(spectral, q[1], 17, w - 82)
		paint.draw_string(spectral, Vector2(o.x + 46, y + 21), q[1], HORIZONTAL_ALIGNMENT_LEFT, w - 80, fs, Color("2f7d46") if q[2] else INK)
		var c := Vector2(o.x + w - 20, y + 15)
		paint.draw_circle(c, 9, Color("2f9a56") if q[2] else Color(1, 1, 1, 0.8), true, -1, true)
		paint.draw_arc(c, 9, 0, TAU, 24, Color("a87a3c"), 1.5, true)
		if q[2]:
			paint.draw_polyline(PackedVector2Array([c + Vector2(-4, 0), c + Vector2(-1, 4), c + Vector2(5, -4)]), Color.WHITE, 2.5, true)
		y += h

## Each charm shows a dial''')
r('func diary(head: String, rows: Array) -> void:','func diary(head: String, rows: Array, close := "Close the diary") -> void:')
r('gold_button("Close the diary", cinzel, 21, HUES[2])','gold_button(close, cinzel, 21, HUES[2])')
r('		var im := TextureRect.new()\n		im.texture = q.pic\n		im.custom_minimum_size = Vector2(62, 62)','''		if q.has("pics"):
			var g := HBoxContainer.new()
			g.custom_minimum_size.x = 176
			g.alignment = BoxContainer.ALIGNMENT_CENTER
			g.add_theme_constant_override("separation", 4)
			h.add_child(g)
			for p in q.pics:
				var pt := TextureRect.new()
				pt.texture = p[0]
				pt.custom_minimum_size = Vector2(54, 54) if q.pics.size() > 1 else Vector2(66, 66)
				pt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				pt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				g.add_child(pt)
				if p[1]:
					pt.draw.connect(func():
						var c := Vector2(pt.size.x - 9, pt.size.y - 9)
						pt.draw_circle(c, 10, Color("2f9a56"), true, -1, true)
						pt.draw_polyline(PackedVector2Array([c + Vector2(-5, 0), c + Vector2(-1, 4), c + Vector2(5, -4)]), Color.WHITE, 3, true))
			var w3 := VBoxContainer.new()
			w3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			w3.add_theme_constant_override("separation", 0)
			h.add_child(w3)
			w3.add_child(note(q.head, cinzel, 21, Color("2f7d46") if q.done else Color("7a3a20"), 600))
			w3.add_child(note(q.text, spectral, 19, INK, 600))
			continue
		var im := TextureRect.new()
		im.texture = q.pic
		im.custom_minimum_size = Vector2(62, 62)''')
r('d["diary"] = [Vector2(110, 170), 28, "Diary"]','d["diary"] = [Vector2(110, 170), 28, "Diary"]\n	d["help"] = [Vector2(176, 170), 26, "Help"]')
r('"diary": d["diary"]}\n		if can_ride','"diary": d["diary"], "help": d["help"]}\n		if can_ride')
open(q,'w').write(s)
# ---------------- how to play
q='/home/claude/MidnightSouvenirs/scripts/menu.gd'; s=open(q).read()
a=s.index('	help = PanelContainer.new()'); b=s.index('func _exit_tree'); s=s[:a]+'''	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.08, 0.2, 0.55)
	help = shade
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cc := CenterContainer.new()
	shade.add_child(cc)
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", Hud.paper(26))
	cc.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	pc.add_child(v)
	var ink := Color("3b2a1e")
	v.add_child(Hud.note("How to play", cinzel, 36, Color("b8472f"), 1040, true))
	var two := HBoxContainer.new()
	two.add_theme_constant_override("separation", 26)
	v.add_child(two)
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 9)
	two.add_child(left)
	for q in [["i_shell", "By day: find 3 souvenirs", "They shine and sparkle. Pick them up with E."], ["i_teddy", "Help people", "Do a small job, and they show you one hidden thing."], ["i_coin", "Collect coins and gems", "They buy tickets, friends and upgrades. Look inside houses too."], ["i_nightlight", "Go to bed", "With 3 souvenirs you can sleep. Then the night begins."], ["w_cutlass", "By night: 3 jobs, then the boss", "Your souvenirs are magic now. The right one breaks its armour."]]:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		left.add_child(h)
		var im := TextureRect.new()
		im.texture = Hud.icon(q[0])
		im.custom_minimum_size = Vector2(62, 62)
		im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		h.add_child(im)
		var w := VBoxContainer.new()
		w.add_theme_constant_override("separation", 0)
		h.add_child(w)
		w.add_child(Hud.note(q[1], cinzel, 20, Color("7a3a20"), 400))
		w.add_child(Hud.note(q[2], spectral, 18, ink, 400))
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 7)
	two.add_child(g)
	for q in [["W A S D", "Move"], ["Mouse", "Look around"], ["Shift", "Run"], ["Space", "Jump"], ["E", "Talk, take, open"], ["H", "What do I do?"], ["Tab", "Diary"], ["M", "Map"], ["V", "Call your bike"], ["Esc", "Pause and save"], ["Left click", "Hit"], ["Right click", "Block"], ["C", "Roll"], ["1  2  3", "Souvenir magic"], ["F", "Eat a snack"], ["Q", "Change weapon"]]:
		var k := PanelContainer.new()
		var sb := Hud.paper(4, Color("2b4f78"), Color("88b4dc"))
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(9)
		sb.shadow_size = 0
		k.add_theme_stylebox_override("panel", sb)
		k.add_child(Hud.note(q[0], cinzel, 15, Color.WHITE, 104, true))
		k.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		g.add_child(k)
		var tl := Hud.note(q[1], spectral, 18, ink, 138)
		tl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		g.add_child(tl)
	v.add_child(Hud.note("On a phone: left thumb moves, right thumb looks, buttons do the rest.", spectral, 17, Color("7a5a3a"), 1040, true))
	var b := Hud.gold_button("Close", cinzel, 22, Color("2f8f56"))
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func(): Game.play("click"); show_help())
	v.add_child(b)

'''+s[b:]
r('var help: PanelContainer','var help: Control')
r('	doll.visible = help == null\n','')
open(q,'w').write(s)
