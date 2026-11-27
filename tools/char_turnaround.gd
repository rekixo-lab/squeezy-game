extends SceneTree
## DEV TOOL (export mein nahi jaata). Character .glb ka turnaround: aage, side, peeche, side + ek mota (fat=1).
## GPU chahiye:
##   godot --path . --resolution 1600x700 --script tools/char_turnaround.gd -- res://models/hero_strongman.glb <out.png> [anim]

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var path: String = args[0]
	var out: String = args[1]
	var anim_name: String = args[2] if args.size() > 2 else ""
	var w := Node3D.new()
	root.add_child(w)
	var we := WorldEnvironment.new()
	we.environment = Look.environment()
	w.add_child(we)
	w.add_child(Look.sun())
	var yaws := [0.0, 90.0, 180.0, -90.0, 20.0]
	for i in yaws.size():
		var m: Node3D = load(path).instantiate()
		m.position = Vector3((i - 2) * 1.05, 0, 0)
		m.rotation_degrees.y = yaws[i]
		w.add_child(m)
		var ap: AnimationPlayer = m.find_child("AnimationPlayer", true, false)
		if ap and anim_name != "":
			ap.play(anim_name)
			ap.seek(0.5, true)
			ap.pause()
		# game jaisa: rang vertex colours mein (squeezy_man.gd _setup_materials jaisa)
		for mi0 in m.find_children("*", "MeshInstance3D", true, false):
			var mesh_i := mi0 as MeshInstance3D
			for si in mesh_i.mesh.get_surface_count():
				var src := mesh_i.mesh.surface_get_material(si)
				if src is StandardMaterial3D:
					var mat: StandardMaterial3D = src.duplicate()
					mat.vertex_color_use_as_albedo = mat.albedo_texture == null
					mat.vertex_color_is_srgb = false
					if mat.resource_name == "Glint":
						mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
					mesh_i.set_surface_override_material(si, mat)
		if i == 4:
			for mi in m.find_children("*", "MeshInstance3D", true, false):
				var idx: int = (mi as MeshInstance3D).find_blend_shape_by_name("fat")
				if idx >= 0:
					(mi as MeshInstance3D).set_blend_shape_value(idx, 1.0)
	var cam := Camera3D.new()
	cam.fov = 30
	w.add_child(cam)
	cam.look_at_from_position(Vector3(0, 1.0, 9.0), Vector3(0, 0.85, 0))
	_shot.call_deferred(out)


func _shot(out: String) -> void:
	await create_timer(0.8).timeout
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(out)
	print("[turnaround] ", out)
	quit()
