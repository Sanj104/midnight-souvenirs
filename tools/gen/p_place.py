import re
p='/home/claude/gen/place_new.gd'; s=open(p).read()
def r(a,b,c=1):
    global s
    assert a in s,a[:80]; s=s.replace(a,b,c)
def cut(name):
    global s
    m=re.search(r'(?ms)^func '+name+r'\(.*?(?=^func |^var |^## |^# ---|\Z)',s); assert m,name; s=s[:m.start()]+s[m.end():]
r('var trail: MultiMeshInstance3D\nvar trail_t := 0.0\n','')
m=re.search(r'(?m)^## Little lights that float.*\n',s); s=s.replace(m.group(0),''); cut('guide_trail'); m=re.search(r'(?m)^## The nearest helpful thing first.*\n',s); s=s.replace(m.group(0),''); cut('markers'); r('	guide_trail(dt)\n','')
# trail creation lines
s=re.sub(r'(?m)^\ttrail(\.| = ).*\n','',s)
# ---- saved spot
r('func _ready() -> void:\n	id = Game.data.place\n	P = Game.place_data(id)\n','''var N := {}                    # the exact moment you left, restored when you come back
var taken := []                # coins already picked up in this visit
var awake := false             # everything is restored, so saving is safe
var save_t := 0.0
var paint_t := 0.0
var lit_end := -1.0
var lit_room := ""
var lamp_t := 0
var level := 0                 # picture quality: 0 best .. 3 fastest
var slow_n := 0
var fps_t := -4.0
var crowd_near: ShaderMaterial
var crowd_far: ShaderMaterial
var pausing := false
var lead_on := {}

func _ready() -> void:
	id = Game.data.place
	P = Game.place_data(id)
	N = P.get("now", {})
	Game.data.where = "place"
	taken = N.get("coins", [])
''')
r('	if P.stage > 0:\n		wake_night()\n	paint_time()\n','''	if P.stage > 0:
		wake_night()
	restore()
	set_quality()
	paint_time()
''')
r('func have(i: String) -> bool:','''## Writes down the exact moment: where you stand, what you carry, what is half done.
func remember() -> void:
	if leaving or not awake:
		return
	var at := checkpoint if boss_on or hp <= 0 else pos
	N = {"x": at.x, "y": at.y, "z": at.z, "yaw": cam_yaw, "pitch": cam_pitch, "head": hero.heading, "hp": hp if hp > 0 and not boss_on else max_hp(), "en": energy, "clock": day_clock, "snacks": snacks, "weapon": weapon, "coins": taken, "room": room != "" and not boss_on, "here": coins_here, "falls": fallen, "stage": P.stage}
	if room != "":
		N.door = [room_from.x, room_from.z]
	if not errand.is_empty():
		N.errand = {"id": errand.q.f.id, "got": range(errand.things.size()).filter(func(i): return not errand.things[i].visible)}
	if not escort.is_empty() and escort.q.n:
		N.escort = {"id": escort.q.f.id, "at": [escort.q.n.position.x, escort.q.n.position.z]}
	if is_night:
		N.dead = range(W0.foes.size()).filter(func(i): return foes[i].dead)
		N.bits = []
		for q in trials:
			N.bits.append(range(q.bits.size()).filter(func(i): return q.kind != "order" and q.bits[i].lit))
		N.rounds = trials.map(func(q): return q.get("round", 0))
	P.now = N
	Game.data.place = id
	Game.save_game()

func restore() -> void:
	if N.is_empty():
		return
	day_clock = float(N.clock)
	coins_here = int(N.here)
	fallen = int(N.falls)
	if not is_night:
		tod_goal = minf(0.50, day_clock / 900.0 * 0.50)
		tod = tod_goal
	if int(N.stage) == P.stage:
		pos = Vector3(N.x, N.y, N.z)
		if N.room:
			pos = Vector3(N.door[0], 0, N.door[1])
			pos.y = top(Vector3(pos.x, hgt(pos.x, pos.z) + 1, pos.z))
		cam_yaw = float(N.yaw)
		cam_pitch = float(N.pitch)
		hero.heading = float(N.head)
		hero.rotation.y = hero.heading
		hp = clampf(float(N.hp), 1.0, max_hp())
		energy = float(N.en)
		snacks = int(N.snacks)
		if N.weapon in weapons_here():
			wield(N.weapon)
	checkpoint = Vector3(pos)
	for q in guides:
		if N.has("errand") and N.errand.id == q.f.id and not have(q.f.id) and not is_night:
			begin_errand(q, N.errand.got)
		if N.has("escort") and N.escort.id == q.f.id and not have(q.f.id) and not is_night:
			var a: Array = N.escort.at
			q.p = Vector3(a[0], top(Vector3(a[0], hgt(a[0], a[1]) + 1, a[1])), a[1])
			lead_on = q
	if is_night and N.has("bits"):
		for i in trials.size():
			var q: Dictionary = trials[i]
			if q.done or i >= N.bits.size():
				continue
			q.round = int(N.rounds[i])
			for j in N.bits[i]:
				if q.kind == "fires":
					light_fire(q.bits[int(j)])
				q.bits[int(j)].lit = true
				q.got += 1
		for i in N.dead:
			foes[int(i)].dead = true
			foes[int(i)].t = 9.0
	grass_at = Vector3.INF
	orbit(1.0, true)

func _notification(what: int) -> void:
	if what in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_GO_BACK_REQUEST]:
		remember()

# ------------------------------------------------------------ picture quality

func set_quality() -> void:
	level = int(Game.data.pic) if int(Game.data.pic) >= 0 else int(Game.data.pic_auto)
	var vp := get_viewport()
	vp.scaling_3d_scale = [1.0, 0.85, 0.7, 0.55][level]
	vp.msaa_3d = Viewport.MSAA_2X if level < 2 else Viewport.MSAA_DISABLED
	sun.shadow_enabled = level < 3
	grass_at = Vector3.INF
	paint_t = 0

func _exit_tree() -> void:
	get_viewport().scaling_3d_scale = 1.0

## In Auto the game watches its own speed and lightens the picture until it runs smoothly.
func watch_speed(raw: float) -> void:
	fps_t += raw
	if fps_t < 1.0:
		return
	fps_t = 0.0
	var f := Engine.get_frames_per_second()
	if int(Game.data.pic) >= 0 or level >= 3 or f < 4 or busy or not get_window().has_focus():
		slow_n = 0
		return
	slow_n = slow_n + 1 if f < 50 else 0
	if slow_n >= 3:
		slow_n = 0
		fps_t = -2.0
		Game.data.pic_auto = level + 1
		set_quality()

# ------------------------------------------------------------ pause and diary

func pause() -> void:
	if pausing or leaving or hud.asking:
		return
	pausing = true
	remember()
	hud.big_map = false
	while pausing:
		var m := int(Game.data.pic)
		var a: int = await hud.choose("Your journey is saved at this exact spot.", ["Keep playing", "Open my diary", "Picture: %s" % (["Automatic", "Best", "Good", "Light", "Fastest"][m + 1]), "World map", "Save and go to the title page"], "Paused")
		if a == 0:
			pausing = false
		elif a == 1:
			await open_diary()
		elif a == 2:
			Game.data.pic = m + 1 if m < 3 else -1
			set_quality()
			Game.save_game()
		else:
			remember()
			pausing = false
			leaving = true
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			Game.data.where = "map" if a == 3 else "place"
			Game.save_game()
			Game.go("map" if a == 3 else "menu")
	keys["mouse"] = true

func side_of(p: Vector3) -> String:
	if Vector2(p.x, p.z).length() < 75:
		return "in the middle of the land"
	return "in the " + way(Vector2(p.x, p.z))

func way(v: Vector2) -> String:
	return ["east", "south-east", "south", "south-west", "west", "north-west", "north", "north-east"][posmod(int(round(v.angle() / (PI / 4))), 8)]

func from_here(p: Vector3) -> String:
	var v := Vector2(p.x - pos.x, p.z - pos.z)
	if v.length() < 25:
		return "right around here"
	return "%s of here, %s" % [way(v), "a short walk" if v.length() < 90 else ("a good walk" if v.length() < 200 else "quite a long way")]

## What a passer-by can tell you: who knows something, in words.
func gossip() -> String:
	var l := open_guides()
	l.sort_custom(func(a, b): return a.p.distance_to(pos) < b.p.distance_to(pos))
	if l.size() > 0:
		var q: Dictionary = l[0 if l.size() == 1 or randf() < 0.65 else 1]
		if q.g.type == "stone":
			return "There is an old carved stone %s. They say it remembers things." % from_here(q.p)
		return "Looking for something special? Ask %s, %s." % [q.g.who, from_here(q.p)]
	if not P.secret:
		return "Have you heard the story about %s? I never dared to go in." % W0.secret.hint
	return ["What a lovely day for a walk!", "Sleep well tonight. The nights are strange here.", "You have seen more of this place than I have!"].pick_random()

func open_diary() -> void:
	var rows := []
	if not is_night:
		if not errand.is_empty():
			rows.append({"pic": hud.icon("i_mapbit"), "head": "Helping %s" % errand.g.who, "text": "Find the %s. You have %d of %d. They cannot be far from %s." % [errand.g.label, errand.got, errand.things.size(), errand.g.who], "done": false, "known": true})
		for f in finds:
			var g: Dictionary = f.guide
			var got := have(f.id)
			var kind := "souvenir" if f.slot < 3 else ("treasure" if f.id == "treasure" else "weapon")
			var clue: String = g.get("text", g.get("done", "")) if g.type in ["stone", "talk"] else g.get("done", "")
			rows.append({"pic": hud.icon("i_gem" if f.id == "treasure" else item_name(f.id)), "head": f.name if got or f.told else "A hidden %s" % kind, "text": f.text if got else (("%s: %s" % [g.who if g.has("who") else "The old stone", clue]) if f.told else "Nobody has told you about this one yet. Talk to people and look for old stones."), "done": got, "known": f.told})
	else:
		for q in trials:
			var text: String = q.get("text", "A guardian stands beside it. Defeat it, then break the seal.")
			if q.kind in ["fires", "collect"] and not q.done:
				var l := []
				for b in q.bits:
					if not b.lit and not side_of(b.p) in l:
						l.append(side_of(b.p))
				text += " %d of %d done. Look %s." % [q.got, q.bits.size(), ", ".join(PackedStringArray(l))] if l.size() > 0 else " You have them all. Bring them together %s." % side_of(q.p)
			elif not q.done:
				text += " It is %s." % side_of(q.p)
			rows.append({"pic": hud.icon({"seal": "i_crystal", "fires": "i_torch", "collect": "i_mapbit", "order": "i_orb"}[q.kind]), "head": q.name, "text": "Done!" if q.done else text, "done": q.done, "known": true})
		rows.append({"pic": hud.icon("i_nightlight"), "head": Lore.BOSS[W0.boss].name.capitalize(), "text": "It waits %s. %s" % [side_of(Vector3(W0.arena[0], 0, W0.arena[1])), "The way is open." if trials_left() == 0 else "The way opens when all 3 trials are done."], "done": false, "known": trials_left() == 0})
	rows.append({"pic": hud.icon("w_" + W0.secret.item), "head": W0.secret.name if have("secret") else "A secret", "text": "The secret weapon of this place." if have("secret") else "People whisper about %s." % W0.secret.hint, "done": have("secret"), "known": false})
	await hud.diary("%s: my diary" % String(W0.name).capitalize(), rows)

func have(i: String) -> bool:''')
r('	busy = false\n	aim_goal()\n	if P.stage == 0 and found_count() == 0 and not quiet:\n		hud.say("People and old stones know where the souvenirs are. Follow the gold mark to the nearest one.", 6.0)','''	busy = false
	awake = true
	aim_goal()
	if N.get("room", false):
		var p := Vector3(N.x, N.y, N.z)
		var yw := float(N.yaw)
		await enter_room()
		pos = p
		cam_yaw = yw
		orbit(1.0, true)
	elif P.stage == 0 and found_count() == 0 and N.is_empty() and not quiet:
		hud.say("Somewhere here hide 3 souvenirs. Talk to people, read old stones and look around. %s" % ("Your diary keeps every clue." if hud.touch else "Press Tab to open your diary."), 7.0)''')
r('		hud.title(W0.name, "%s     Level %d - Day" % [W0.sub, c * 3 - 2], 3.6)','		hud.title(W0.name, "%s     Level %d - Day" % [W0.sub, c * 3 - 2], 3.6 if N.is_empty() else 2.0)')
r('hud.goal = "Find the %s for %s     %d / %d"','hud.goal = "Look for the %s for %s     %d / %d"')
r('"Souvenirs %d / 3     Weapons %d     Ask around for clues"','"Souvenirs %d / 3     Weapons %d"')
# ---- people
r('func someone(model','''func detail(nd: Node3D, d: float) -> void:
	var k := 0 if d < 13 else (1 if d < 24 else 2)
	if int(nd.get_meta("lod", -1)) == k:
		return
	nd.set_meta("lod", k)
	for q in nd.parts.values():
		q.material_override = crowd_near if k == 0 else crowd_far
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if k < 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func someone(model''')
r('	p.setup(model, person_mat())\n	p.roam = true\n	p.position','''	if not crowd_near:
		crowd_near = person_mat()
		crowd_far = person_mat()
		crowd_far.next_pass = null
	p.setup(model, crowd_near)
	p.roam = true
	p.position''')
r('	for f in W0.foes:\n		foes.append(make_foe(f[0], Vector3(f[1], 0, f[2])))','''	for f in folk:
		Hero3.shapes(f.model)
	for f in W0.foes:
		foes.append(make_foe(f[0], Vector3(f[1], 0, f[2])))
		if ResourceLoader.exists("res://world/mon/%s.glb" % foes[-1].model) or ResourceLoader.exists("res://world/ppl/%s.glb" % foes[-1].model):
			Hero3.shapes(foes[-1].model)''')
r('''func crowd(dt: float) -> void:
	for f in folk:
''','''func crowd(step_t: float) -> void:
	var beat := Engine.get_process_frames()
	var idx := 0
	for f in folk:
		idx += 1
		var dt := step_t
''')
r('if d > 75 or is_night or room != "":\n			if f.n and (d > 95 or is_night)','if d > 54 or is_night or room != "":\n			if f.n and (d > 64 or is_night)')
r('''		nd.visible = true
		if not f.walk:''','''		nd.visible = true
		detail(nd, d)
		if d > 20:      # far people think only every third frame
			if (beat + idx) % 3 != 0:
				continue
			dt *= 3.0
		if not f.walk:''')
r('b.setup(f.model, person_mat())','if not f.has("mat"):\n		f.mat = person_mat()\n	b.setup(f.model, f.mat)')
r('f.p.distance_to(pos) > 85 or room','f.p.distance_to(pos) > 64 or room')
r('	for f in folk:\n			if f.n and f.say.size() > 0 and Vector2','	for f in folk:\n			if f.n and Vector2')
r('''					hud.say(f.say[f.i % f.say.size()], 4.2)
					f.i += 1''','''					var k: int = f.i % (f.say.size() + 1)
					hud.say(f.say[k] if k < f.say.size() else gossip(), 6.0, "A friendly local")
					f.i += 1''')
r('		if d < 8:\n			q.n.heading = atan2(-(pos.z - q.p.z), pos.x - q.p.x)\n		if d < 45:\n			q.n.apply(dt)','''		detail(q.n, d)
		if d < 11:
			q.n.heading = atan2(-(pos.z - q.p.z), pos.x - q.p.x)
			if not q.f.told and not have(q.f.id) and not busy:
				q.n.pose("win" if fmod(t, 5.0) < 1.1 else "idle")
				if not q.get("called", false) and room == "" and errand.is_empty():
					q.called = true
					hud.say(["Hello there! Do you have a moment?", "You there, little traveller! Come closer.", "Oh, a visitor! Come and talk to me."].pick_random(), 3.6, q.g.who)
		if d < 45:
			q.n.apply(dt)
		if not lead_on.is_empty() and lead_on == q:
			lead_on = {}
			start_escort(q)''')
# coins
r('		coin_grid[k].append([i, p])','''		if i in taken:
			xs[-1] = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.0001), p)
		else:
			coin_grid[k].append([i, p])''')
r('					l.remove_at(q)\n					earn(1, 0)','					taken.append(l[q][0])\n					l.remove_at(q)\n					earn(1, 0)')
# talk
r('			hud.say("Little lights rise from the stone and show the way.", 3.6)\n','			hud.say("You copy the words into your diary.", 3.0)\n')
r('			await speak(g.who, g.ask)\n			var a: int = await hud.choose(g.ask, g.opts)','			var a: int = await hud.choose(g.ask, g.opts, g.who)')
r('There are %d still out there. Follow the marks."','There are %d still out there. They rolled off close to here, I think."')
r('''				errand = {"q": q, "g": g, "got": 0, "things": []}
				for s in g.spots:
					var y := top(Vector3(s[0], hgt(s[0], s[1]) + 1.5, s[1]))
					errand.things.append(thing(g.thing, Vector3(s[0], y + (0.0 if not g.thing.begins_with("i_") else 0.7), s[1]), 1.0 if not g.thing.begins_with("i_") else 1.7))
''','				begin_errand(q, [])\n')
r('func tell(q: Dictionary) -> void:','''func begin_errand(q: Dictionary, got: Array) -> void:
	var g: Dictionary = q.g
	errand = {"q": q, "g": g, "got": got.size(), "things": []}
	for i in g.spots.size():
		var s: Array = g.spots[i]
		var y := top(Vector3(s[0], hgt(s[0], s[1]) + 1.5, s[1]))
		var m := thing(g.thing, Vector3(s[0], y + (0.0 if not g.thing.begins_with("i_") else 0.7), s[1]), 1.0 if not g.thing.begins_with("i_") else 1.7)
		m.visible = not i in got
		errand.things.append(m)

func tell(q: Dictionary) -> void:''')
r('''							b.lit = true
							b.fire = thing("i_orb", b.p + Vector3(0, 1.9, 0), 1.4)
							lamps.append({"p": b.p + Vector3(0, 2.2, 0), "c": Color(1, 0.6, 0.25), "r": 13.0, "k": 2.2, "on": -1.0, "s": randf() * 9})
							b.fire.material_override = flame_mat()
''','							light_fire(b)\n')
r('func flame_mat()','''func light_fire(b: Dictionary) -> void:
	b.lit = true
	b.fire = thing("i_orb", b.p + Vector3(0, 1.9, 0), 1.4)
	lamps.append({"p": b.p + Vector3(0, 2.2, 0), "c": Color(1, 0.6, 0.25), "r": 13.0, "k": 2.2, "on": -1.0, "s": randf() * 9})
	b.fire.material_override = flame_mat()

func flame_mat()''')
r('	P.cleared = true\n','	P.cleared = true\n	P.erase("now")\n	awake = false\n	Game.data.where = "map"\n')
r('	busy = false\n	hud.say(Lore.NIGHT[id], 6.0)','	busy = false\n	taken = taken.duplicate()\n	remember()\n	hud.say(Lore.NIGHT[id], 6.0)')
r('grass.multimesh\n','grass.multimesh\n	var gr: int = [21, 17, 12, 8][level]\n'); r('range(bj - 21, bj + 22)','range(bj - gr, bj + gr + 1)'); r('range(bi - 21, bi + 22)','range(bi - gr, bi + gr + 1)')
# ---- frame loop
r('''	if tap(KEY_ESCAPE, "esc") and not leaving:
		leaving = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		Game.save_game()
		Game.go("map")
		return
	if hud.asking:
		overlay.queue_redraw()
		paint_time()
		return
''','''	watch_speed(raw)
	var esc := tap(KEY_ESCAPE, "esc")
	var tab := tap(KEY_TAB, "diary")
	if esc and pausing and hud.asking:
		hud.chosen.emit(0)
		return
	if (tab or esc) and diary_on:
		hud.chosen.emit(0)
		return
	if esc:
		pause()
		return
	if hud.asking:
		overlay.queue_redraw()
		return
	if tab and not busy and not leaving:
		diary_on = true
		await open_diary()
		diary_on = false
		keys["mouse"] = true
		return
	save_t += raw
	if save_t > 6.0 and not busy and not quiet:
		save_t = 0.0
		remember()
''')
r('var pausing := false\n','var pausing := false\nvar diary_on := false\n')
r('''	paint_time()
	if room != "":
		env''','''	paint_t -= raw
	if paint_t <= 0 or finishing or ending != lit_end or room != lit_room:
		paint_t = 0.2
		lit_end = ending
		lit_room = room
		paint_time()
	if room != "":
		env''')
r('	feed_lamps()\n	orbit(raw)','	lamp_t += 1\n	if lamp_t % 3 == 0:\n		feed_lamps()\n	orbit(raw)')
# overlay: no markers, only you on the map
a=s.index('	for m in markers():\n		var p: Vector3 = m[0]'); b=s.index('	for q in numbers:\n		if cam.is'); s=s[:a]+s[b:]
a=s.index('	if not is_night:\n		for q in open_guides():\n			o.draw_circle'); b=s.index('	var h := to.call(pos) as Vector2'); s=s[:a]+s[b:]
r('	var f: Font = hud.spectral\n','')
open(p,'w').write(s)
# merged pieces
k='/home/claude/gen/mkplace.py'; m=open(k).read()
if '# speed' not in m:
    m=m.replace("open('/home/claude/MidnightSouvenirs/scripts/place.gd','w')","""# speed
def rr(a,b):
    global keep
    assert a in keep,a[:60]; keep=keep.replace(a,b)
rr('sun.directional_shadow_max_distance = 85','sun.directional_shadow_max_distance = [62.0, 48.0, 34.0, 10.0][level]')
rr('for(int i=0;i<5;i++){ s+=a*n(p)','for(int i=0;i<4;i++){ s+=a*n(p)')
rr('float f=fbm(q*1.3+fbm(q*.8)*1.1);','float inn=fbm(q*.8)*1.1; float f=fbm(q*1.3+inn);')
rr('float sh=fbm(q*1.3+fbm(q*.8)*1.1+','float sh=fbm(q*1.3+inn+')
a=keep.index('func feed_lamps()'); b=keep.index('\\n# ---',a) if '\\n# ---' in keep[a:a+2500] else keep.index('func ',a+10)
keep=keep[:a]+'''func feed_lamps() -> void:
	var best := []
	for l in lamps:
		if l.on >= 0 and tod <= l.on:
			continue
		var dd: float = l.p.distance_squared_to(pos)
		if dd < 3600:
			best.append([dd, l])
	best.sort_custom(func(a, b): return a[0] < b[0])
	var most: int = [14, 12, 9, 6][level]
	for i in 14:
		if i < best.size() and i < most:
			var l: Dictionary = best[i][1]
			var f: float = (1.0 if l.on < 0 else smoothstep(l.on, l.on + 0.012, tod)) * l.k * (0.93 + 0.07 * sin(t * 7 + l.s) * sin(t * 11.3 + l.s))
			if best.size() > most:
				f *= smoothstep(sqrt(best[most][0]), sqrt(best[most][0]) * 0.8, sqrt(best[i][0]))
			lamp_img.set_pixel(i, 0, Color(l.p.x, l.p.y, l.p.z, l.r))
			lamp_img.set_pixel(i, 1, Color(l.c.r, l.c.g, l.c.b, maxf(f, 0.011)))
		else:
			lamp_img.set_pixel(i, 1, Color(0, 0, 0, 0))
	lamp_tex.update(lamp_img)

'''+keep[b:]
new=new.replace("vec4 k=texelFetch(lamps,ivec2(i,1),0);","vec4 k=texelFetch(lamps,ivec2(i,1),0); if(k.a<.01) break;")
open('/home/claude/MidnightSouvenirs/scripts/place.gd','w')""",1)
    open(k,'w').write(m)
