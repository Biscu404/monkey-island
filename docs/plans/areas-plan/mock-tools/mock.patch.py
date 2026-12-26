# throwaway: many shots in one run, no HUD, drawing off while waiting
p='/home/user/monkey-island/scripts/main.gd'
s=open(p).read()
a=s.index('func _screenshot_later'); b=s.index('# ---------------------------------------------------------------------',a)
s=s[:a]+'''func _screenshot_later(path: String) -> void:
	var spots := OS.get_environment("SPOTS")
	RenderingServer.render_loop_enabled = false
	await get_tree().create_timer(2.0).timeout
	var w = world
	w.ui_layer().hide()
	for e in spots.split(";", false):
		var n := e.get_slice(":", 0)
		var xy := e.get_slice(":", 1).split(",")
		var me = w._player_of(1)
		me.pos = w.map.near_walkable(Vector2(float(xy[0]), float(xy[1])) * w.map.scale)
		w.disp[w.my_name] = me.pos
		var z := OS.get_environment("ZOOM")
		if z != "":
			w._set_zoom(float(z))
		await get_tree().create_timer(2.5).timeout
		RenderingServer.render_loop_enabled = true
		for i in 6:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(path + n + ".png")
		RenderingServer.render_loop_enabled = false
	print("[mi] shots done")
	get_tree().quit()


'''+s[b:]
open(p,'w').write(s)
