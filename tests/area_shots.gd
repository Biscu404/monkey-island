extends SceneTree
## Pictures of the eleven areas and a few game views, for looking at. Not part of the checks.
##   godot --screen 0 -s tests/area_shots.gd -- --out=C:/folder

const World = preload("res://scripts/world.gd")
const T = preload("res://scripts/tune.gd")
const Forests = preload("res://scripts/islands/forest_data.gd")
const Areas = preload("res://scripts/islands/areas.gd")


func _initialize() -> void:
	_go()


func _go() -> void:
	var out := "user://"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
	var w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = "sector1"
	w.save_path = "user://shots.save"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://shots.save"))
	root.add_child(w)
	w.set_physics_process(false)
	await process_frame
	w.S.time = T.DAY * 2.0 + 12.0 * 3600.0
	var map = w.map
	var p: Dictionary = w.S.players["Ann"]
	var places: Array = []
	for i in Areas.NAMES.size():
		var sum := Vector2.ZERO
		var cells: Array = []
		for y in Areas.ROWS.size():
			for x in Areas.ROWS[0].length():
				if Areas.ROWS[y].unicode_at(x) - 97 == i:
					var at: Vector2 = (Areas.ORIGIN + Vector2(x + 0.5, y + 0.5) * Areas.PIXEL) * map.scale
					cells.append(at)
					sum += at
		var middle: Vector2 = sum / cells.size()
		cells.sort_custom(func(a, b): return a.distance_squared_to(middle) < b.distance_squared_to(middle))
		places.append([Areas.NAMES[i], cells[0]])
	places.append(["burnt", Vector2(11300, 14470) * map.scale])
	var seen := {}
	for e in Forests.FORESTS:
		if seen.has(e[1]):
			continue
		seen[e[1]] = true
		var c := Vector2.ZERO
		for k in range(0, e[2].size(), 2):
			c += Vector2(e[2][k], e[2][k + 1])
		places.append(["forest_%s" % str(e[1]), c / (e[2].size() / 2) * map.scale])
	places.append(["border", Vector2(9300, 11500) * map.scale])
	places.append(["start_lake", map.spawns[4]])
	for place in places:
		p.pos = map.near_walkable(place[1], 10.0)
		w.disp.clear()
		for i in 40:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s.png" % [out, String(place[0]).replace(" ", "_")])
		print("shot ", place[0])
	quit()
