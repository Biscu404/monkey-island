extends SceneTree
const World = preload("res://scripts/world.gd")
const T = preload("res://scripts/tune.gd")
const SC := {"stone_sand": Vector2(19565, 48655), "three": Vector2(27474, 46644), "burnt": Vector2(44070, 57430)}
func _initialize() -> void:
	_go()
func _go() -> void:
	var only := ""
	for a in OS.get_cmdline_user_args():
		only = a
	root.size = Vector2i(3600, 2800)
	root.transparent_bg = true
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = "sector1"
	w.save_path = "user://shots_%s.save" % only
	root.add_child(w)
	w.set_physics_process(false)
	await process_frame
	w.S.time = T.DAY * 2.0 + 12.0 * 3600.0
	var c: Vector2 = SC[only]
	var p: Dictionary = w.S.players["Ann"]
	p.pos = w.map.near_walkable(c, 10.0)
	w.disp.clear()
	w.zoom_target = 1.0
	w.zoom_now = 1.0
	for i in 25:
		await process_frame
	w.set_process(false)
	for ch in w.get_children():
		if ch is CanvasLayer:
			ch.visible = false
	w.overlay.visible = false
	w.sky.dark.visible = false
	w.sky.haze.visible = false
	w.S.players.clear()
	w.disp.clear()
	w.seen.clear()
	w.cam.position_smoothing_enabled = false
	w.cam.position = c
	w.cam.offset = Vector2.ZERO
	w.cam.zoom = Vector2.ONE
	w.zoom_now = 1.0
	w.cam.force_update_scroll()
	w.roof_rect = Rect2(c - Vector2(2200, 1800), Vector2(4400, 3600))
	w.canopy_node.material.set_shader_parameter("radius", 0.0)
	await shoot(w, "today_" + only)
	RenderingServer.canvas_item_set_visible(w.map._ground_item, false)
	var dec = w.map.decor
	var a = dec.scenery
	for k in a._edges.keys():
		a._edges[k] = a._edges[k].filter(func(e): return not e[0].begins_with("grass_edge"))
	a._meshes.clear()
	for name in ["cells", "_cells", "cache"]:
		if name in dec:
			dec.get(name).clear()
	await shoot(w, "things_" + only)
	quit()
func shoot(w, n) -> void:
	for i in 6:
		w.queue_redraw()
		w.canopy_node.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	print(w.cam.get_screen_center_position(), w.cam.position, w.position, root.canvas_transform, w.get_canvas_transform(), ' ')
	print(n, im.get_size(), im.get_format())
	im.save_png("/home/user/w/%s.png" % n)
