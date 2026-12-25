extends "res://tests/bench_perf.gd"
## Pictures of the night and what it costs. Not part of the checks. APPDATA on an empty folder, as bench_perf.
##   godot --screen 0 --fixed-fps 60 -s tests/night_shots.gd -- --shots=DIR     the four looks and the night cases
##   godot --screen 0 -s tests/night_shots.gd -- --cost                         frame times, 12 fires at 1920x1080

const LOOKS := {"sunrise": 300.0, "day": 2400.0, "sunset": 4500.0, "night": 5400.0}
const AT_DUSK := 4700.0   # the dearest moment: tint, haze and lights together


func _initialize() -> void:
	seed(7)
	island = "sector1"
	var cost := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots = a.get_slice("=", 1)
		elif a == "--cost":
			cost = true
		elif a.begins_with("--frames="):
			frames = int(a.get_slice("=", 1))
	root.size = Vector2i(1920, 1080)
	if cost:
		await _costs()
	else:
		await _pictures()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	quit()


func _costs() -> void:
	for round_ in 3:
		for c in [["no night (day)", 2400.0], ["night, 12 fires", 5400.0], ["dusk, haze and fires", AT_DUSK], ["sunrise, haze only", 300.0]]:
			current = "built"
			await _open("plain")
			var me: Dictionary = w.S.players["Ann"]
			for i in 12:
				_build("campfire", me.pos + Vector2.from_angle(TAU * i / 12.0) * (130.0 + 90.0 * (i % 2)))
			w._index_walls()
			w.S.sky = c[1]
			print("--- round ", round_ + 1, ": ", c[0])
			await _frame_costs(c[0])
			w.queue_free()
			await process_frame


func _spot(kind: String) -> Vector2:
	var map = w.map
	var beach: Vector2 = map.spawns[0]
	if kind == "sand":
		return beach
	if kind == "water":
		return map.near_walkable(map.thing("fish", 0).stand)
	if kind == "forest":
		return _place_for("forest")
	var box: Rect2 = map.bounds
	for y in range(4, 60):
		for x in range(4, 60):
			var p: Vector2 = box.position + box.size * Vector2(x, y) / 64.0
			var clear: bool = map.walkable(p) and not map.decor.under_canopy(p) and map.decor.trees_near(p, 260.0).is_empty()
			if clear and map.natural_ground(p) and p.distance_to(beach) > 900.0:
				var wet := false
				for i in 8:
					wet = wet or map.is_water(p + Vector2.from_angle(TAU * i / 8.0) * 300.0)
				if not wet:
					return p
	return beach


func _leafy() -> Vector2:
	var from: Vector2 = _place_for("forest")
	for r in range(0, 900, 40):
		for i in 16:
			var p := from + Vector2.from_angle(TAU * i / 16.0) * r
			if w.map.walkable(p) and w.map.decor.under_canopy(p + Vector2(0, -16)):
				return p
	return from


func _pictures() -> void:
	DirAccess.make_dir_recursive_absolute(shots)
	for place in ["grass", "sand", "water", "forest"]:
		for look in LOOKS:
			await _take("%s-%s" % [place, look], place, LOOKS[look])
	await _take("fire-night", "grass", 5400.0, ["fire"])
	await _take("leaves-night", "leaves", 5400.0)
	await _take("leaves-fire-night", "leaves", 5400.0, ["fire"])
	await _take("fight-night", "grass", 5400.0, ["fight"])
	await _take("dusk-half", "grass", 4650.0)


func _take(name: String, place: String, sky: float, extra: Array = []) -> void:
	current = place
	await _open("plain")
	var me: Dictionary = w.S.players["Ann"]
	me.pos = _leafy() if place == "leaves" else _spot(place)
	w.disp.clear()
	w.cam.position = me.pos
	w.cam.reset_smoothing()
	w.S.sky = sky
	w.clock = 30.0   # past the first moments' hint about the keys
	if "fire" in extra:
		_build("campfire", me.pos + Vector2(150, 40))
		w._index_walls()
	var other := {}
	if "fight" in extra:
		var nm: String = w._join_player(100, "Clay")
		other = w.S.players[nm]
		other.peer = 0
		other.pos = me.pos + Vector2(55, 0)
		other.aim = Vector2.LEFT
	for i in 90:
		if not other.is_empty():
			other.cs = "wind"
			other.cs_t = 0.3
			other.heavy = false
		_step(i)
		w.S.sky = sky
		if not other.is_empty():
			other.cs = "wind"
			other.cs_t = 0.3
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots.path_join(name + ".png"))
	print("shot ", name)
	w.queue_free()
	await process_frame
