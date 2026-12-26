extends SceneTree
# -- out.png hero : the face of a hero on a clear background, for the icon
func _initialize():
	create_timer(50.0, true, false, true).timeout.connect(func(): print("WATCHDOG"); quit(3))
	await process_frame
	var a = OS.get_cmdline_user_args(); var H = load("res://scripts/hero3d.gd")
	var vp = SubViewport.new(); vp.size = Vector2i(1024, 1024); vp.transparent_bg = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.own_world_3d = true; root.add_child(vp)
	RenderingServer.global_shader_parameter_set("night_g", 0.0)
	var env = Environment.new(); env.background_mode = Environment.BG_CLEAR_COLOR; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color("b4c2ea"); env.ambient_light_energy = .55
	var we = WorldEnvironment.new(); we.environment = env; vp.add_child(we)
	var sun = DirectionalLight3D.new(); sun.light_color = Color("fff1dc"); sun.light_energy = .62; sun.shadow_enabled = true; sun.directional_shadow_max_distance = 12; vp.add_child(sun); sun.rotation = Vector3(-.75, .55, 0)
	var m = ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = "shader_type spatial; uniform float aura=0.;"
	var h = H.new(); vp.add_child(h); h.setup(a[1], m, false); h.roam = true; h.heading = -PI / 2 + .42; h.rotation.y = h.heading
	for k in 40: h.pose("idle"); h.apply(.05)
	var cam = Camera3D.new(); cam.fov = 20; vp.add_child(cam); cam.position = Vector3(0, 1.36, 2.15); cam.look_at(Vector3(0, 1.27, 0)); cam.current = true
	for k in 6: await process_frame
	await RenderingServer.frame_post_draw; vp.get_texture().get_image().save_png(a[0]); print("OK"); quit()
