extends SceneTree
# Plays the chapter by steering the real movement code.
var g
var shots := OS.get_cmdline_user_args().has("shots")
var talked := {}
func snap(n):
	if not shots: return
	RenderingServer.render_loop_enabled = true
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("/home/claude/test/n_%s.jpg" % n)
	RenderingServer.render_loop_enabled = false
func chat():
	while g.hud.talking:
		if g.hud.choices.get_child_count() > 0: g.hud.picked.emit(0)
		else: g.hud.advance.emit()
		await process_frame
func walk(to: Vector3, stop := 1.0, limit := 1500) -> bool:
	var n := 0
	while Vector2(to.x - g.pos.x, to.z - g.pos.z).length() > stop and n < limit:
		if g.hud.talking: await chat()
		var d: Vector3 = to - g.pos
		var a: float = atan2(d.x, d.z)
		if n % 160 > 130: a += 1.2
		var rel: float = a - g.cam_yaw
		g.auto = Vector2(-sin(rel), -cos(rel))
		if n % 80 == 79: g.hud.tapped["jump"] = true
		n += 1
		await process_frame
	g.auto = Vector2.ZERO
	return n < limit
func act():
	g.hud.tapped["act"] = true
	await process_frame
	await process_frame
	await chat()
	await process_frame
func idle():
	while g.hud.busy or g.hud.talking or g.stage_pause:
		if g.hud.talking: await chat()
		await process_frame
func _initialize():
	if shots: RenderingServer.render_loop_enabled = false
	var G = root.get_node("Game")
	G.reset(); G.data.started = true
	change_scene_to_file("res://scenes/maldives.tscn")
	await process_frame
	await process_frame
	g = current_scene
	await idle()
	printerr("start"); printerr("walk to stall ", await walk(Vector3(8,0,16.9), 0.5), " stage ", g.stage)
	await snap("01_stall")
	await act()
	printerr("after marina: ", g.stage, " shells ", g.shells.size())
	var t0: float = g.t
	while g.stage == "hunt":
		var best = null
		for s in g.shells:
			if best == null or s.position.distance_to(g.pos) < best.position.distance_to(g.pos): best = s
		if best.position.z > 45: await walk(Vector3(0,0,24), 0.6)
		var c0: int = g.count
		var ok = await walk(best.position, 0.9)
		await process_frame
		await process_frame
		if g.count == c0: printerr('no pickup at ', best.position, ' me ', g.pos); ok = false
		if g.stage == "hunt" and not ok: printerr("STUCK near ", best.position, " me ", g.pos); break
	printerr("hunt took ", g.t - t0, "s  you ", g.count, " zuri ", g.zuri_count)
	printerr("back ", await walk(Vector3(8,0,16.9), 0.5)); await act()
	printerr("prize: ", g.stage, " coins ", G.data.coins)
	printerr("bed ", await walk(g.BED, 1.5)); await process_frame
	await snap("02_bed")
	await act()
	var n := 0
	while not g.night:
		n += 1
		if n in [40, 100, 175, 230]: await snap("03_mid%03d" % n)
		await process_frame
	printerr("midnight frames ", n)
	for i in 70: await process_frame
	await snap("04_nightcard")
	await idle()
	await snap("05_night")
	t0 = g.t
	printerr("bottle ", await walk(g.goods["bottle"].position, 1.2)); await process_frame; await idle()
	printerr(g.stage)
	for i in 3:
		var p: Vector3 = g.goods["piece%d" % i].position
		await walk(p, 7.0)
		if i == 0: await snap("06_sea")
		g.hud.tapped["shell"] = true
		for k in 6: await process_frame
		if i == 0: await snap("07_pulse")
		printerr("piece ", i, " ", await walk(p, 1.2)); await process_frame; await idle()
		printerr("  pieces ", g.pieces, " hearts ", g.hud.hearts, " lost ", g.lost)
	printerr("stage ", g.stage, " night time ", g.night_t)
	await walk(Vector3(16, 0, -52), 2.0); await walk(Vector3(7, 0, -47), 2)
	await snap("08_ship")
	# check fainting sends us to the checkpoint
	var keep: Vector3 = g.checkpoint
	for k in 3: g.hurt = 0; g.hit(); await process_frame
	for k in 60: await process_frame
	printerr("faint -> back at checkpoint ", g.pos.distance_to(keep) < 1.5, " hearts ", g.hud.hearts)
	await idle()
	# time running out keeps the pieces
	g.night_t = 359.9; await process_frame; await process_frame; await idle()
	printerr("dawn: pieces ", g.pieces, " night_t ", g.night_t)
	for i in 6:
		if g.stage == "over": break
		await walk(Vector3(3, 0, -36), 2.0); await walk(g.SHIP, 1.2, 700); await process_frame
	printerr("night time ", g.night_t, " stage ", g.stage)
	for i in 125: await process_frame
	await snap("09_kraken")
	while not g.hud.card: 
		if g.hud.talking: await chat()
		await process_frame
	for i in 40: await process_frame
	await snap("10_results")
	printerr("coins ", G.data.coins, " gems ", G.data.gems, " stars ", G.data.night1_stars)
	quit()
