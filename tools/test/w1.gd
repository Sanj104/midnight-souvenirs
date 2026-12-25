extends SceneTree
var g
func snap(n):
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("/home/claude/test/w_%s.jpg" % n, 0.92)
func _initialize():
	change_scene_to_file("res://scenes/walk.tscn")
	await process_frame
	await process_frame
	g = current_scene
	g.hud.banner.t = 99.0
	for q in [[2.0,"a"],[13,"b"],[25,"c"],[39.5,"d"],[52,"e"],[63,"f"],[80,"g"],[104,"h"],[131,"i"]]:
		g.x = q[0]; g.far = q[0]; g.y = g.ground(g.x); g.vx = 3.0
		g.tod = lerpf(0.0, 0.9, clampf((q[0] - 14) / 112.0, 0, 1)); g.hud.banner.t = 99.0; g.hud.line.t = 99
		g.camera(1.0, true)
		for i in 6: await process_frame
		g.camera(1.0, true)
		await snap(q[1])
	quit()
