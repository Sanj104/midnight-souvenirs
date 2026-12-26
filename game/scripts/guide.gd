extends Node3D
## Never lost: a trail of light along the paths, a pillar over the goal, a hint when somebody wanders
## about for too long, and a hand out of any hole.
var g                            # the place
var on := false
var goal := {}                   # name, p, near
var path := PackedVector2Array()
var trail: MultiMeshInstance3D
var beam: MeshInstance3D
var tick_t := 0.0
var idle_t := 0.0                # seconds without any progress
var score := -1
var said := 0
var good := []                   # places where the traveller stood safely
var good_t := 0.0
var push_t := 0.0
var look_t := 0.0             # do not search for a new road more often than this
var push_from := Vector3.INF
var push_dir := []
const STEP := 2.1

func setup(place) -> void:
	g = place
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [-1.0, 1.0]:          # an arrow head lying on the ground, pointing along +z
		var a := Vector3(0, 0, 0.42)
		var b := Vector3(0.42 * s, 0, -0.10)
		var c := Vector3(0.42 * s, 0, -0.34)
		var d := Vector3(0, 0, 0.16)
		for q in [a, b, c, a, c, d]:
			st.set_normal(Vector3.UP)
			st.add_vertex(q)
	trail = MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = st.commit()
	mm.instance_count = 30
	mm.visible_instance_count = 0
	trail.multimesh = mm
	var m := ShaderMaterial.new()
	m.shader = g.shader("shader_type spatial;\nrender_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, blend_mix, depth_draw_never;\nvarying float k;\nvoid vertex(){ k = INSTANCE_CUSTOM.x; VERTEX.y += .06+.05*sin(TIME*3.-k*.7); }\nvoid fragment(){ float w = pow(.5+.5*sin(TIME*4.-k*.62),3.); ALBEDO = mix(vec3(1.,.70,.14), vec3(1.5,1.3,.75), w); ALPHA = (.8+.2*w)*smoothstep(0.,2.,k)*(1.-smoothstep(20.,29.,k)); }")
	trail.material_override = m
	trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	trail.custom_aabb = AABB(Vector3(-600, -60, -600), Vector3(1200, 300, 1200))
	add_child(trail)
	beam = MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = 1.1
	cy.bottom_radius = 1.1
	cy.height = 70
	cy.radial_segments = 14
	cy.rings = 1
	cy.cap_top = false
	cy.cap_bottom = false
	beam.mesh = cy
	var b2 := ShaderMaterial.new()
	b2.shader = g.shader("shader_type spatial;\nrender_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, blend_add, depth_draw_never;\nvoid fragment(){ float e = pow(abs(dot(NORMAL,VIEW)),2.2); float up = 1.-UV.y*2.; up = clamp(1.-UV.y,0.,1.); ALBEDO = vec3(1.,.78,.32)*e*pow(1.-up,1.6)*(.42+.10*sin(TIME*2.+UV.y*30.)); }")
	beam.material_override = b2
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam.hide()
	add_child(beam)

func home() -> Dictionary:
	return {"name": g.W0.bed[2], "p": g.on_land(g.W0.bed[0], g.W0.bed[1]), "near": 5.0}

func town() -> Dictionary:
	return {"name": "the town", "p": g.on_land(g.W0.start[0], g.W0.start[1]), "near": 6.0}

func nearest(l: Array) -> Dictionary:
	var best := {}
	var bd := 1e9
	for q in l:
		var d: float = g.pos.distance_to(q.p)
		if d < bd:
			bd = d
			best = q
	return best

## The thing that helps most right now.
func next() -> Dictionary:
	if g.boss_on or g.room != "":
		return {}
	if g.is_night:
		if g.trials_left() == 0:
			return {"name": g.Lore.BOSS[g.W0.boss].name.capitalize(), "p": g.on_land(g.W0.arena[0], g.W0.arena[1]), "near": 14.0}
		return nearest(g.trials.filter(func(q): return not q.done).map(func(q): return {"name": q.name, "p": q.p, "near": 7.0}))
	if not g.errand.is_empty():
		var e: Dictionary = g.errand
		if e.got < e.need:
			if e.has("to"):
				return {"name": e.to.name, "p": g.on_land(e.to.at[0], e.to.at[1]), "near": 3.0, "who": e.to}
			var left: Array = e.things.filter(func(x): return x and is_instance_valid(x) and x.visible).map(func(x): return {"name": e.g.label, "p": x.position, "near": 6.0})
			if left.size() > 0:
				return nearest(left)
		return {"name": e.g.who, "p": e.q.p, "near": 3.0}
	if g.found_count() == 3:
		return home()
	var told: Array = g.finds.filter(func(f): return f.told and not g.have(f.id) and f.slot < 3).map(func(f): return {"name": f.name, "p": f.p, "near": 16.0, "hidden": true})
	if told.size() > 0:
		return nearest(told)
	return nearest(g.open_guides().filter(func(q): return q.f.slot < 3).map(func(q): return {"name": "the old carved stone" if q.g.type == "stone" else q.g.who, "p": q.p, "near": 3.5}))

## The menu behind the compass button.
var asking := false          # the "Where to?" sheet is open
func open() -> void:
	if g.room == "hall":
		in_hall()
		return
	if g.room != "" or g.boss_on:
		g.hud.say("The way out is the door you came in by." if g.room != "" else "No time to get lost now!", 2.6)
		return
	var n := next()
	var opts := []
	var acts := []
	if on:
		opts.append("Switch the guide light off")
		acts.append(stop)
	if not n.is_empty():
		opts.append(("Show me where to look for the %s" if n.has("hidden") else "Show me the way to %s") % n.name)
		acts.append(func(): start(n))
	if n.get("name", "") != g.W0.bed[2]:
		opts.append("Show me the way back to %s" % g.W0.bed[2])
		acts.append(func(): start(home()))
	if g.halls:
		opts.append("Show me the way into %s" % g.halls.spoken())
		acts.append(func(): start({"name": g.halls.spoken(), "p": g.halls.door.p, "near": 3.0}))
	opts.append("Carry me back to the town")
	acts.append(func(): carry())
	opts.append("Open the map")
	acts.append(func(): g.show_map(true))
	opts.append("I am not lost")
	acts.append(func(): pass)
	asking = true
	var a: int = await g.hud.choose("A trail of light can lead you anywhere. On the map you can also pick a place yourself.", opts, "Where to?")
	asking = false
	if a >= 0 and a < acts.size():
		acts[a].call()

## Inside a great building: what to do here, or straight out.
func in_hall() -> void:
	asking = true
	var a: int = await g.hud.choose("You are inside %s. The green door on the little plan is the way out." % g.halls.spoken(), ["What can I do here?", "Take me outside", "Stay here"], "Where to?")
	asking = false
	if a == 0:
		g.hud.say(g.halls.advice(), 7.0)
	elif a == 1:
		g.halls.leave()

func start(q: Dictionary) -> void:
	goal = q
	on = true
	path = PackedVector2Array()
	tick_t = 0
	beam.position = q.p + Vector3(0, 35, 0)
	beam.show()
	Game.play("chime", 1.2)
	g.hud.say("Follow the golden arrows to %s." % ("the place where the %s hides" % q.name if q.has("hidden") else q.name), 3.4)

func stop() -> void:
	on = false
	goal = {}
	beam.hide()
	trail.multimesh.visible_instance_count = 0

func carry() -> void:
	if g.busy or g.boss_on:
		return
	g.busy = true
	g.get_off()
	await Game.fade_to(1.0, 0.35)
	var q := town()
	g.pos = q.p
	g.vel = Vector3.ZERO
	g.cam_yaw = float(g.W0.yaw) + PI
	g.orbit(1.0, true)
	await Game.fade_to(0.0, 0.4)
	g.busy = false
	g.hud.say("Here you are again, safe and sound.", 2.4)

func tick(dt: float, mv: Vector2) -> void:
	if g.room != "" or g.busy or g.boss_on:
		trail.multimesh.visible_instance_count = 0
		beam.visible = false
		return
	beam.visible = on
	rescue(dt, mv)
	# has anything been achieved lately?
	var s: int = g.found_count() * 100 + g.finds.filter(func(f): return f.told).size() * 10 + g.trials_left() + int(g.errand.get("got", 0))
	if s != score:
		score = s
		idle_t = 0
	idle_t += dt
	if idle_t > (110.0 if said == 0 else 240.0) and not on and not g.hud.asking and g.danger < 0.1 and not g.quiet:
		idle_t = 0
		said += 1
		g.hud.say("Lost? %s and a trail of light shows you the way." % ("Tap Guide" if g.hud.touch else "Press G"), 5.0)
	if not on:
		return
	tick_t -= dt
	if tick_t > 0:
		return
	tick_t = 0.12
	if goal.has("who"):
		goal.p = g.on_land(goal.who.at[0], goal.who.at[1])
	var here := Vector2(g.pos.x, g.pos.z)
	if here.distance_to(Vector2(goal.p.x, goal.p.z)) < goal.near:
		g.hud.say("It must be very close now. Look around!" if goal.has("hidden") else "Here we are!", 2.6)
		Game.play("chime", 1.5)
		stop()
		return
	draw_trail(here)

func draw_trail(here: Vector2) -> void:
	look_t -= 0.12
	var bi := 0
	var bd := 1e9
	for i in path.size():
		var d := path[i].distance_squared_to(here)
		if d < bd:
			bd = d
			bi = i
	if path.is_empty() or (bd > 81.0 and look_t <= 0):
		look_t = 2.5
		path = g.road(g.pos, goal.p)
		var end := Vector2(goal.p.x, goal.p.z)
		if path.is_empty() or path[-1].distance_to(end) > 12.0:      # no road all the way: straight on from there
			var from := path[-1] if path.size() > 0 else here
			for i in range(1, int(from.distance_to(end) / 2.0)):
				path.append(from.move_toward(end, i * 2.0))
		path.append(end)
		bi = 0
	var mm: MultiMesh = trail.multimesh
	var k := 0
	var left := 1.6              # distance to the next arrow
	var a := here
	var i := bi + 1
	while i < path.size() and k < mm.instance_count:
		var b := path[i]
		var l := a.distance_to(b)
		if l < left:
			left -= l
			a = b
			i += 1
			continue
		a = a.move_toward(b, left)
		left = STEP
		var c := path[mini(i + 1, path.size() - 1)]
		var dir := (c - a).normalized() if c.distance_to(a) > 0.5 else (b - here).normalized()
		var y: float = g.top(Vector3(a.x, g.hgt(a.x, a.y) + 1.5, a.y))
		var n: Vector3 = g.slope(a.x, a.y)
		var f := Vector3(dir.x, 0, dir.y)
		f = (f - n * f.dot(n)).normalized()
		mm.set_instance_transform(k, Transform3D(Basis(n.cross(f), n, f).scaled_local(Vector3(1.35, 1.0, 1.35)), Vector3(a.x, maxf(y, -0.9) + 0.42, a.y)))
		mm.set_instance_color(k, Color.WHITE)
		mm.set_instance_custom_data(k, Color(k + 1.0, 0, 0, 0))
		k += 1
	mm.visible_instance_count = k

## Remembers safe footing, and uses it when somebody is wedged in or has fallen out of the world.
func rescue(dt: float, mv: Vector2) -> void:
	good_t += dt
	if good_t > 1.0:
		good_t = 0
		var c := Vector2i(int((g.pos.x + g.half) / 2), int((g.pos.z + g.half) / 2))
		if g.on_ground and not g.swim and g.nav.is_in_boundsv(c) and not g.nav.is_point_solid(c):
			good.append(g.pos)
			if good.size() > 12:
				good.pop_front()
	if g.pos.y < g.hgt(g.pos.x, g.pos.z) - 4.0:
		free_from("Oops! Mind the gap.")
		return
	if mv.length() < 0.5 or g.act != "":
		push_t = 0
		push_from = g.pos
		push_dir = []
		return
	if push_from == Vector3.INF or push_from.distance_to(g.pos) > 0.7:
		push_t = 0
		push_from = g.pos
		push_dir = []
	push_t += dt
	push_dir.append(Vector2(sin(g.cam_yaw), cos(g.cam_yaw)).rotated(-mv.angle()))
	if push_t > 3.5:
		var turned := false
		for q in push_dir:
			turned = turned or absf(push_dir[0].angle_to(q)) > 1.2
		push_t = 0
		push_dir = []
		if turned:
			free_from("Up you go!")

func free_from(words: String) -> void:
	var p: Vector3 = town().p
	for i in range(good.size() - 1, -1, -1):
		if good[i].distance_to(g.pos) > 1.5:
			p = good[i]
			break
	g.pos = p + Vector3(0, 0.3, 0)
	g.vel = Vector3.ZERO
	push_t = 0
	g.hud.say(words, 2.0)
	Game.play("pulse", 1.3)
