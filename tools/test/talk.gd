extends SceneTree
# the riddle box, dialogue, hint, diary, pause, wish box and night view, as the player sees them
var i = 0
func snap(n = 6):
	for k in n: await process_frame
	RenderingServer.render_loop_enabled = true; await process_frame; await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("/home/claude/test/k%d.jpg" % i, .88); i += 1; RenderingServer.render_loop_enabled = false
func _initialize():
	RenderingServer.render_loop_enabled = false; await process_frame; var G = root.get_node("Game"); G.reset(); G.data.pic = 0; G.data.place = "maldives"
	change_scene_to_file("res://scenes/place.tscn"); await process_frame; await process_frame; var S = current_scene
	while S.busy: await process_frame
	var q = S.guides.filter(func(x): return x.g.type == "riddle")[0]; S.pos = q.p + Vector3(1.8, 0, -1.8); S.pos.y = S.hgt(S.pos.x, S.pos.z); S.cam_yaw = -.9; S.hud.line.t = 99; S.hud.banner.t = 99
	await snap(20); S.ask_guide(q); await snap(8); S.hud.chosen.emit(0); await snap(16); while S.busy: S.hud.line.life = 0; S.t += 5; await process_frame
	S.pause(); await snap(8); S.hud.chosen.emit(1); await snap(10); S.hud.chosen.emit(0); await process_frame; await process_frame; S.hud.chosen.emit(0); await process_frame
	S.hud.write("The genie waits. What is your wish?", "I wish..."); await snap(8); S.hud.wrote.emit("x"); await process_frame
	S.P.found = ["shell", "coral", "net", "oar"]; S.P.stage = 1; S.wake_night(); S.hud.say("Something is moving under the water, and it has been waiting for a very long time for somebody to come down here and open the gate again.", 9, "Rafi"); await snap(30); quit()
