extends SceneTree
var g
func to(p: float, sp := 1.0):
	while absf(g.x - p) > 0.3:
		g.auto = {"right": p > g.x, "left": p < g.x}
		await process_frame
	g.auto = {}
func fr(n):
	for i in n: await process_frame
func _initialize():
	var G = root.get_node("Game"); await process_frame; G.reset()
	change_scene_to_file("res://scenes/walk.tscn")
	await process_frame
	await process_frame
	g = current_scene
	while g.busy: await process_frame
	await to(26.0); g.hud.tapped["jump"] = true
	await to(38.0); await fr(4); g.hud.tapped["use"] = true
	await fr(6)
	while g.busy: await process_frame
	for q in g.state: g.state[q] = 2
	g.set_goal()
	await to(57.0); g.hud.tapped["jump"] = true
	await to(131.0); await fr(10)
	g.hud.tapped["use"] = true
	while current_scene == g or current_scene == null: await process_frame
	await process_frame
	while current_scene.get("stage") != "fight": await process_frame
	await fr(40)
	quit()
