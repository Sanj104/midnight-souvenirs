extends SceneTree
# A robot that fights the Kraken using only the player's own buttons.
var g
func press(k): g.hud.tapped[k] = true
func _initialize():
	change_scene_to_file("res://scenes/kraken.tscn")
	await process_frame
	await process_frame
	g = current_scene
	seed(9)
	g.auto["right"] = true
	while g.pos.x < 740: await process_frame
	g.auto.clear(); press("use")
	await process_frame
	await process_frame
	printerr("midnight started: ", g.stage)
	while g.stage != "fight": await process_frame
	printerr("fight begins at ", snappedf(g.t, .1))
	var t0 = g.t; var falls := 0; var ph := 1; var was = "fight"; var n := 0
	while g.stage != "end" and g.t - t0 < 600:
		n += 1
		if g.stage != was:
			if g.stage == "scene" and not g.finale: falls += 1
			was = g.stage
		if g.bphase != ph: ph = g.bphase; printerr("phase ", ph, " at ", snappedf(g.t - t0, .1), "s  hp ", g.hp)
		g.auto.clear()
		if g.stage == "fight":
			var danger := false; var goal = 760.0; var sweep := false
			for a in g.arms:
				if a.mode in ["aim","slam"] and g.pos.x > a.tx - 160 and g.pos.x < a.tx + 200 and a.t > .45: danger = true
				if a.mode == "sweep" and absf(a.tip.x - g.pos.x) < 210 and a.tip.x > g.pos.x - 40: sweep = true
				if a.mode in ["lie","bound"]: goal = clampf(a.tx + 40, 120, 1100)
			if g.stun > 0: goal = 1080.0
			if g.hud.ready_net: press("s2")
			elif sweep: press("jump")
			elif danger: press("roll")
			elif g.stun <= 0 and g.cools[0] <= 0 and g.energy > 60 and g.t > 3: press("s0")
			elif g.cools[1] <= 0 and g.energy > 60: press("s1")
			if absf(goal - g.pos.x) > 55: g.auto["right" if goal > g.pos.x else "left"] = true
			elif n % 6 == 0: press("hit")
		await process_frame
	printerr("ended: ", g.stage, " finale ", g.finale, " time ", snappedf(g.t - t0, .1), "s falls ", falls, " struck ", g.hits_taken, " boss hp ", g.bhp)
	quit()
