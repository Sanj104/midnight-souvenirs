extends SceneTree
# leave in the middle of everything, reload the save from disk, and compare
func w(n): for k in n: await process_frame
func ok(c, s): print("ok   " if c else "BAD  ", s)
var G
func again():
	G.reset(); G.load_game(); change_scene_to_file("res://scenes/place.tscn"); await w(3); var S = current_scene; S.quiet = true
	while S.busy: await w(1)
	return S
func _initialize():
	await process_frame; G = root.get_node("Game"); G.reset()
	# her old save has no "now" entry: it must still open
	var f = FileAccess.open("user://journey.json", FileAccess.WRITE); f.store_string('{"coins":187,"gems":3,"started":true,"place":"maldives","places":{"maldives":{"found":[],"told":["net"],"gems":[1],"trials":[],"stage":0,"stars":0,"cleared":false,"secret":false}}}'); f.close()
	var S = await again(); ok(G.data.coins == 187 and G.data.gems == 3 and S.guides.size() == 5, "old save opens")
	var LP = S.guides.filter(func(q): return q.g.type == "lead")[0].p; var lead = S.guides.filter(func(q): return q.g.type == "lead")[0]; S.pos = lead.p + Vector3(1.5, 0, 0); S.pos.y = S.top(S.pos + Vector3(0, 2, 0)); await w(5); S.begin_errand(lead, []); S.errand.things[1].hide(); S.errand.got = 1
	var k = S.coin_grid.keys()[3]; S.pos = S.coin_grid[k][0][1]; S.pos.y -= .6; await w(5); var c = G.data.coins; ok(S.taken.size() > 0, "%d coins picked" % S.taken.size()); var n = S.taken.size()
	S.cam_yaw = 1.234; S.day_clock = 321.0; S.hp = 60; await w(20); var p = S.pos
	S.pause(); await w(3); ok(S.hud.asking, "pause opens"); var t0 = S.t; await w(10); ok(S.t == t0, "the world stands still"); S.hud.chosen.emit(4); await w(3); ok(AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")) and S.war == null or S.war.bus == "Music", "music off in pause"); ok(S.music2.bus == "Music" and G.music.bus == "Music", "all music on one switch"); S.hud.chosen.emit(6); await w(90); ok(current_scene.name == "Menu", "goes to the title page"); ok(FileAccess.file_exists("user://journey.json"), "saved")
	G.reset(); G.load_game(); current_scene.go_on(); await w(120); S = current_scene; ok(S.name == "Place", "Continue goes straight back"); S.quiet = true; while S.busy: await w(1)
	ok(G.data.no_music and AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")), "still off after loading"); G.reset(); ok(G.data.no_music, "New Adventure keeps the choice"); G.load_game(); S.P = G.place_data("maldives"); G.switch_music(); ok(not AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")), "on again")
	ok(S.pos.distance_to(p) < 1.0, "same spot, %.2f m away" % S.pos.distance_to(p)); ok(absf(S.cam_yaw - 1.234) < .01 and S.day_clock > 320 and S.day_clock < 340, "same view and time of day"); ok(S.errand.got == 1 and not S.errand.things[1].visible, "errand half done"); ok(S.taken.size() == n and G.data.coins == c, "coins stay collected")
	S.errand = {}; S.pos = LP + Vector3(1.5, 0, 0); S.pos.y = S.top(S.pos + Vector3(0, 2, 0)); await w(8); S.start_escort(S.guides.filter(func(q): return q.g.type == "lead")[0]); S.follow = false; await w(200); S.remember(); var gp = S.escort.q.n.position; S = await again(); S.pos = gp + Vector3(2, 0, 0); await w(8); ok(not S.escort.is_empty() and S.escort.q.n.position.distance_to(gp) < 3, "friend still leading")
	S.P.found = ["shell", "coral", "net", "oar"]; S.P.stage = 1; S.wake_night(); var fi = S.trials.filter(func(q): return q.kind == "fires")[0]; S.light_fire(fi.bits[2]); fi.got = 1; S.foes[4].dead = true; S.foes[4].t = 9; S.pos = fi.bits[2].p + Vector3(3, 0, 0); S.pos.y = S.top(S.pos + Vector3(0, 1, 0)); S.hp = 44; S.busy = false; await w(3); S.remember(); p = S.pos
	S = await again(); fi = S.trials.filter(func(q): return q.kind == "fires")[0]; ok(S.is_night and fi.got == 1 and fi.bits[2].lit and fi.bits[2].fire and S.foes[4].dead and absf(S.hp - 44) < 1 and S.pos.distance_to(p) < 1, "night: fire, monster, health and spot kept")
	S.pos = Vector3(S.W0.secret.enter[0], 0, S.W0.secret.enter[1]); S.enter_room(); while S.busy: await w(1)
	S.pos += Vector3(1, 0, -4); await w(3); p = S.pos; S.remember(); S = await again(); await w(3); while S.busy: await w(1)
	ok(S.room != "" and S.pos.distance_to(p) < 1.2, "secret room kept"); ok(S.gossip() != "" and S.trials.size() == 3, "gossip: " + S.gossip()); quit()
