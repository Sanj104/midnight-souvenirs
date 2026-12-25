extends SceneTree
var g
func snap(n):
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("/home/claude/test/k_%s.jpg" % n)
func fr(n):
	RenderingServer.render_loop_enabled = false
	for i in n: await process_frame
	RenderingServer.render_loop_enabled = true
func _initialize():
	change_scene_to_file("res://scenes/maldives.tscn")
	await process_frame
	await process_frame
	g = current_scene
	await fr(140)
	g.hud.talk_box.hide(); g.hud.talking = false
	g.clear_day(); g.start_night()
	await fr(130)
	g.hud.talk_box.hide(); g.hud.talking = false
	await snap("1_wake")
	g.hud.touch = true
	g.stage = "ship"; g.barrier.hide(); g.set_goal()
	g.pos = Vector3(4, -7, -46); g.cam_yaw = PI + 0.3; g.yaw = PI + 0.3
	await fr(20)
	await snap("2_ship")
	g.pick("pearl")
	await fr(125)
	await snap("3_kraken")
	quit()
