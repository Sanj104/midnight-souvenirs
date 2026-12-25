extends SceneTree
func _initialize():
	var book = JSON.parse_string(FileAccess.get_file_as_string("res://world/kit_mats.json"))
	var vp = SubViewport.new(); vp.size = Vector2i(256, 256); vp.transparent_bg = true; vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.msaa_3d = Viewport.MSAA_4X; root.add_child(vp)
	var we = WorldEnvironment.new(); var env = Environment.new(); env.background_mode = 1; env.background_color = Color(0,0,0,0); env.ambient_light_source = 2; env.ambient_light_color = Color("b8c4e8"); env.ambient_light_energy = .7; we.environment = env; vp.add_child(we)
	var s = DirectionalLight3D.new(); s.rotation_degrees = Vector3(-45, 35, 0); s.light_energy = 1.1; vp.add_child(s)
	var c = Camera3D.new(); c.projection = 1; c.size = 1; c.position = Vector3(0, 0, 5); vp.add_child(c); c.make_current()
	var h = Node3D.new(); vp.add_child(h)
	DirAccess.make_dir_recursive_absolute("res://art2d/icons")
	var sc = load("res://world/kit_items.glb").instantiate()
	for m in sc.find_children("*", "MeshInstance3D", true, false):
		var i = MeshInstance3D.new(); i.mesh = m.mesh; h.add_child(i)
		for k in m.mesh.get_surface_count():
			var mn = m.mesh.surface_get_material(k).resource_name; var q = StandardMaterial3D.new(); q.roughness = .6
			var g = book.glow.get(mn); var l = g if g else book.plain.get(mn, [mn, "ffffff"])
			q.albedo_color = Color(l[1]); if l[0] != "":
				for e in [".jpg", ".png"]:
					if ResourceLoader.exists("res://world/" + l[0] + e): q.albedo_texture = load("res://world/" + l[0] + e)
			if g: q.emission_enabled = true; q.emission = Color(l[1]); q.emission_energy_multiplier = .45
			i.set_surface_override_material(k, q)
		var b = m.mesh.get_aabb(); var w = String(m.name).begins_with("w_"); var r = Basis(Vector3(0,0,1), -PI/4) if w else (Basis(Vector3(1,0,0), .5) * Basis(Vector3(0,1,0), -.5)); if String(m.name) in ["i_coin","i_watch","i_compass","i_obsmirror","i_palette","i_carpet"]: r = Basis(Vector3(1,0,0), 1.05)
		i.transform = Transform3D(r, -(r * b.get_center())); c.size = b.size.length() * (0.86 if w else .92)
		for f in 2: await process_frame
		await RenderingServer.frame_post_draw
		var im = vp.get_texture().get_image(); im.resize(128, 128, Image.INTERPOLATE_LANCZOS); im.save_png("res://art2d/icons/%s.png" % String(m.name)); i.queue_free()
	quit()
