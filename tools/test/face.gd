extends SceneTree
func _initialize():
	var H = load("res://scripts/hero3d.gd"); var L = load("res://scripts/lore.gd"); var w = load("res://scripts/walk.gd").new(); w.lamp_img = Image.create(14, 2, false, Image.FORMAT_RGBAF); w.lamp_tex = ImageTexture.create_from_image(w.lamp_img); w.make_shaders_only()
	var vp = SubViewport.new(); vp.size = Vector2i(480, 560); vp.transparent_bg = true; vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.msaa_3d = Viewport.MSAA_4X; root.add_child(vp)
	var we = WorldEnvironment.new(); var env = Environment.new(); env.background_mode = 1; env.background_color = Color(0,0,0,0); env.ambient_light_source = 2; env.ambient_light_color = Color("a9b8e8"); env.ambient_light_energy = .5; env.tonemap_mode = 2; env.tonemap_white = 2.2; we.environment = env; vp.add_child(we)
	var s = DirectionalLight3D.new(); s.rotation_degrees = Vector3(-38, 30, 0); s.light_energy = 1.0; vp.add_child(s)
	var c = Camera3D.new(); c.fov = 15; c.position = Vector3(0, 1.17, 2.3); vp.add_child(c); c.make_current()
	for k in L.HEROES:
		var d = H.new(); vp.add_child(d); d.setup(k, w.person_mat(), false); d.roam = true; d.heading = -PI / 2 - .3; d.rotation.y = d.heading; d.pose("idle"); c.position.y = d.o.head.y + .02; for i in 20: d.apply(.05)
		for f in 3: await process_frame
		await RenderingServer.frame_post_draw; var im = vp.get_texture().get_image(); im.resize(240, 280, Image.INTERPOLATE_LANCZOS); im.save_png("res://art2d/hero_%s.png" % k); d.queue_free()
	w.free(); quit()
