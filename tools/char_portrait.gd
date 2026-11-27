extends SceneTree
## DEV TOOL (export mein nahi jaata). Characters.LIST ke har character ki photo (transparent PNG)
## Character screen ke card ke liye: ui/v2/char_<id>.png. GPU chahiye:
##   godot --path . --script tools/char_portrait.gd

const SIZE := Vector2i(420, 560)
const FRAME_H := 2.05           # game units: sabse lamba character (choti/kaan samet) is unchai mein


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for c in Characters.LIST:
		await _render(c)
	quit()


func _render(c: Dictionary) -> void:
	var vp := SubViewport.new()
	vp.size = SIZE
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var env := Look.environment()
	env.background_mode = Environment.BG_CLEAR_COLOR      # transparent rahe (sky nahi)
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	vp.add_child(Look.sun())
	# aage se halki fill light, taaki chehra saaf dikhe
	var fill := OmniLight3D.new()
	fill.position = Vector3(0.6, 1.4, 2.4)
	fill.light_energy = 0.6
	fill.omni_range = 6.0
	vp.add_child(fill)

	var man := SqueezyMan.new()
	man.model_path = c.model
	man.pivot_height = float(c.pivot)
	man.auto_blink = false
	man.rotation_degrees.y = 0.0          # seedha saamne (front pose, Rahul)
	vp.add_child(man)
	man.play("idle")

	# Sab characters ek hi camera / zoom se (game wale size mein: model * scale), taaki card mein
	# sab ka size barabar dikhe (Rahul: panda/monkey/polar bear/alligator same size).
	man.scale = Vector3.ONE * float(c.scale)
	var h := FRAME_H
	var cam := Camera3D.new()
	cam.fov = 26.0
	vp.add_child(cam)
	var dist := h * 2.35
	cam.look_at_from_position(Vector3(0, h * 0.56, dist), Vector3(0, h * 0.5, 0))

	for i in 12:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	# NOTE: kinaare nahi kaat-te - sab photos ka frame same rahe (size barabar)
	var out := "res://ui/v2/char_%s.png" % c.id
	img.save_png(ProjectSettings.globalize_path(out))
	print("[portrait] ", out, " ", img.get_size())
	vp.queue_free()
