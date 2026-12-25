extends SceneTree
var g
func put(p, yaw, tod, pitch):
	g.pos = Vector3(p.x, 200, p.y); g.pos.y = g.top(g.pos); g.vel = Vector3.ZERO; g.cam_yaw = yaw; g.cam_pitch = pitch; g.tod = tod; g.tod_goal = tod; g.day_clock = tod / 0.56 * 480
	g.hero.heading = yaw - PI / 2; g.hero.rotation.y = g.hero.heading; g.orbit(1.0, true)
func run(n, turn := 0.0, sprint := true):
	for i in n:
		g.auto = {"fwd": true, "sprint": sprint}; g.stamina = 100; g.cam_yaw += turn
		await process_frame
	g.auto = {}
func _initialize():
	root.get_node("Game").reset()
	change_scene_to_file("res://scenes/open.tscn")
	await process_frame
	await process_frame
	g = current_scene
	g.busy = false; g.hud.banner.t = 1.0
	put(Vector2(60, 176), PI, 0.03, 0.2); await run(90)
	put(Vector2(-108, 54), -2.5, 0.2, 0.18); await run(80, 0.004)
	put(Vector2(-84, -146), 0.4, 0.3, 0.3); await run(50, 0.004, false)
	put(Vector2(60, 330), PI, 0.5, 0.14); await run(80)
	put(Vector2(262, 205), 1.38, 1.0, 0.14); await run(70)
	g.is_night = true; g.ending = 1.0; g.aim_goal()
	put(Vector2(-130, 5), PI, 1.0, 0.22)
	for i in 230:
		var f = g.nearest(26); g.auto = {}; g.hp = maxf(g.hp, 35)
		if f:
			g.cam_yaw = lerp_angle(g.cam_yaw, atan2(f.p.x - g.pos.x, f.p.z - g.pos.z), 0.2)
			var d: float = f.p.distance_to(g.pos)
			if f.mode == "wind" and d < 3.2 and f.t > 0.42: g.auto["block"] = true
			elif i == 60: g.hud.tapped["s0"] = true
			elif d > 1.9: g.auto["fwd"] = true
			elif i % 6 == 0: g.hud.tapped["hit"] = true
		await process_frame
	quit()
