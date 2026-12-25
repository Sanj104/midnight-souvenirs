extends SceneTree
func _initialize():
	var B = load("res://scripts/beast.gd"); var w = load("res://scripts/walk.gd").new(); w.lamp_img = Image.create(14, 2, false, Image.FORMAT_RGBAF); w.lamp_tex = ImageTexture.create_from_image(w.lamp_img); w.make_shaders_only()
	var we = WorldEnvironment.new(); var env = Environment.new(); env.background_mode = 1; env.background_color = Color("9fc4d8"); env.ambient_light_source = 2; env.ambient_light_color = Color("a9b8e8"); env.ambient_light_energy = .5; env.tonemap_mode = 2; env.tonemap_white = 2.2; we.environment = env; root.add_child(we)
	var s = DirectionalLight3D.new(); s.rotation_degrees = Vector3(-38, 30, 0); root.add_child(s); var c = Camera3D.new(); root.add_child(c); c.projection = 1; c.size = 9; c.keep_aspect = 0; c.position = Vector3(0, 1.4, 8); c.make_current(); root.msaa_3d = Viewport.MSAA_4X
	var L = ["icewolf","croc","inkhound","spiritfox","teddybeast","crab","spider","scorpion","jelly","wisp","bat","lampghost"]
	for i in L.size():
		var d = B.new(); root.add_child(d); d.setup(L[i], w.person_mat()); d.position = Vector3(-3.6 + (i % 4) * 2.4, 2.4 - int(i / 4) * 1.6, 0); d.rotation.y = -.8
		for k in 5: d.apply(.05)
	for f in 3: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("/tmp/b.jpg", .93); w.free(); quit()
