extends SceneTree
func shot(n): for k in 6: await process_frame
func _initialize():
	await process_frame; var G = root.get_node("Game"); G.reset(); G.data.pic = 0; G.data.started = true; G.data.coins = 480; G.data.gems = 23
	for p in ["maldives", "norway", "brazil"]: var d = G.place_data(p); d.cleared = true; d.stars = 2; d.secret = true; G.data.tickets.append(p)
	G.data.rewards = ["crystal", "snowflake", "seed"]; G.data.place = "egypt"; G.data.heroes = ["kai", "mira", "zara"]; G.data.last = {"place": "norway", "stars": 3, "coins": 312, "reward": ["snowflake", "Eternal Snowflake"], "falls": 0}
	var i = 0
	for q in ["menu", "map", "heroes", "up", "shelf", "result"]:
		if q in ["menu", "map", "result"]: change_scene_to_file("res://scenes/%s.tscn" % q); await process_frame; await process_frame
		else: current_scene.tab = q; current_scene.trying = "luna"; current_scene.show_tab()
		if q == "result": current_scene.t = 4.0
		for k in 14: await process_frame
		if q == "result": current_scene.t = 4.0; await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("/home/claude/test/u%d.jpg" % i, .9); i += 1
	quit()
