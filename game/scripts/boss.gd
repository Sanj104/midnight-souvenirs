extends Node3D
## One brain for every boss: armour that only the right souvenir breaks, three phases, and a list of attacks.
const Hero3 := preload("res://scripts/hero3d.gd")
const Beast := preload("res://scripts/beast.gd")
const Lore := preload("res://scripts/lore.gd")
var g                         # the place it lives in
var B: Dictionary
var hp := 1000.0
var full := 1000.0
var phase := 0
var body: Node3D
var arms := []                # the kraken's arms
var head: Node3D
var act := "wait"
var t := 0.0
var turn := 0
var clock := 0.0
var bare := 0.0               # seconds left without armour
var stun := 0.0
var tall := 3.0
var as_foe := {}
var goal := Vector3.ZERO
var did := false
var waves := []
var copies := []
var warn := 0.0
var sleep_t := 0.0
var home := Vector3.ZERO
var veil := 0.0
var sunk := 0.0
var hot: StandardMaterial3D
var heart := 0                # 0 not yet, 1 hidden: only a lost power breaks it, 2 broken

func rise() -> void:
	B = Lore.BOSS[g.W0.boss]
	var ix: int = Lore.ORDER.find(g.id)
	full = B.hp * (1.25 + 0.058 * ix) * (1.0 - minf(0.5, 0.05 * int(g.P.get("tries", 0))))     # every lost try leaves a mark
	B = B.duplicate()
	B.dmg = B.dmg * (1.1 + 0.032 * ix)
	hp = full
	home = Vector3(g.W0.arena[0], 0, g.W0.arena[1])
	home.y = g.top(Vector3(home.x, g.hgt(home.x, home.z) + 1, home.z))
	var away: Vector3 = home - g.pos
	away.y = 0
	if away.length() < 1:
		away = Vector3(1, 0, 0)
	position = home + away.normalized() * minf(9.0, g.W0.arena[2] * 0.45)
	if B.rig == "kraken":
		make_kraken()
		surface(atan2(away.z, away.x) + PI + 0.9)
	else:
		body = Beast.new() if B.rig == "beast" else Hero3.new()
		add_child(body)
		body.setup(B.model, g.person_mat())
		body.roam = true
		body.scale = Vector3.ONE * B.size
		tall = B.size * (1.8 if B.rig == "hero" else 1.05)
		var held: String = {"pharaoh": "sunstaff", "sorcerer": "sunstaff", "conductor": "cane", "phantom": "clockhand", "keeper": "dreamblade"}.get(g.W0.boss, "")
		if held != "":
			body.hold(g.kit_mesh["w_" + held])
		position.y = g.top(position + Vector3(0, 2, 0))
		look(g.pos, 1.0)
	hot = body.get_meta("eye") if body else null
	as_foe = {"p": position, "boss": true}
	var glow_ := OmniLight3D.new()
	glow_.light_color = Color(B.color)
	glow_.light_energy = 2.2
	glow_.omni_range = 9.0 + tall * 1.6
	glow_.omni_attenuation = 0.8
	glow_.position = Vector3(0, tall * 0.8, 0) if body else Vector3(6, 7, 0)
	if Game.light == 0:
		add_child(glow_)
	else:
		glow_.free()

func begin() -> void:
	act = "wait"
	t = 0
	g.hud.say(B.clues[0], 5.0)
	if g.W0.boss == "sorcerer":
		split()

func alive() -> bool:
	return hp > 0 and act != "end"

func chest() -> Vector3:
	return position + Vector3(0, tall * 0.55, 0) if B.rig != "kraken" else head.global_position

## Distance from a point to the boss's skin.
func near(p: Vector3) -> float:
	if B.rig == "kraken":
		var best := 99.0
		for a in arms:
			if a.down > 0:
				best = minf(best, line_gap(p, a.root, a.hit) - 1.0)
		var h := Vector2(p.x - head.global_position.x, p.z - head.global_position.z).length() - 5.0
		return minf(best, h)
	var hov: float = B.get("hover", 0.0)
	var r: float = B.size * (0.42 if B.rig == "hero" else 0.75)
	return Vector2(p.x - position.x, p.z - position.z).length() - r - hov * 0.1

func line_gap(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab := Vector2(b.x - a.x, b.z - a.z)
	var u := clampf(Vector2(p.x - a.x, p.z - a.z).dot(ab) / maxf(ab.length_squared(), 0.01), 0, 1)
	return Vector2(p.x - a.x - ab.x * u, p.z - a.z - ab.y * u).length()

func hit(d: float) -> void:
	if not alive():
		return
	if heart == 1:
		Game.play("shutter", 1.6)
		if warn <= 0:
			warn = 5.0
			g.hud.say("Its heart is hidden! Use your lost power. Press R!", 3.4)
		return
	var k := 1.7 if bare > 0 else 0.14
	if copies.size() > 0:
		k = 0.0
		for c in copies:
			if c.n.position.distance_to(g.pos) < 3.2:
				g.burst(c.n.position + Vector3(0, 1.4, 0), 14, Color(1.6, 1.3, 0.8), 4)
		if fmod(g.t, 2.0) < 0.3:
			g.hud.say("Just sand! Which one is real?", 2.0)
	hp -= d * k
	g.freeze_t = 0.05
	g.shake = maxf(g.shake, 0.3)
	g.energy = minf(100, g.energy + 3)
	Game.play("thud" if bare > 0 else "shutter", randf_range(0.9, 1.1))
	var at: Vector3 = g.pos.lerp(chest(), 0.45) + Vector3(0, 0.6, 0)
	g.burst(at, 10, Color(B.color) * 1.8, 5)
	g.pop_number(at, d * k)
	g.hud.boss = clampf(hp / full, 0, 1)
	if bare <= 0 and copies.is_empty() and warn <= 0:
		warn = 7.0
		g.hud.say(B.clues[phase], 3.6)
	if heart == 0 and phase == 2 and hp < full * 0.13:
		hp = full * 0.13
		last_stand()
	elif hp <= 0:
		finish()
	elif phase < 2 and hp < full * [0.66, 0.33][phase]:
		next_phase()

## Nearly beaten, it hides its heart. Only a lost power can reach it.
func last_stand() -> void:
	heart = 1
	bare = 0
	stun = 0
	act = "roar"
	t = 0
	g.shake = 1.8
	g.hud.flash = 0.6
	Game.play("roar", 0.7)
	Game.play("thunder")
	g.hud.title("LAST STAND", "Its heart is hidden. Break it with your lost power!", 2.6)
	g.hp = minf(g.max_hp(), g.hp + 35)
	g.ambush(g.pos, 1)

func relic(kind: String, d: float) -> void:
	if not alive() or near(g.pos) > 20:
		return
	if heart == 1:
		heart = 2
		crack(12.0)
		return
	if heart == 0 and bare <= 0:
		stun = maxf(stun, 0.8)
	if kind in ["surge", "spear", "chain", "stars", "freeze", "mark"]:
		hit(d * (0.5 if bare > 0 else 1.0))

func next_phase() -> void:
	phase += 1
	bare = 0
	stun = 0
	act = "roar"
	t = 0
	g.shake = 1.6
	g.hud.flash = 0.5
	Game.play("roar", 0.85)
	Game.play("thunder")
	g.shock_at = [position.x, position.z, 0.0]
	g.hud.say(B.clues[phase], 5.0)
	g.spill(position, 6, 1)
	g.hp = minf(g.max_hp(), g.hp + 40)     # a breath between phases
	if g.W0.boss == "sorcerer":
		if phase == 1:
			body.queue_free()
			body = Hero3.new()
			add_child(body)
			body.setup("sandgiant", g.person_mat())
			body.roam = true
			body.scale = Vector3.ONE * 4.6
			tall = 8.2
			B = B.duplicate()
			B.size = 4.6
			hot = body.get_meta("eye")

## The right souvenir at the right moment cracks the armour.
func magic(i: int, kind: String) -> void:
	if not alive() or near(g.pos) > 17:
		return
	if kind in ["root", "stun", "slow"]:
		stun = maxf(stun, 1.0)
	if B.needs[phase] == i:
		crack(8.5 - 0.15 * Lore.ORDER.find(g.id))
	elif B.needs[phase] >= 0 and bare <= 0:
		g.hud.say("It barely noticed. " + B.clues[phase], 3.0)

func crack(time: float) -> void:
	for c in copies:
		g.burst(c.n.position + Vector3(0, 1.5, 0), 20, Color(1.8, 1.4, 0.8), 5)
		c.n.queue_free()
	copies.clear()
	bare = time
	stun = maxf(stun, 1.7)
	act = "wait"
	t = 0
	veil = 0
	Game.play("thunder", 1.2)
	Game.play("pulse", 0.5)
	g.hud.flash = 0.5
	g.shake = 1.2
	g.burst(chest(), 50, Color(B.color) * 2.0, 9)
	g.hud.title("ARMOUR BROKEN", "Now! Hit it with everything!", 1.8)

func look(p: Vector3, k: float) -> void:
	if body:
		body.heading = lerp_angle(body.heading, atan2(-(p.z - position.z), p.x - position.x), k)

func idle(dt: float) -> void:
	if body:
		body.pose("idle" if act != "end" else "down")
		body.position.y = B.get("hover", 0.0)
		body.apply(dt)
	elif head:
		sway(dt)

func think(dt: float) -> void:
	var pace := 0.35 if g.slow_t > 0 else 1.0
	t += dt * pace
	clock += dt
	bare = maxf(0, bare - dt)
	stun = maxf(0, stun - dt)
	warn = maxf(0, warn - dt)
	as_foe.p = position
	var me: Vector3 = g.aim_at()
	run_waves(dt * pace)
	if act == "end":
		return
	if hot and heart == 1:
		hot.albedo_color = Color(3.0, 0.2, 0.2) * (0.6 + 0.4 * sin(clock * 9))
	elif hot:
		hot.albedo_color = Color(3, 0.8, 0.5) if act != "wait" and act != "walk" else (Color(1.2, 1.2, 1.2) if bare > 0 else Color(B.color) * 1.8)
	if body:
		var tint := 1.4 if bare > 0 and fmod(clock, 0.3) < 0.15 else (0.9 if act in ["slam", "charge", "beam"] else 0.6)
		body.mat.set_shader_parameter("aura", tint)
	if B.rig == "kraken":
		sway(dt)
		if stun <= 0:
			choose_and_do(dt, me)
		return
	# the phantom hides in the fog until the lamp finds it
	if B.get("hidden", false):
		body.visible = bare > 0 or act != "walk" or fmod(clock, 3.0) < 0.35
	if stun > 0:
		body.pose("hurt")
		body.speed = 0
		settle(dt)
		return
	# the jaguar: only stone while you look at it
	if B.get("stare", false) and bare <= 0 and act in ["walk", "wait"]:
		var v: Vector3 = (position + Vector3(0, 1, 0) - g.cam.position).normalized()
		var seen: bool = v.dot(-g.cam.global_basis.z) > 0.72
		body.mat.set_shader_parameter("aura", 0.0 if seen else 1.0)
		if seen:
			t = minf(t, 0.6)
			clock += dt
			settle(dt, true)
			if clock > 26:
				clock = 0
				blink_to(me, 7.0)
			return
		clock = 0
	choose_and_do(dt, me)
	settle(dt)

func settle(dt: float, still := false) -> void:
	position = g.keep_in(position)
	var y: float = g.top(position + Vector3(0, 2.0, 0))
	position.y = lerpf(position.y, y, minf(1, dt * 8))
	body.position.y = B.get("hover", 0.0) * (1.0 + 0.25 * sin(clock * 2)) if act != "end" else 0.0
	if not still:
		body.apply(dt, 12.0)

func choose_and_do(dt: float, me: Vector3) -> void:
	var d := Vector2(me.x - position.x, me.z - position.z).length()
	var mad: float = [1.0, 0.85, 0.72][phase] * (1.0 - 0.017 * Lore.ORDER.find(g.id)) * (0.86 if heart > 0 else 1.0)
	match act:
		"wait":
			if body:
				body.pose("guard" if B.rig == "hero" else "idle")
				look(me, 0.08)
				body.speed = 0
			if t > 0.4 * mad:
				act = "walk"
				t = 0
		"walk":
			if B.rig == "kraken":
				if t > 0.6 * mad:
					pick(me)
				return
			look(me, 0.12)
			var close: float = 2.0 + B.size * 0.62
			if d > close:
				var v := (me - position)
				v.y = 0
				var sp: float = B.speed * (1.0 + 0.12 * phase)
				position += v.normalized() * sp * dt * (0.35 if g.slow_t > 0 else 1.0)
				body.speed = sp
				body.phase += dt * sp / (0.38 * B.size)
				body.stride(0.5)
			else:
				body.speed = 0
				body.pose("guard" if B.rig == "hero" else "idle")
			if t > 1.0 * mad or d < close and t > 0.35 * mad:
				pick(me)
		"roar":
			if body:
				body.pose("win" if B.rig == "hero" else "hit")
			if t > 1.8:
				act = "walk"
				t = 0
		_:
			perform(dt, me, mad)

func pick(me: Vector3) -> void:
	var l: Array = B.atks[phase]
	act = l[turn % l.size()]
	turn += 1
	if randf() < 0.25:
		turn += 1
	t = 0
	did = false
	goal = me
	var d := Vector2(me.x - position.x, me.z - position.z).length()
	if act == "sweep" and d > 3.0 + B.size:
		act = "charge" if B.rig != "kraken" else "slam"
	if act == "summon" and count_near() >= 4:
		act = "slam"

func count_near() -> int:
	var k := 0
	for f in g.foes:
		if not f.dead and f.extra:
			k += 1
	return k

func done() -> void:
	act = "wait"
	t = 0

func perform(dt: float, me: Vector3, mad: float) -> void:
	var dmg: float = B.dmg
	var col := Color(B.color)
	match act:
		"slam":
			if not did:
				did = true
				goal = me + Vector3(g.vel.x, 0, g.vel.z) * 0.25
				var T := 1.0 * mad
				if B.rig == "kraken":
					strike_arm(goal, T)
					if phase > 0:
						strike_arm(goal + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6)), T + 0.3)
					g.ring(goal, 3.4, T, dmg, "slam")
				else:
					g.ring(goal, 3.2 + phase * 0.5, T, dmg, "slam")
			if body:
				look(goal, 0.15)
				body.pose("a2w" if t < 0.85 * mad else "a2")
				if t > 0.5 * mad and t < mad and B.rig == "beast":
					position = position.lerp(goal, dt * 5)
			if t > (1.0 * mad + (0.5 if B.rig != "kraken" else 1.5)):
				done()
		"sweep":
			if not did:
				did = true
				Game.play("roar", 1.3)
				var r = 3.4 + B.size * 1.1
				g.ring(position, r, 0.95 * mad, dmg, "slam", Vector3.ZERO, 0.0, Color("ff7a2a"))
			body.pose("a1w" if t < 0.85 * mad else "a1")
			if t > 1.5 * mad:
				done()
		"charge":
			if t < 0.85 * mad:
				if not did:
					did = true
					var v := me - position
					v.y = 0
					goal = v.normalized()
					var L := minf(v.length() + 7.0, g.W0.arena[2] * 1.7)
					g.ring(position, 1.2 + B.size * 0.3, 0.85 * mad, 0.0, "line", goal, L)
					Game.play("roar", 1.1)
				body.pose("a3w")
				body.heading = atan2(-goal.z, goal.x)
			elif t < 0.85 * mad + 0.75:
				body.pose("a1" if B.rig == "beast" else "a3")
				var np: Vector3 = position + goal * dt * 21.0
				position = g.keep_in(np)
				g.shake = maxf(g.shake, 0.2)
				if near(g.pos) < 0.7 and absf(g.pos.y - position.y) < 2.5 and g.safe <= 0:
					if not g.guarded(position, 34):
						g.hurt(dmg * 1.1, position)
			else:
				done()
		"volley":
			if body:
				look(me, 0.12)
				body.pose("a2w" if t < 0.6 * mad else "a2")
			var n := 3 + phase * 2
			if t > 0.65 * mad and not did:
				did = true
				var from := chest()
				var v: Vector3 = (g.pos + Vector3(0, 0.9, 0) - from)
				for i in n:
					g.shoot(from, v.normalized().rotated(Vector3.UP, (i - (n - 1) / 2.0) * 0.2) * (10.0 + phase * 1.5), dmg * 0.7, B.color, 0.32)
			if t > 1.35 * mad:
				done()
		"rain":
			if body:
				look(me, 0.06)
				body.pose("win" if B.rig == "hero" else "idle")
			var gap := 0.26 * mad
			if fmod(t, gap) < dt and t < 2.1:
				var a := randf() * TAU
				var r := randf() * 7.0
				var p: Vector3 = g.pos + Vector3(cos(a) * r, 0, sin(a) * r) if randf() < 0.7 else g.pos + Vector3(g.vel.x, 0, g.vel.z) * 0.5
				g.ring(p, 1.8, 1.0, dmg * 0.75, "slam", Vector3.ZERO, 0.0, col)
				if B.rig == "kraken" and randf() < 0.3:
					strike_arm(p, 1.0)
			if t > 2.9:
				done()
		"wave":
			if body:
				body.pose("a2w" if t < 0.8 * mad else "a2")
			if t > 0.85 * mad and not did:
				did = true
				start_wave(position if B.rig != "kraken" else head.global_position, col)
				if phase == 2:
					var again := func():
						if is_instance_valid(self) and act != "end":
							start_wave(position if B.rig != "kraken" else head.global_position, col)
					g.get_tree().create_timer(1.0).timeout.connect(again)
			if t > 1.9 * mad:
				done()
		"beam":
			if not did:
				did = true
				var from := position if B.rig != "kraken" else head.global_position
				var v: Vector3 = me - from
				v.y = 0
				goal = v.normalized()
				for k in (1 if phase < 2 else 3):
					var a: float = [0.0, 0.42, -0.42][k]
					g.ring(from, 1.25, 1.05 * mad, dmg, "line", goal.rotated(Vector3.UP, a), g.W0.arena[2] * 1.9, col)
			if body:
				body.heading = atan2(-goal.z, goal.x)
				body.pose("a1w" if t < 1.0 * mad else "a1")
			if t > 1.7 * mad:
				done()
		"train":      # a ghost train crosses the arena
			if not did:
				did = true
				Game.play("rumble", 1.2)
				for k in 1 + phase:
					var a := randf() * PI
					var dir := Vector3(cos(a), 0, sin(a))
					var side := dir.cross(Vector3.UP) * ((k - phase * 0.5) * 6.0)
					var c: Vector3 = (g.pos if k == 0 else home) + side - dir * 24.0
					g.ring(c, 1.8, 1.4 * mad + k * 0.35, dmg * 1.2, "line", dir, 48.0, Color("8fe0ff"))
					run_train(c, dir, 1.4 * mad + k * 0.35)
			if body:
				look(me, 0.05)
				body.pose("win")
			if t > 2.6:
				done()
		"blink":
			if not did:
				did = true
				g.burst(chest(), 26, col * 1.8, 6)
				Game.play("magic", 0.7)
				blink_to(me, 3.0 + B.size * 0.4)
			body.pose("a1w")
			look(me, 0.3)
			if t > 0.45 * mad:
				act = "sweep"
				t = 0.0
				did = false
		"summon":
			if body:
				body.pose("win" if B.rig == "hero" else "idle")
			if not did and t > 0.6:
				did = true
				Game.play("roar", 0.8)
				g.ambush(g.pos, 2 + int(phase == 2))
			if t > 1.6:
				done()
		_:
			done()

func blink_to(me: Vector3, r: float) -> void:
	var a := randf() * TAU
	position = g.keep_in(me + Vector3(cos(a), 0, sin(a)) * r)
	position.y = g.top(position + Vector3(0, 2, 0))
	g.burst(chest(), 26, Color(B.color) * 1.8, 6)

func start_wave(p: Vector3, c: Color) -> void:
	var m := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.93
	tm.outer_radius = 1.0
	tm.rings = 48
	tm.ring_segments = 6
	m.mesh = tm
	var q := StandardMaterial3D.new()
	q.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	q.albedo_color = c * 1.8
	m.material_override = q
	m.position = Vector3(p.x, g.top(Vector3(g.pos.x, g.pos.y + 1, g.pos.z)) + 0.25, p.z)
	g.add_child(m)
	waves.append([m, 1.0, false])
	Game.play("pulse", 0.6)

func run_waves(dt: float) -> void:
	for i in range(waves.size() - 1, -1, -1):
		var w: Array = waves[i]
		w[1] += dt * 11.0
		w[0].scale = Vector3(w[1], 2.0, w[1])
		var d := Vector2(g.pos.x - w[0].position.x, g.pos.z - w[0].position.z).length()
		if not w[2] and absf(d - w[1]) < 0.55 and g.on_ground and g.safe <= 0:
			w[2] = true
			if g.shield > 0:
				Game.play("pulse", 1.4)
			else:
				g.hurt(B.dmg * 0.8, w[0].position)
		if w[1] > g.W0.arena[2] * 1.6:
			w[0].queue_free()
			waves.remove_at(i)

func run_train(from: Vector3, dir: Vector3, wait: float) -> void:
	var m := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(9, 2.8, 2.4)
	m.mesh = bm
	var q := StandardMaterial3D.new()
	q.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	q.albedo_color = Color(0.5, 1.3, 1.9, 0.42)
	q.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	q.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.material_override = q
	m.position = Vector3(from.x, home.y + 1.7, from.z) - dir * 10
	m.rotation.y = atan2(-dir.z, dir.x)
	m.hide()
	g.add_child(m)
	var tw: Tween = g.create_tween()
	tw.tween_interval(maxf(0.05, wait - 0.35))
	tw.tween_callback(m.show)
	tw.tween_callback(func(): Game.play("rumble", 1.6))
	tw.tween_property(m, "position", m.position + dir * 70, 0.9)
	tw.tween_callback(m.queue_free)

# ------------------------------------------------------------ the kraken: a head at the water's edge and eight arms

func skin(c: String) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(c)
	m.roughness = 0.55
	m.rim_enabled = true
	m.rim = 0.8
	m.rim_tint = 0.4
	return m

func ball(to: Node3D, p: Vector3, r: Vector3, m: Material) -> MeshInstance3D:
	var i := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.5
	s.height = 1.0
	s.radial_segments = 20
	s.rings = 10
	i.mesh = s
	i.scale = r * 2
	i.position = p
	i.material_override = m
	to.add_child(i)
	return i

func make_kraken() -> void:
	tall = 6.0
	head = Node3D.new()
	add_child(head)
	head.scale = Vector3.ONE * 1.55
	var a := skin("5a2f8a")
	var b := skin("7a4ab4")
	var dark := skin("341a58")
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color(0.4, 2.3, 2.1)
	hot = glow
	ball(head, Vector3(-1.2, 4.4, 0), Vector3(3.4, 4.6, 3.2), a)
	ball(head, Vector3(-2.6, 7.6, 0), Vector3(2.6, 3.2, 2.5), b)
	ball(head, Vector3(1.0, 1.8, 0), Vector3(3.0, 2.2, 3.4), a)
	ball(head, Vector3(2.9, 0.9, 0), Vector3(1.1, 0.9, 1.5), dark)
	for s in [-1.0, 1.0]:
		ball(head, Vector3(1.5, 3.7, 1.9 * s), Vector3(1.0, 1.1, 0.9), dark)
		ball(head, Vector3(2.1, 3.7, 2.05 * s), Vector3(0.62, 0.75, 0.62), glow)
		ball(head, Vector3(2.62, 3.75, 2.15 * s), Vector3(0.16, 0.6, 0.16), skin("10081c"))
		var br := ball(head, Vector3(1.7, 4.9, 1.8 * s), Vector3(1.3, 0.3, 0.8), dark)
		br.rotation = Vector3(0.35 * s, 0, -0.35)
		for k in 4:
			var h := MeshInstance3D.new()
			var c := CylinderMesh.new()
			c.top_radius = 0.02
			c.bottom_radius = 0.42 - k * 0.06
			c.height = 2.6 - k * 0.4
			h.mesh = c
			h.material_override = skin("d8c8a8")
			h.position = Vector3(-1.0 - k * 1.1, 7.2 + k * 0.7, (2.4 - k * 0.3) * s)
			h.rotation = Vector3(0.75 * s, 0, 0.4)
			head.add_child(h)
	var r := RandomNumberGenerator.new()
	r.seed = 4
	for i in 26:
		var v := Vector3(r.randfn(), r.randfn(), r.randfn()).normalized()
		ball(head, Vector3(-1.6, 5.4, 0) + v * Vector3(3.1, 4.6, 3.0), Vector3.ONE * r.randf_range(0.12, 0.3), glow)
	for i in 8:
		var arm := {"root": Vector3.ZERO, "hit": Vector3.ZERO, "t": 0.0, "T": 1.0, "down": 0.0, "live": false, "seg": [], "side": i, "wob": r.randf() * 9}
		for k in 13:
			var u := k / 12.0
			var m := ball(self, Vector3.ZERO, Vector3.ONE * lerpf(1.35, 0.28, u), b if k % 2 else a)
			m.top_level = true
			if k % 2 == 0:
				var su := ball(m, Vector3(0, -0.42, 0), Vector3(0.24, 0.12, 0.24), glow)
				su.position = Vector3(0, -0.44, 0)
			arm.seg.append(m)
		arms.append(arm)

func surface(ang: float) -> void:
	var R: float = g.W0.arena[2] + 3.0
	position = home + Vector3(cos(ang), 0, sin(ang)) * R
	position.y = minf(g.hgt(position.x, position.z), home.y) - 1.6
	rotation.y = atan2(-(home.z - position.z), home.x - position.x)
	for a in arms:
		var k: float = (a.side - 3.5) * 0.16
		var o = home + Vector3(cos(ang + k), 0, sin(ang + k)) * (R + 0.5 + (a.side % 2) * 1.5)
		o.y = minf(g.hgt(o.x, o.z), home.y) - 1.0
		a.root = o
		a.live = false
		a.down = 0

func strike_arm(p: Vector3, T: float) -> void:
	for i in arms.size():
		var a: Dictionary = arms[(turn + i) % arms.size()]
		if not a.live:
			a.live = true
			a.hit = p
			a.t = 0.0
			a.T = T
			return

func sway(dt: float) -> void:
	sunk = move_toward(sunk, 0.0, dt * 0.8)
	head.position.y = sin(clock * 1.4) * 0.25 - sunk * 9.0 - (1.0 if stun > 0 else 0.0)
	head.rotation.z = sin(clock * 0.9) * 0.05 - (0.25 if stun > 0 else 0.0)
	# every so often it dives and comes up somewhere else
	if alive() and stun <= 0 and bare <= 0 and act == "walk" and turn % 5 == 4 and g.boss_on:
		turn += 1
		sunk = 1.0
		surface(atan2(position.z - home.z, position.x - home.x) + randf_range(0.8, 2.2))
	for a in arms:
		var tip: Vector3
		var lift := 5.5
		if a.live:
			a.t += dt
			var u: float = clampf(a.t / a.T, 0, 1)
			var up: Vector3 = a.root.lerp(a.hit, 0.5) + Vector3(0, 9, 0)
			tip = up if u < 0.8 else up.lerp(a.hit, (u - 0.8) / 0.2)
			lift = lerpf(6.0, 1.2, smoothstep(0.8, 1.0, u))
			a.down = 1.0 if a.t > a.T and a.t < a.T + 1.9 else 0.0
			if a.t > a.T + 2.0:
				a.live = false
				a.down = 0.0
		else:
			var w: float = clock * 0.9 + a.wob
			tip = a.root + (home - a.root).normalized() * (2.0 + sin(w)) + Vector3(sin(w * 1.3) * 1.6, 5.5 + sin(w * 0.8) * 1.4 - sunk * 9, cos(w) * 1.6)
		var old: Vector3 = a.get("tip", tip)
		a.tip = old.lerp(tip, minf(1, dt * (22 if a.live and a.t > a.T * 0.8 else 5)))
		var c: Vector3 = a.root.lerp(a.tip, 0.4) + Vector3(0, lift, 0)
		var n: int = a.seg.size()
		for k in n:
			var u := k / float(n - 1)
			var p: Vector3 = (a.root * (1 - u) * (1 - u) + c * 2 * u * (1 - u) + a.tip * u * u)
			p.y += sin(clock * 3 + k * 0.6 + a.wob) * 0.16 * u
			a.seg[k].global_position = p

# ------------------------------------------------------------ Baghdad: nine false sorcerers made of sand

func split() -> void:
	for i in 9:
		var c: Node3D = Hero3.new()
		g.add_child(c)
		c.setup("sorcerer", g.person_mat())
		c.roam = true
		c.scale = Vector3.ONE * B.size
		var a := i * TAU / 9
		c.position = home + Vector3(cos(a), 0, sin(a)) * 13.0
		c.position.y = g.top(c.position + Vector3(0, 2, 0)) + 0.4
		c.heading = PI - a + PI
		c.rotation.y = atan2(-(home.z - c.position.z), home.x - c.position.x)
		c.heading = c.rotation.y
		copies.append({"n": c})

# ------------------------------------------------------------ the end

func finish() -> void:
	hp = 0
	act = "end"
	bare = 0
	g.hud.boss = 0
	Game.play("roar", 0.6)
	Game.play("thunder")
	g.shake = 2.2
	g.freeze_t = 0.35
	g.hud.flash = 0.8
	for w in waves:
		w[0].queue_free()
	waves.clear()
	for m in g.marks:
		m.t = -1.0
		m.n.hide()
	for s in g.shots:
		s.n.queue_free()
	g.shots.clear()
	g.spill(g.pos + Vector3(0, 1, 0), 24, 3)
	fall()

func fall() -> void:
	g.busy = true
	var a := 0.0
	while a < (0.3 if g.quiet else 2.6):
		var dt: float = g.get_process_delta_time()
		a += dt
		if fmod(a, 0.18) < dt:
			g.burst(chest() + Vector3(randf_range(-2, 2), randf_range(-1, 2), randf_range(-2, 2)), 14, Color(B.color) * 2.0, 7)
			Game.play("pulse", 0.6 + a * 0.3)
		if body:
			body.pose("down")
			body.spin = 1.4 * smoothstep(0.4, 1.6, a)
			body.apply(dt)
			body.scale = Vector3.ONE * B.size * (1 - 0.6 * smoothstep(1.4, 2.6, a))
		else:
			sunk = minf(1.4, sunk + dt)
			head.position.y = -sunk * 9
		await get_tree().process_frame
	if body:
		body.hide()
	g.boss_beaten()

func leave() -> void:
	for w in waves:
		w[0].queue_free()
	waves.clear()
	for c in copies:
		c.n.queue_free()
	copies.clear()
