extends SceneTree
func _initialize():
	var book = JSON.parse_string(FileAccess.get_file_as_string("res://world/kit_mats.json")); var vp = SubViewport.new(); vp.size = Vector2i(512, 512); vp.transparent_bg = true; vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.msaa_3d = Viewport.MSAA_4X; root.add_child(vp)
	var we = WorldEnvironment.new(); var env = Environment.new(); env.background_mode = 1; env.background_color = Color(0,0,0,0); env.ambient_light_source = 2; env.ambient_light_color = Color("c4d0f0"); env.ambient_light_energy = .42; we.environment = env; vp.add_child(we)
	var s = DirectionalLight3D.new(); s.rotation_degrees = Vector3(-48, 40, 0); s.light_energy = .62; s.shadow_enabled = true; vp.add_child(s)
	var c = Camera3D.new(); c.projection = 1; c.far = 900; vp.add_child(c); c.make_current()
	for q in [["maldives","villa","kit_maldives"],["norway","stave","kit_norway"],["brazil","gianttree","kit_brazil"],["egypt","sphinx","kit_egypt"],["baghdad","palaceB","kit_baghdad"],["florence","duomo","kit_florence"],["mexico","mpyramid","kit_mexico"],["japan","pagoda","kit_japan"],["london","clocktower","kit_london"],["home","homehouse","kit_home"]]:
		var sc = load("res://world/%s.glb" % q[2]).instantiate(); var h = Node3D.new(); vp.add_child(h); var bb = AABB()
		for m in sc.find_children("*", "MeshInstance3D", true, false):
			if String(m.name) != q[1]: continue
			var i = MeshInstance3D.new(); i.mesh = m.mesh; h.add_child(i); bb = m.mesh.get_aabb()
			for k in m.mesh.get_surface_count():
				var mn = m.mesh.surface_get_material(k).resource_name; var mt = StandardMaterial3D.new(); mt.roughness = 1; var g = book.glow.get(mn); var l = g if g else book.plain.get(mn, [mn, "ffffff"]); mt.albedo_color = Color(l[1])
				if l[0] != "": for e in [".jpg", ".png"]: if ResourceLoader.exists("res://world/" + l[0] + e): mt.albedo_texture = load("res://world/" + l[0] + e)
				i.set_surface_override_material(k, mt)
		var kit = JSON.parse_string(FileAccess.get_file_as_string("res://world/%s.json" % q[2]))[q[1]]
		for l in kit.leaf:
			var i = MeshInstance3D.new(); var sm = SphereMesh.new(); sm.radius = l[3]; sm.height = l[3] * 1.7; i.mesh = sm; i.position = Vector3(l[0], l[1], l[2]); var mt = StandardMaterial3D.new(); mt.albedo_color = Color("5fa84a") if randi() % 2 else Color("78c05a"); mt.roughness = 1; i.material_override = mt; h.add_child(i)
		var lo = maxf(bb.position.y, -0.6); var top = bb.end.y; if q[1] == "gianttree": top = 33
		var mid = Vector3(bb.get_center().x, (lo + top) / 2, bb.get_center().z); var b = Basis(Vector3.UP, .62) * Basis(Vector3.RIGHT, -.42); c.basis = b; c.position = mid + b.z * 200; c.size = maxf(top - lo + bb.size.z * .35, (bb.size.x if q[1] != "gianttree" else 24.0) * 1.12) * 1.06
		for f in 4: await process_frame
		await RenderingServer.frame_post_draw; var im = vp.get_texture().get_image(); im = im.get_region(im.get_used_rect()); var z = 230.0 / maxi(im.get_width(), im.get_height()); im.resize(int(im.get_width() * z), int(im.get_height() * z), Image.INTERPOLATE_LANCZOS); im.save_png("res://art2d/land_%s.png" % q[0]); h.queue_free()
	quit()
