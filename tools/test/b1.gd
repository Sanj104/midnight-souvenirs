extends SceneTree
var g
func snap(n):
	RenderingServer.render_loop_enabled = true
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("/home/claude/test/b_%s.jpg" % n, 0.9)
	RenderingServer.render_loop_enabled = false
func fr(n):
	for i in n: await process_frame
func _initialize():
	RenderingServer.render_loop_enabled = false
	change_scene_to_file("res://scenes/kraken.tscn")
	await process_frame
	await process_frame
	g = current_scene
	g.auto["right"] = true
	await fr(52); await snap("01_walk")
	g.pos.x = 740; g.auto.clear(); await fr(30); await fr(60); await snap("02_stone")
	g.midnight(); await fr(60); await snap("03_dusk")
	await fr(95); await snap("04_change")
	while g.stage != "fight":
		if g.lids > 0.3 and g.lids < 0.6: await snap("05_eyes")
		if g.roar_t > 1.2 and g.roar_t < 1.25: await snap("06_rise")
		if g.hud.banner.big == "THE KRAKEN" and g.hud.banner.t > 1.4 and g.hud.banner.t < 1.44: await snap("07_name")
		await process_frame
	await fr(30); g.auto["right"]=true; await fr(8); await snap("08_run"); g.auto.clear()
	g.next = g.t + 99
	var a = g.free_arm(); a.mode="aim"; a.t=0; a.tx=g.pos.x+150; await fr(20); await snap("09_aim"); g.hud.tapped["roll"]=true; await fr(5); await snap("10_roll"); await fr(12)
	g.pos.x = a.tx - 90; g.hero.face=1; g.hud.tapped["hit"]=true; await fr(5); await snap("11_hit"); await fr(8); g.hud.tapped["hit"]=true; await fr(2)
	await fr(30); g.cast(0); await fr(16); await snap("12_shell"); await fr(26); g.pos.x=1000; g.cools=[0.0,0.0,0.0]; g.cast(1); await fr(30); await snap("13_coral")
	g.energy=100; g.cast(2); await fr(30); await snap("14_net")
	quit()
