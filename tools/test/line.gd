extends SceneTree   # rows of people, front and closer, for checking looks
func _initialize():
	var H = load("res://scripts/hero3d.gd"); var w = load("res://scripts/walk.gd").new(); w.lamp_img = Image.create(14, 2, false, Image.FORMAT_RGBAF); w.lamp_tex = ImageTexture.create_from_image(w.lamp_img); w.make_shaders_only()
	if OS.has_environment('OLD'): H.old_look = true
	var ar = OS.get_cmdline_user_args(); var we = WorldEnvironment.new(); var env = Environment.new(); env.background_mode = 1; env.background_color = Color("9fc4d8"); env.ambient_light_source = 2; env.ambient_light_color = Color("a9b8e8"); env.ambient_light_energy = .5; env.tonemap_mode = 2; env.tonemap_white = 2.2; we.environment = env; root.add_child(we)
	var s = DirectionalLight3D.new(); s.rotation_degrees = Vector3(-38, 30, 0); s.light_energy = 1.0; root.add_child(s)
	var c = Camera3D.new(); root.add_child(c); c.make_current(); var ns = ar[0].split(","); var close = ar[2] == "close"; var gap = .52 if close else (1.7 if ar.size() > 4 else .85); root.msaa_3d = Viewport.MSAA_4X
	var top = 0.
	for i in ns.size():
		var d = H.new(); root.add_child(d); d.setup(ns[i], w.person_mat(), false); d.roam = true; d.heading = -PI / 2 - (float(ar[3]) if ar.size() > 3 else .3); d.rotation.y = d.heading; d.position = Vector3((i - (ns.size() - 1) * .5) * gap, 0, 0); d.pose("idle"); var hd = d.o.head.y if d.o.has("head") else 1.2; if close: d.position.y = -hd
		for k in 20: d.apply(.05)
	var W = gap * ns.size(); c.projection = 1; c.keep_aspect = 0; c.size = W; c.position = Vector3(0, .11 if close else W * .28 - .06, 5)
	for f in 3: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg(ar[1], .93); w.free(); quit()
