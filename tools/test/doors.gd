extends SceneTree
# -- place : opens every ordinary house door of a place: can one get there on foot, does it open, is somebody home, does one come out again?
var S; var G
func use():
	S.hud.tapped["use"] = true
	for k in 3: await process_frame
	while S.busy: await process_frame
func _initialize():
	create_timer(1500.0, true, false, true).timeout.connect(func(): print("D FAIL took too long"); quit(3))
	await process_frame
	var id = OS.get_cmdline_user_args()[0]; G = root.get_node("Game"); G.reset(); G.data.place = id
	change_scene_to_file("res://scenes/place.tscn"); await process_frame; await process_frame; S = current_scene; S.quiet = true
	while not S.all_built: await process_frame
	while S.busy: await process_frame
	var start = S.pos; var bad = 0; var names = {}; var kinds = {}
	for d in S.doors:
		var f = []; var way = S.road(start, d.p)
		if way.is_empty() or way[-1].distance_to(Vector2(d.p.x, d.p.z)) > 5.0: f.append("no road, ends %.0f m away" % (way[-1].distance_to(Vector2(d.p.x, d.p.z)) if way.size() > 0 else 999.0))
		S.pos = d.p; S.vel = Vector3.ZERO
		for k in 12: await process_frame
		if S.pos.distance_to(d.p) > 1.2: f.append("slides away from the door to %s" % S.pos)
		var tip = S.hud.hint
		await use()
		if S.room != "house": f.append("does not open, tip '%s', busy %s" % [tip, S.busy])
		else:
			names[S.inside_name] = names.get(S.inside_name, 0) + 1; kinds[d.kind] = 1
			if S.host == null: f.append("nobody home")
			if S.inside_name != S.house_name(d): f.append("wrong name")
			S.pos = S.home_at + Vector3(0, .05, 3.0)
			for k in 3: await process_frame
			await use()
			if S.room != "" or S.pos.distance_to(d.p) > 2.5: f.append("does not let one out: '%s' %s" % [S.room, S.pos])
			if S.room != "": S.leave_house(); await process_frame; while S.busy: await process_frame
		if f.size() > 0: bad += 1; print("D WRONG ", id, " ", d.kind, " ", d.p.snapped(Vector3.ONE), ": ", "; ".join(PackedStringArray(f)))
	print("D ", "PASS " if bad == 0 else "FAIL ", id, ": ", S.doors.size(), " houses, ", kinds.size(), " kinds, ", names.size(), " different names, ", bad, " with faults"); quit(int(bad > 0))
