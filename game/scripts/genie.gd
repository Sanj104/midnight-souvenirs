extends Node3D
## The genie of the lamp: he comes out in a cloud of smoke and grants three wishes. He can help, but he can never win the fight for you.
const Hero3 := preload("res://scripts/hero3d.gd")
const Lore := preload("res://scripts/lore.gd")
const WORDS := {"heal": ["heal", "health", "life", "alive", "hurt", "better", "food", "snack", "eat", "hungry"], "strong": ["strong", "power", "fight", "fast", "magic", "energy", "shield", "protect", "armour", "armor", "safe"],
	"stop": ["stop", "freeze", "sleep", "still", "monsters", "away", "help me"], "secret": ["secret", "where", "find", "show", "hidden", "clue", "tell", "way", "map", "treasure"], "kill": ["kill", "defeat", "destroy", "beat", "win", "boss", "sorcerer", "die", "end him"]}
var g
var body: Node3D
var tail: MeshInstance3D
var out := false
var t := 0.0
var spot := Vector3.ZERO

func left() -> int:
	return int(g.P.get("wishes", 3))

func ready_() -> bool:
	return g.id == "baghdad" and g.have("lamp")

## He rises out of the lamp in front of you.
func appear() -> void:
	var fw := Vector3(cos(g.hero.heading), 0, -sin(g.hero.heading))
	spot = g.push(g.pos + fw * 2.3, 0.6)
	if g.room == "delve" and not g.delve.clear(g.pos, spot):
		spot = g.pos + fw * 0.9
	spot.y = g.top(spot + Vector3(0, 0.6, 0))
	if not body:
		body = Hero3.new()
		g.add_child(body)
		body.setup("genie", g.person_mat())
		body.roam = true
		body.scale = Vector3.ONE * 1.35
		tail = MeshInstance3D.new()
		var m := CylinderMesh.new()
		m.top_radius = 0.42
		m.bottom_radius = 0.02
		m.height = 1.7
		m.radial_segments = 20
		m.rings = 14
		m.cap_top = false
		m.cap_bottom = false
		tail.mesh = m
		var q := ShaderMaterial.new()
		q.shader = g.shader("shader_type spatial;\nrender_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;\nuniform sampler2D waves:repeat_enable, filter_linear_mipmap;\nvoid vertex(){ float k=UV.y*2.; VERTEX.x+=sin(TIME*3.+VERTEX.y*3.5)*.26*k*(1.-k*.5); VERTEX.z+=cos(TIME*2.4+VERTEX.y*3.)*.22*k*(1.-k*.5); }\nvoid fragment(){ float n=texture(waves,vec2(UV.x*2.+UV.y,UV.y*1.4+TIME*.35)).r; float e=smoothstep(.0,.55,abs(dot(NORMAL,VIEW))); ALBEDO=mix(vec3(.30,.14,.62),vec3(.95,.70,1.),smoothstep(.45,.75,n)); ALPHA=(.55+.45*n)*mix(.35,1.,e)*smoothstep(1.,.80,UV.y*2.); }")
		q.set_shader_parameter("waves", g.tex("waves"))
		tail.material_override = q
		g.add_child(tail)
	out = true
	t = 0.0
	body.show()
	tail.show()
	for i in 4:
		g.burst(spot + Vector3(0, 0.3 + i * 0.5, 0), 14, Color(1.3, 0.8, 2.2), 3)
	Game.play("magic", 0.55)
	Game.play("chime", 0.7)
	g.shake = 0.5

func vanish() -> void:
	if not out:
		return
	out = false
	g.burst(spot + Vector3(0, 1.4, 0), 40, Color(1.3, 0.8, 2.2), 4)
	Game.play("magic", 0.9)
	body.hide()
	tail.hide()

func _process(dt: float) -> void:
	if not out:
		return
	t += dt
	var up := smoothstep(0.0, 0.8, t)
	var y := 0.75 + 0.10 * sin(t * 2.2)
	body.position = spot + Vector3(0, y * up, 0)
	body.scale = Vector3.ONE * 1.35 * maxf(0.05, up)
	body.heading = atan2(-(g.pos.z - spot.z), g.pos.x - spot.x)
	body.rotation.y = body.heading
	body.pose("win" if t < 1.6 else "idle")
	body.apply(dt)
	tail.position = spot + Vector3(0, 0.78 + y * 0.55, 0)
	tail.scale = Vector3.ONE * maxf(0.05, up)

## The first meeting, right after you find the lamp.
func meet() -> void:
	g.busy = true
	appear()
	await g.speak("The genie", "Aaah! Two thousand years, and my back still hurts. Who rubbed the lamp?")
	await g.speak("The genie", "You passed all the traps and picked the plain old lamp. Clever! I give you three wishes.")
	await g.speak("The genie", "One rule. The Sand Sorcerer was my master once, so I cannot defeat him. I can help you. He is your fight.")
	vanish()
	g.busy = false
	g.hud.say("%s to call the genie. You have 3 wishes in Baghdad." % ("Tap the lamp" if g.hud.touch else "Press G"), 6.0)

func call_him() -> void:
	if g.busy or g.hud.asking or g.leaving:
		return
	if left() <= 0:
		g.hud.say("The lamp is quiet. You have used all three wishes.", 2.4)
		return
	if out:
		return
	g.busy = true
	g.hud.hint = ""
	appear()
	var hello: String = ["", "One last wish. Make it a good one!", "Two wishes left. I am listening.", "You called? Three wishes, all yours!"][left()]
	await g.speak("The genie", hello)
	while true:
		var a: int = await g.hud.choose("Wishes left: %d. What do you wish for?" % left(), ["Heal me and give me snacks", "Make me strong", "Stop all the monsters", "Tell me a secret", "Defeat the Sand Sorcerer for me!", "Say my own wish", "Nothing now"], "The genie")
		var w: String = ["heal", "strong", "stop", "secret", "kill", "own", "none"][a]
		if w == "own":
			var said: String = await g.hud.write("Say your wish out loud.", "Genie, I wish...")
			w = hear(said)
			if w == "":
				await g.speak("The genie", joke(said))
				continue
		if w == "kill":
			Game.play("hurt", 1.3)
			await g.speak("The genie", "That I cannot do! He was my master once. Not even magic lets me touch him. You must defeat him yourself.")
			continue
		if w == "none":
			break
		await grant(w)
		break
	vanish()
	g.busy = false
	g.keys["mouse"] = true
	g.remember()

func hear(said: String) -> String:
	var low := said.to_lower()
	for k in ["kill", "stop", "heal", "secret", "strong"]:
		for w in WORDS[k]:
			if w in low:
				return k
	return ""

## A silly wish costs nothing.
func joke(said: String) -> String:
	var low := said.to_lower().strip_edges()
	for k in Lore.GENIE:
		if k != "" and k in low:
			return Lore.GENIE[k]
	return Lore.GENIE[""] if low == "" else "Hmm. That wish is too strange even for me. Try another one. It costs you nothing."

func grant(w: String) -> void:
	g.P.wishes = left() - 1
	Game.play("win")
	g.burst(g.pos + Vector3(0, 1.2, 0), 50, Color(2.0, 1.5, 0.7), 6)
	g.hud.flash = 0.5
	match w:
		"heal":
			g.hp = g.max_hp()
			g.snacks = maxi(g.snacks, 5)
			g.food = 100.0
			g.venom_t = 0
			g.chill_t = 0
			await g.speak("The genie", "All better! And here, snacks. An adventurer should never fight hungry.")
		"strong":
			g.fury_t = 30.0
			g.shield = 8.0
			g.energy = 100
			g.stamina = 100
			g.relic_cool = 0
			for i in 3:
				g.cools[i] = 0.0
			await g.speak("The genie", "Thirty seconds of the strength of ten camels! Quick, use it!")
		"stop":
			for f in g.foes:
				if not f.dead and f.n and f.p.distance_to(g.pos) < 40:
					f.shell = 0
					f.stun = 14.0
					f.mode = "chase"
			g.slow_t = 10.0
			if g.boss_on and g.boss:
				g.boss.stun = maxf(g.boss.stun, 4.0)
				await g.speak("The genie", "Everybody freeze! My old master too, but only for a moment. He is strong.")
			else:
				await g.speak("The genie", "Everybody freeze! Fourteen seconds. Count them.")
		"secret":
			await g.speak("The genie", secret())

## Something useful for exactly where you are now.
func secret() -> String:
	if g.boss_on and g.boss:
		if g.boss.heart == 1:
			return "He hides his heart now. Only the lost power from the palace can reach it!"
		return ["Nine of him are made of sand. The sparks that live in my lamp always fly to the real one.", "Sand cannot hold what moves too fast. Ride straight through him with the carpet!", "The violet stone swallows shadows, and he is made of them. Lock him in!"][g.boss.phase]
	if not g.delve.has("relic"):
		return "Deep in the palace sleeps a lost power. Without it, nobody can break the sorcerer's heart."
	for q in g.lodes:
		if q.n:
			return "A shining stone sleeps %s, %s." % [q.words, g.side_of(q.p)]
	if not g.have("secret"):
		return "The best blade in the city is not in a shop. Look for %s." % g.W0.secret.hint
	for f in g.finds:
		if not g.have(f.id):
			return "You still miss something: %s. It is %s." % [f.name, g.side_of(f.p)]
	return "You have found everything there is! So here is my secret: the sorcerer is afraid of children who do not give up."
