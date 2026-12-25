extends SceneTree
# Walks the whole island with the player's own buttons, does every quest, and waits for midnight.
var g
var G
func idle():
	while g.busy: await process_frame
func to(p: float):
	var n := 0
	while absf(g.x - p) > 0.25 and n < 4000:
		g.auto = {"right": p > g.x, "left": p < g.x}
		if n % 170 == 169: g.hud.tapped["jump"] = true
		n += 1
		await process_frame
	g.auto = {}
	if n >= 4000: printerr("STUCK going to ", p, " at ", g.x)
	for i in 8: await process_frame
func use():
	g.hud.tapped["use"] = true
	await process_frame
	await process_frame
	await idle()
func _initialize():
	G = root.get_node("Game"); await process_frame; G.reset()
	change_scene_to_file("res://scenes/walk.tscn")
	await process_frame
	await process_frame
	g = current_scene
	await idle()
	var last_tod := 0.0
	for q in [["cook", 38.0], ["shop", 52.0], ["fish", 84.2]]:
		await to(q[1]); await use()
		var sp = g.QUESTS[q[0]].spots
		for s in sp:
			await to(s)
			if q[0] == "shop": await use()
		await to(q[1]); await use()
		printerr(q[0], " state ", g.state[q[0]], " found ", g.found[q[0]], " coins ", G.data.coins, " time ", snappedf(g.tod, .01), " t ", snappedf(g.t, 1))
	await to(20.0)
	printerr("walked back to the garden, time kept: ", snappedf(g.tod, .01))
	await to(131.0)
	printerr("at lighthouse ", g.x, " tod ", snappedf(g.tod, .01), " t ", snappedf(g.t, 1))
	g.hud.tapped["use"] = true
	var n := 0
	while is_instance_valid(g) and current_scene == g and n < 3000: 
		n += 1
		await process_frame
	for i in 30: await process_frame
	printerr("next scene: ", current_scene.name if current_scene else "none", " stage ", current_scene.get("stage"))
	n = 0
	while current_scene.get("stage") != "fight" and n < 900: n += 1; await process_frame
	printerr("battle stage ", current_scene.get("stage"))
	quit()
