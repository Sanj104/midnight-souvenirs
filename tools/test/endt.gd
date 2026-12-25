extends SceneTree
func _initialize():
	await process_frame; var G = root.get_node("Game"); G.reset(); G.data.place = "maldives"; var d = G.place_data("maldives"); d.stage = 1; d.found = ["shell", "coral", "net", "oar"]; change_scene_to_file("res://scenes/place.tscn"); for i in 5: await process_frame
	var P = current_scene; P.quiet = true; P.show_help = false; while P.busy: await process_frame
	P.pos = Vector3(P.W0.arena[0], 9, P.W0.arena[1]); P.start_boss(); while P.busy: await process_frame
	P.boss.bare = 50; P.boss.phase = 2; P.boss.hp = 5; P.boss.hit(20)
	for g in 6000:
		if current_scene and current_scene.name == "Result": print("RESULT at ", g); break
		if g % 400 == 0 and is_instance_valid(P): print(g, " busy ", P.busy, " asking ", P.hud.asking, " hp ", P.boss.hp if P.boss else "-", " bare ", P.boss.bare if P.boss else "", " say ", P.hud.line.get("text", ""), " cards ", P.hud.get("card"))
		if is_instance_valid(P): P.auto["jump"] = g % 40 < 3
		await process_frame
	quit()
