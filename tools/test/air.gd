extends SceneTree
# a true picture of each place from high above
func _initialize():
	RenderingServer.render_loop_enabled = false; await process_frame; var G = root.get_node("Game"); var N = int(OS.get_cmdline_user_args()[1]); var vp = SubViewport.new(); vp.size = Vector2i(N, N); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.msaa_3d = 1; root.add_child(vp); var C = Camera3D.new(); vp.add_child(C)
	for p in OS.get_cmdline_user_args()[0].split(","):
		G.reset(); G.data.pic = 0; G.data.place = p; change_scene_to_file("res://scenes/place.tscn"); for k in 4: await process_frame
		var S = current_scene; S.quiet = true; S.hud.hide(); S.set_process(false); S.hero.hide(); S.day_clock = 100; S.tod = .16; S.level = 0; S.paint_time()
		for q in S.finds: if q.node: q.node.hide()
		for q in S.guides: if q.n: q.n.hide()
		for q in S.folk: if q.n: q.n.hide()
		for q in S.charms: q[0].hide()
		for q in S.gem_nodes: q[1].hide()
		for q in S.peeks: q.hide()
		for q in S.clouds: q.hide()
		for q in S.rides: q.n.hide()
		S.coin_mm.hide(); S.motes.hide(); S.beam.hide(); if S.weather: S.weather.hide()
		if S.grass: S.grass.hide()
		var secret = ["portal", "altar", "chest", "seal", "tablet"].map(func(n): return S.kit_mesh.get(n))
		for m in S.find_children("*", "GeometryInstance3D", true, false):
			m.visibility_range_end = 0; m.visibility_range_begin = 0
			if m is MultiMeshInstance3D and m.multimesh.mesh in secret or m is MeshInstance3D and m.mesh in secret: m.hide()
		S.sea.set_shader_parameter("orb", Vector3(0, -1, 0)); S.env.fog_enabled = false; S.sun.directional_shadow_max_distance = 700; S.sun.directional_shadow_mode = 0; S.sun.shadow_bias = .3
		S.boats[0].position = Vector3.ZERO; S.boats[1].position = Vector3(0, -.12, 0); S.boats[0].scale = Vector3(4, 1, 4)
		vp.world_3d = S.get_world_3d(); root.disable_3d = true; C.projection = 1; C.size = 450; C.near = 1; C.far = 900; C.basis = Basis(Vector3.RIGHT, -PI / 2); C.current = true; var big = Image.create(N * 2, N * 2, false, Image.FORMAT_RGB8)
		for j in 2: for i in 2:
			C.position = Vector3(-225 + 450 * i, 420, -225 + 450 * j); RenderingServer.render_loop_enabled = true; for k in 2: await process_frame
			await RenderingServer.frame_post_draw; var im = vp.get_texture().get_image(); im.convert(Image.FORMAT_RGB8); big.blit_rect(im, Rect2i(0, 0, N, N), Vector2i(N * i, N * j)); RenderingServer.render_loop_enabled = false
		big.save_png("/tmp/air_%s.png" % p); print(p)
	quit()
