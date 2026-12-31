extends SceneTree
## What a frame and a server step cost in set places. Not part of the checks.
## Run it with APPDATA pointing at an empty folder, so real saves are never touched.
##   godot --screen 0 -s tests/bench_perf.gd -- --island=sector1          frame times (opens a window)
##   godot --headless -s tests/bench_perf.gd -- --sim --island=sector1    server step times
##   godot --screen 0 --fixed-fps 60 -s tests/bench_perf.gd -- --shots=DIR   one picture per scene, to compare two builds
## Three places at a border between grounds: meet (three of them), stone (sand on stone), burnt. --zoom=1.5 picks the view.
## --scenes=forest,beach,fires,built,crowd,flags (40 drawn flags; compare with beach) roofs (100 roof panels) grass,grove,pale,pines   --frames=600

const World = preload("res://scripts/world.gd")
const Bridge = preload("res://scripts/bridge.gd")
const Animals = preload("res://scripts/animals.gd")
const Felling = preload("res://scripts/felling.gd")
const Fire = preload("res://scripts/fire.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://bench_perf.save"
const Home = preload("res://scripts/home.gd")
const CROWD := 12

var w
var island := "small"
var frames := 600
var shots := ""
var current := ""
var zoom := 0.0
var at_point := Vector2.ZERO
var hour := 12.0


func _initialize() -> void:
	seed(7)
	var scenes := ["forest", "beach", "fires", "built", "crowd"]
	var sim := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--island="):
			island = a.get_slice("=", 1)
		elif a.begins_with("--scenes="):
			scenes = Array(a.get_slice("=", 1).split(","))
		elif a.begins_with("--frames="):
			frames = int(a.get_slice("=", 1))
		elif a.begins_with("--shots="):
			shots = a.get_slice("=", 1)
		elif a.begins_with("--at="):      # with --scenes=at
			at_point = Vector2(float(a.get_slice("=", 1).get_slice(",", 0)), float(a.get_slice("=", 1).get_slice(",", 1)))
		elif a.begins_with("--hour="):
			hour = float(a.get_slice("=", 1))
		elif a.begins_with("--zoom="):
			zoom = float(a.get_slice("=", 1))
		elif a == "--sim":
			sim = true
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	for scene in scenes:
		current = scene
		await _open(scene)
		if scene == "tour":
			await _tour()
		elif sim:
			_sim_costs(scene)
		elif shots != "":
			await _shot(scene)
		else:
			await _frame_costs(scene)
		w.queue_free()
		await process_frame
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	quit()


func _open(scene: String) -> void:
	seed(7)
	w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = island
	w.save_path = SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	root.add_child(w)
	w.set_physics_process(false)   # stepped by hand, so the step can be timed and no key or mouse moves anyone
	await process_frame
	w.S.time = T.DAY * 2.0 + (0.0 if scene == "fires" else hour * 3600.0)
	var at := _place_for(scene)
	var me: Dictionary = w.S.players["Ann"]
	me.pos = at
	w.disp.clear()
	if scene == "fires":
		_fires(at)
	elif scene == "built":
		_built(at)
	elif scene == "crowd":
		_crowd(at)
	elif scene == "flags":
		_flags(at)
	elif scene == "roofs":
		_roofs(at)
	elif scene == "homes" or scene == "homes_off":
		_homes(at, scene == "homes")
	elif scene == "poses":
		_crowd(at)
		_poses()
	if hour == 0.0:
		w.S["sky"] = preload("res://scripts/night.gd").starts().night + 600.0
	if zoom > 0.0:
		w.zoom_target = zoom
		w.zoom_now = zoom
		me.admin_mode = zoom < T.ZOOM_OUT - 0.001   # further out is for admins
	w.cam.position = at
	w.cam.reset_smoothing()


## Forest: the spot with the most trees around it. Every other scene: the first beach spawn.
func _place_for(scene: String) -> Vector2:
	var beach: Vector2 = w.map.spawns[0]
	var borders := {"meet": Vector2(27474, 46644), "stone": Vector2(19565, 48655), "burnt": Vector2(44070, 57430)}
	if scene == "at":
		return at_point
	if borders.has(scene):
		return w.map.near_walkable(borders[scene])
	if scene == "grass":    # open grass of the Central Plain
		return w.map.near_walkable(Vector2(8199, 9202) * w.map.scale)
	if scene == "grove":
		return w.map.near_walkable(Vector2(7253, 12878) * w.map.scale)
	if scene == "pale":     # the densest spot of Pale Wood: pale trees of every size
		return w.map.near_walkable(Vector2(9166, 9632) * w.map.scale)
	if scene == "pines":    # ...and of The Pines
		return w.map.near_walkable(Vector2(11571, 12897) * w.map.scale)
	if scene != "forest" and scene != "walk" and scene != "trek":
		return beach
	var best := beach
	var most := -1
	var box: Rect2 = w.map.bounds
	for y in range(1, 24):
		for x in range(1, 24):
			var p: Vector2 = box.position + box.size * Vector2(x, y) / 24.0
			if not w.map.walkable(p):
				continue
			var n: int = w.map.decor.trees_near(p, 500.0).size()
			if n > most:
				most = n
				best = p
	return best


func _build(kind: String, at: Vector2) -> Dictionary:
	var b := {"id": w.S.next_id, "kind": kind, "pos": at.round(), "owner": "Ann", "cost": {}, "need": {}, "paid": 0,
		"placed": w.S.time, "done": true, "fuel": 1.0e9, "out": false}
	w.S.next_id += 1
	w.S.builds.append(b)
	return b


func _fires(at: Vector2) -> void:
	for i in 8:
		_build("campfire", at + Vector2.from_angle(TAU * i / 8.0) * 190.0)
	for i in 6:
		_build("leaf_wall", at + Vector2(-240 + i * 96, -130))["burn"] = 1.0e9
	w._index_walls()


func _built(at: Vector2) -> void:
	var kinds := ["leaf_wall", "log_wall", "campfire", "crafting_table", "sign"]
	for i in 150:
		_build(kinds[i % kinds.size()], at + Vector2((i % 15 - 7) * 80, (i / 15 - 5) * 70))
	var first := Bridge.cell(at) - Vector2i(30, 30)
	for i in 3600:
		var c := first + Vector2i(i % 60, i / 60)
		w.deck[c] = Bridge.PLANK
	w._index_walls()


## 100 roof panels side by side, a frame under every second one to hold them up.
func _roofs(at: Vector2) -> void:
	var first := (at / T.WALL_SIZE).round() * T.WALL_SIZE - Vector2(10, 10) * T.WALL_SIZE
	for i in 100:
		var spot := first + Vector2(i % 10, i / 10) * T.WALL_SIZE * 2.0
		_build("hut_roof", spot)
		_build("frame", spot + Vector2.ONE * T.WALL_SIZE * 0.5)
	w._index_walls()


## Five homes of 40 builds each, everyone's fire burning. "homes_off" is the same with the switch off.
func _homes(at: Vector2, on: bool) -> void:
	w.S.building = "new" if on else "old"
	var kinds := ["seat", "mat", "bed", "crafting_table", "leaf_wall", "leaf_wall", "frame", "sign"]
	for h in 5:
		var mid := at + Vector2((h - 2) * 340.0, 0)
		_build("campfire", mid)
		for i in 39:
			_build(kinds[i % kinds.size()], mid + Vector2((i % 8 - 4) * 34, (i / 8 - 2) * 40 + 18))
	w._index_walls()


## 40 flags, each with its own drawing and a few with cut shapes, all on one screen.
func _flags(at: Vector2) -> void:
	for i in 40:
		var b := {"id": w.S.next_id, "kind": "flag", "pos": at + Vector2((i % 8 - 4) * 84, (i / 8 - 1) * 120), "owner": "Ann", "cost": {}, "need": {},
			"done": true, "fuel": 0.0, "out": false, "paid": 0, "placed": w.S.time, "cloth": w.S.next_id + 1, "rev": 1, "sealed": i % 5 == 0}
		w.S.next_id += 2
		w.S.builds.append(b)
		var pic = w.drawing._picture("cloth:%d" % b.cloth)
		for n in 6:
			pic.stroke(Vector2i((i * 7 + n * 11) % 60, (n * 13 + i) % 40), Vector2i((i * 3 + n * 17) % 60, (n * 5 + i * 9) % 40), 3, 1 + n % 2, 9999)
		if i % 3 == 0:   # a swallowtail
			pic.cut(pic.cut_along(PackedVector2Array([Vector2(66, 6), Vector2(48, 22), Vector2(66, 38)])).cut)


func _crowd(at: Vector2) -> void:
	for i in CROWD - 1:
		var nm: String = w._join_player(100 + i, "Bot%d" % i)
		var p: Dictionary = w.S.players[nm]
		p.peer = 0
		p.pos = w.map.near_walkable(at + Vector2((i % 4 - 2) * 70 + 35, (i / 4 - 1) * 80))


## One step of the world, with everyone walking in small circles.
func _step(n: int) -> void:
	if current == "trek":   # a long straight walk into new ground: what loading it costs
		w.S.players["Ann"].input = Vector2(1.0, 0.25).normalized() if n < 900 else Vector2(0.2, 1.0).normalized()
	if current == "walk":   # the screen moves, plants are brushed past, and half way some trees are gone
		var me: Dictionary = w.S.players["Ann"]
		me.input = Vector2(1.0, 0.4).normalized()
		if n == 100:
			for tree in w.map.decor.trees_near(me.pos, 420.0):
				w.set_cut(tree.key, w.S.time, tree.giant)
	var i := 0
	for p in w.S.players.values():
		if p.name != "Ann":
			p.input = Vector2.from_angle(n * 0.03 + i)
		p.hunger = 90.0
		p.thirst = 90.0
		i += 1
	w._simulate(1.0 / 60.0)


func _frame_costs(scene: String) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var vp := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	var marks := {}
	var pre := func(): marks["pre"] = Time.get_ticks_usec()
	var post := func(): marks["post"] = Time.get_ticks_usec()
	RenderingServer.frame_pre_draw.connect(pre)
	RenderingServer.frame_post_draw.connect(post)
	for i in 90:
		_step(i)
		await process_frame
	var wall: Array[float] = []
	var step := 0.0
	var script := 0.0
	var draw := 0.0
	var gpu := 0.0
	var calls := 0
	var items := 0
	var last := Time.get_ticks_usec()
	var began := 0
	var seen_us := {}
	if ResourceLoader.exists("res://scripts/prof.gd"):
		load("res://scripts/prof.gd").acc.clear()
	for i in frames:
		var t := Time.get_ticks_usec()
		_step(i)
		step += Time.get_ticks_usec() - t
		began = Time.get_ticks_usec()
		await process_frame
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		wall.append((now - last) / 1000.0)
		last = now
		if ResourceLoader.exists("res://scripts/prof.gd"):
			var acc_now: Dictionary = load("res://scripts/prof.gd").acc
			if wall[-1] > 12.0:
				var parts: Array = []
				for key in acc_now:
					var d: int = acc_now[key][0] - seen_us.get(key, 0)
					if d > 2000:
						parts.append("%s %.1f" % [key, d / 1000.0])
				print("SPIKE %s frame %d: %.1f ms | %s | mouse %s me %s" % [scene, i, wall[-1], ", ".join(parts), w.get_global_mouse_position() - w.S.players["Ann"].pos, w.S.players["Ann"].pos])
			for key in acc_now:
				seen_us[key] = acc_now[key][0]
		script += marks.get("pre", began) - began
		draw += marks.get("post", 0) - marks.get("pre", 0)
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
		calls += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		items += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)
	RenderingServer.frame_pre_draw.disconnect(pre)
	RenderingServer.frame_post_draw.disconnect(post)
	var sorted := wall.duplicate()
	sorted.sort()
	var sum := 0.0
	for v in sorted:
		sum += v
	print("FRAME %s %s: avg %.2f ms, median %.2f, p95 %.2f, worst %.1f | step %.2f, scripts %.2f, render %.2f, gpu %.2f | %d calls, %d objects" % [
		island, scene, sum / frames, sorted[frames / 2], sorted[int(frames * 0.95)], sorted[-1], step / 1000.0 / frames,
		script / 1000.0 / frames, draw / 1000.0 / frames, gpu / frames, calls / frames, items / frames])
	if ResourceLoader.exists("res://scripts/prof.gd"):
		var acc: Dictionary = load("res://scripts/prof.gd").acc
		var keys := acc.keys()
		keys.sort_custom(func(a, b): return acc[a][0] > acc[b][0])
		for key in keys.slice(0, 24):
			print("PART %s: %.3f ms/frame, %.1f calls/frame" % [key, acc[key][0] / 1000.0 / frames, float(acc[key][1]) / frames])


func _timed(acc: Dictionary, key: String, f: Callable) -> void:
	var t := Time.get_ticks_usec()
	f.call()
	acc[key] = acc.get(key, 0) + Time.get_ticks_usec() - t


## The server's step, part by part, then the whole of what it does.
func _sim_costs(scene: String) -> void:
	var dt := 1.0 / 60.0
	for i in 60:
		_step(i)
	var acc := {}
	var n := 1200
	for i in n:
		var k := 0
		for p in w.S.players.values():
			p.input = Vector2.from_angle(i * 0.03 + k)
			p.hunger = 90.0
			p.thirst = 90.0
			k += 1
		_timed(acc, "players", func():
			for p in w.S.players.values():
				w._tick_player(p, dt, dt))
		_timed(acc, "grow", func(): w._grow(dt))
		_timed(acc, "animals", func(): Animals.tick(w, dt, dt))
		_timed(acc, "burn", func(): w._burn(dt))
		_timed(acc, "felling", func(): Felling.tick(w, dt))
		_timed(acc, "fire", func(): Fire.tick(w, dt))
		_timed(acc, "drawing", func(): w.drawing.tick())
		if i % 60 == 0:
			_timed(acc, "homes (1/s)", func(): Home.tick(w))
		if i % 60 == 0:
			_timed(acc, "spoil (1/s)", func(): w._spoil())
		if i % 3 == 0:
			_timed(acc, "snapshot (20/s)", func(): w.snapshot())
			_timed(acc, "animal views (20/s)", func():
				for p in w.S.players.values():
					Animals.view(w, p.pos))
		if i % 600 == 0:
			_timed(acc, "save", func(): w._save())
	var parts: Array = []
	var total := 0
	for key in acc:
		total += acc[key]
		var times: int = n / 60 if key.ends_with("(1/s)") else (n / 3 if "20/s" in key else (n / 600 if key == "save" else n))
		parts.append("%s %.3f" % [key, acc[key] / 1000.0 / times])
	print("SIM %s %s (%d players): %.3f ms a step on average | each time it runs, ms: %s | snapshot %d bytes" % [
		island, scene, w.S.players.size(), total / 1000.0 / n, ", ".join(parts), w.snapshot().size()])


func _shot(scene: String) -> void:
	for i in 150:
		_step(i)
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots.path_join("%s-%s.png" % [island, scene]))
	print("shot ", island, " ", scene)


## Everyone in a different way of lying, standing and facing, so a change to how people are drawn shows.
func _poses() -> void:
	var i := 0
	for p in w.S.players.values():
		if p.name == "Ann":
			continue
		p.face = -1.0 if i % 2 else 1.0
		p.asleep = i % 6 == 1
		p.down = i % 6 == 2 or i % 6 == 3
		p.hurt = 0.2 if i % 6 >= 3 else 0.0
		i += 1
	w.S.corpses.append({"pos": w.S.players["Ann"].pos + Vector2(60, 90), "color": Color.ORANGE, "name": "Old", "died": w.S.time})


## Pictures from places all over the island (with --shots), so whatever is left out at the screen's edge shows.
func _tour() -> void:
	var box: Rect2 = w.map.bounds
	var places: Array = []
	for y in range(1, 9):
		for x in range(1, 9):
			var p: Vector2 = box.position + box.size * Vector2(x, y) / 9.0
			if w.map.walkable(p):
				places.append(p)
	for th in w.map.things:
		places.append(w.map.near_walkable(th.pos + Vector2(380, 230)))
		places.append(w.map.near_walkable(th.pos + Vector2(-390, -190)))
	for i in mini(places.size(), 40):
		var me: Dictionary = w.S.players["Ann"]
		me.pos = places[i * places.size() / mini(places.size(), 40)]
		w.disp.clear()
		w.cam.position = me.pos
		w.cam.reset_smoothing()
		for n in 12:
			_step(n)
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(shots.path_join("%s-tour-%02d.png" % [island, i]))
