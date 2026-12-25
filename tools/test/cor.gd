extends SceneTree
func _initialize():
	await process_frame; var G = root.get_node("Game"); G.reset(); G.data.place = "maldives"; change_scene_to_file("res://scenes/place.tscn"); for i in 8: await process_frame
	var S = current_scene
	for f in S.finds: print(f.id, " ", f.p)
	for a in [Vector3(-59, 40, -213), Vector3(-43, 27, -226), S.finds[0].p]:
		a.y = S.top(a + Vector3(0, 40, 0)); print("from ", a, " road ", Array(S.road(a, Vector3(-90, 86, -150))).slice(0, 14))
	quit()
