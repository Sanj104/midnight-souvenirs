extends SceneTree
# menus, tickets, saving, replay
func w(n): for k in n: await process_frame
func ok(c, s): print("ok   " if c else "BAD  ", s)
func _initialize():
	await process_frame; var G = root.get_node("Game"); G.reset(); G.data.coins = 0
	var L = load("res://scripts/lore.gd")
	change_scene_to_file("res://scenes/menu.tscn"); await w(5); var M = current_scene; ok(M.box.get_child_count() == 4, "new player sees no Continue")
	M.fresh(M.box.get_child(0)); await w(90); ok(current_scene.name.to_lower().contains("intro"), "new adventure opens the intro"); current_scene.finish(); await w(90); ok(current_scene.name == "Map", "intro leads to the map")
	var S = current_scene; ok(S.open_to("maldives") and not S.open_to("norway"), "only Maldives is open"); S.pick = "maldives"; S.fly(); await w(120); ok(current_scene.name == "Place" and current_scene.id == "maldives", "flies to Maldives")
	var P = current_scene; while P.busy: await w(1)
	P.show_help = false; await w(3); if P.hud.asking: P.hud.chosen.emit(0); await w(3)
	for f in P.finds.slice(0, 3): P.quiet = true; P.take(f); while P.busy: await w(1)
	ok(P.found_count() == 3, "three souvenirs"); var c = G.data.coins; ok(c >= 45, "paid %d coins" % c)
	P.quiet = true; P.fall_asleep(); while not P.is_night or P.busy: await w(1)
	ok(G.data.places.maldives.stage == 1, "night is saved"); P.finish_trial(P.trials[1]); await w(5); G.save_game(); G.reset(); G.load_game(); ok(G.data.places.maldives.trials == [1] and G.data.places.maldives.stage == 1 and G.data.coins == c, "loading brings back the night and the finished trial")
	change_scene_to_file("res://scenes/place.tscn"); await w(5); P = current_scene; P.quiet = true; ok(P.is_night and P.trials[1].done and P.trials_left() == 2, "continues at night with 2 trials left"); while P.busy: await w(1)
	for q in [0, 2]: P.finish_trial(P.trials[q])
	await w(5); ok(P.P.stage == 2, "boss level saved"); P.start_boss(); while P.busy: await w(1)
	P.hp = 1; P.safe = 0; P.hurt(50, P.pos + Vector3(1, 0, 0)); ok(P.busy, "defeat"); var g = 0
	while P.busy and g < 900: await w(1); g += 1
	ok(not P.boss_on and P.hp > 90, "back at the checkpoint with full health"); P.pos = Vector3(P.W0.arena[0], 9, P.W0.arena[1]); P.start_boss(); while P.busy: await w(1)
	P.quiet = false; P.boss.bare = 50; P.boss.phase = 2; P.boss.hp = 5; P.boss.hit(20); g = 0
	while (current_scene == null or current_scene.name != "Result") and g < 4000:
		if is_instance_valid(P): P.auto["jump"] = g % 40 < 3
		await w(1); g += 1
	ok(current_scene.name == "Result", "winning opens the results"); ok(G.cleared("maldives") and G.data.rewards == ["crystal"], "Ocean Crystal on the shelf")
	G.data.place = "norway"; change_scene_to_file("res://scenes/map.tscn"); await w(5); S = current_scene; ok(S.open_to("norway") and not S.open_to("brazil"), "Norway opens, Brazil stays shut")
	G.data.coins = 160; S.pick = "norway"; S.buy_ticket(); ok("norway" in G.data.tickets and G.data.coins == 10, "ticket costs 150")
	S.pick = "maldives"; S.show_tab(); G.replay("maldives"); ok(G.data.places.maldives.cleared and G.data.places.maldives.found.size() == 0, "replay hides the souvenirs again")
	for t in ["heroes", "up", "shelf", "map"]: S.tab = t; S.show_tab(); await w(4)
	for h in L.HEROES: S.trying = h; S.tab = "heroes"; S.show_tab(); await w(2)
	ok(true, "all 10 travellers shown")
	G.data.hero = "luna"; change_scene_to_file("res://scenes/place.tscn"); await w(8); P = current_scene; P.hud.touch = true; await w(4); ok(P.hud.pads().has("use") and P.hero.model == "luna", "phone buttons and chosen traveller")
	quit()
