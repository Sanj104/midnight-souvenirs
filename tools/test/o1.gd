extends SceneTree
var g
func snap(n):
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("/home/claude/test/o_%s.jpg" % n, 0.92)
func at(n, p, yaw, tod, pitch := 0.2):
	g.pos = Vector3(p.x, 0, p.y); g.pos.y = 200; g.pos.y = g.top(g.pos); g.vel = Vector3.ZERO
	g.cam_yaw = yaw; g.cam_pitch = pitch; g.tod = tod; g.tod_goal = tod; g.day_clock = tod / 0.56 * 480; g.hud.banner.t = 99.0
	g.hero.heading = yaw - PI / 2; g.hero.rotation.y = g.hero.heading
	for i in 5: await process_frame
	g.orbit(1.0, true)
	await snap(n)
func _initialize():
	var t0 := Time.get_ticks_msec()
	change_scene_to_file("res://scenes/open.tscn")
	await process_frame
	await process_frame
	g = current_scene
	printerr("load ms ", Time.get_ticks_msec() - t0)
	await at("a", Vector2(60, 170), PI, 0.02)
	await at("b", Vector2(20, 150), PI / 2, 0.08)
	await at("c", Vector2(72, 290), 0.6, 0.12)
	await at("d", Vector2(-84, -146), 0.55, 0.16, 0.32)
	await at("e", Vector2(-110, 40), -2.4, 0.3)
	await at("f", Vector2(60, 300), PI, 0.5, 0.12)
	await at("g", Vector2(262, 205), 1.38, 0.98, 0.16)
	g.is_night = true; g.ending = 1.0
	await at("h", Vector2(58, 172), PI, 0.99)
	await at("i", Vector2(-130, 6), PI, 0.99, 0.25)
	g.pos = Vector3(-130, 12, 2)
	for i in 34: await process_frame
	g.hud.banner.t = 99
	var f = g.nearest(30)
	if f:
		g.cam_yaw = atan2(f.p.x - g.pos.x, f.p.z - g.pos.z); g.cam_pitch = 0.16
		f.p = g.pos + Vector3(sin(g.cam_yaw), 0, cos(g.cam_yaw)) * 2.0; f.mode = "wind"; f.t = 0.0; f.combo = 1
		g.hud.tapped["hit"] = true
		for i in 6: await process_frame
	await snap("j")
	printerr("draw calls ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	quit()
