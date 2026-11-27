extends SceneTree
## DEV TOOL (export mein nahi jaata). Saare fruits ya objects ek grid mein, game jaisi roshni ke saath,
## aur ek screenshot. GPU chahiye (headless nahi):
##   godot --path . --resolution 1400x1000 --script tools/object_gallery.gd -- <out.png> [fruits|objects]

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else "user://gallery.png"
	var which: String = args[1] if args.size() > 1 else "objects"
	var kinds: Array = []
	if which == "fruits":
		kinds = FruitFactory.KINDS.duplicate()
	else:
		for k in ObjectFactory.ORDER:
			if not FruitFactory.SKIN.has(k):
				kinds.append(k)

	var w := Node3D.new()
	root.add_child(w)
	var we := WorldEnvironment.new()
	we.environment = Look.environment()
	w.add_child(we)
	w.add_child(Look.sun())
	var floor_m := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(40, 40)
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.9, 0.88, 0.82)
	pm.material = fm
	floor_m.mesh = pm
	w.add_child(floor_m)

	var cols := 6 if kinds.size() > 20 else 5
	var rows := ceili(kinds.size() / float(cols))
	for i in kinds.size():
		var f := ObjectFactory.build(kinds[i])
		f.position = Vector3((i % cols - (cols - 1) / 2.0) * 1.8, 0, (i / cols - (rows - 1) / 2.0) * 1.9)
		f.rotation.y = -0.45      # saamne (+Z) camera ki taraf, thoda tircha
		w.add_child(f)
		var l := Label3D.new()
		l.text = kinds[i]
		l.font_size = 56
		l.pixel_size = 0.0045
		l.outline_size = 8
		l.position = f.position + Vector3(0, -0.02, 0.75)
		l.rotation_degrees = Vector3(-60, 0, 0)
		w.add_child(l)
	var cam := Camera3D.new()
	cam.fov = 40
	w.add_child(cam)
	var dist := 3.0 + rows * 1.55
	cam.look_at_from_position(Vector3(0, dist * 0.62, dist * 0.85), Vector3(0, 0.2, 0.4))
	_shot.call_deferred(out)


func _shot(out: String) -> void:
	await create_timer(0.8).timeout
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(out)
	print("[gallery] ", out)
	quit()
