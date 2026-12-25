extends SceneTree
func _initialize():
	await process_frame; var a = OS.get_cmdline_user_args(); var H = load("res://scripts/hero3d.gd"); var img = Image.create(14, 2, false, Image.FORMAT_RGBAF); RenderingServer.global_shader_parameter_set("lamps_g", ImageTexture.create_from_image(img))
	var we = WorldEnvironment.new(); var env = Environment.new(); env.background_mode = 1; env.background_color = Color("8fb4c8"); env.ambient_light_source = 2; env.ambient_light_color = Color("b9c4e0"); env.ambient_light_energy = .38; env.tonemap_mode = 2; env.tonemap_white = 3.0; we.environment = env; root.add_child(we)
	var s = DirectionalLight3D.new(); s.rotation_degrees = Vector3(-42, 35, 0); s.light_energy = .95; s.light_color = Color("fff0dc"); s.shadow_enabled = true; root.add_child(s)
	var f = MeshInstance3D.new(); f.mesh = PlaneMesh.new(); f.mesh.size = Vector2(30, 30); var fm = StandardMaterial3D.new(); fm.albedo_color = Color("9a8f7a"); f.material_override = fm; root.add_child(f)
	var c = Camera3D.new(); root.add_child(c); c.make_current(); var n = a[0].split(","); var all = []
	for i in n.size():
		var d = H.new(); root.add_child(d); d.setup(n[i], null, false); d.roam = true; d.position.x = (i - (n.size() - 1) / 2.0) * .72; d.heading = -PI / 2 - .25; d.rotation.y = d.heading; all.append(d)
	for k in 3:
		var m = a[1].split(";")[mini(k, a[1].split(";").size() - 1)]
		for d in all:
			if m == "walk": d.phase = 1.2; d.speed = 1.3; d.stride(0.1)
			elif m == "run": d.phase = 1.2; d.speed = 7; d.stride(1)
			else: d.pose(m)
			for j in 40: d.apply(.05)
		if k == 0: c.fov = 32; c.position = Vector3(0, 1.0, 2.2 + n.size() * .72); c.look_at(Vector3(0, .85, 0))
		else: c.fov = 32; c.position = Vector3(0, 1.0, 2.2 + n.size() * .72); c.look_at(Vector3(0, .85, 0))
		if k == 2: c.fov = 17; var p = all[(n.size() - 1) / 2].position; var y = all[(n.size() - 1) / 2].o.head.y + .1; c.position = p + Vector3(0, y + .05, 1.9); c.look_at(p + Vector3(0, y, 0))
		for j in 3: await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("/home/claude/test/h%d.jpg" % k, .92)
	quit()
