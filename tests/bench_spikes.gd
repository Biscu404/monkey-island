extends SceneTree
## The worst frames of a session with two people walking about, and what each one was spent on. Not part of the checks.
## Run it with APPDATA pointing at an empty folder, so real saves are never touched.
##   godot --headless -s tests/bench_spikes.gd -- --as=host      your own island (add --screen 0 without --headless to draw)
##                                               --as=client    joined to a server: the island comes in as messages
##                                               --as=server    the always-on server: only its steps are timed
## --friend=far|near|none|asleep   --secs=60   --island=sector1   --spike=16 (ms worth a line)

const World = preload("res://scripts/world.gd")
const IslandMap = preload("res://scripts/island_map.gd")
const T = preload("res://scripts/tune.gd")
const SAVE := "user://bench_spikes.save"

var w
var mode := "host"
var friend := "far"
var secs := 60.0
var island := "sector1"
var spike := 16.0
var ways := {}          # name -> [points, how far along]
var state: Dictionary   # what the pretend server sends
var send_in := 0.0
var step_ms := 0.0
var built := 0
var steps: Array[float] = []


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var v := a.get_slice("=", 1)
		match a.get_slice("=", 0):
			"--as": mode = v
			"--friend": friend = v
			"--secs": secs = float(v)
			"--island": island = v
			"--spike": spike = float(v)
	seed(7)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	await _open()
	physics_frame.connect(_step)
	await _run()
	physics_frame.disconnect(_step)
	w.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	quit()


func _open() -> void:
	w = World.new()
	w.island_id = island
	if mode == "server":
		w.setup_server(SAVE, 10.0)
	else:
		w.setup(true, "Ann", false)
		w.save_path = SAVE
	root.add_child(w)
	await process_frame
	w.set_physics_process(false)
	w.set_process(false)
	if mode == "server":
		w._join_player(-1, "Ann")
	if friend != "none":
		w._join_player(0, "Bob")
		w.S.players["Bob"].asleep = friend == "asleep"
	var from: Vector2 = w.map.spawns[0]
	var far := from
	for th in w.map.usable:   # the friend starts at the usable thing furthest off
		if w.map.inside(th.stand) and from.distance_to(th.stand) > from.distance_to(far):
			far = th.stand
	ways["Ann"] = [_way(from, 1), 0.0]
	ways["Bob"] = [_way(far, 2) if friend != "near" else ways["Ann"][0], 0.0]
	for nm in ways:
		if ways[nm][0].size() < 300:
			push_error("%s has nowhere to walk from %s" % [nm, ways[nm][0][0]])
			quit(1)
	print("Ann and Bob start %d units apart" % from.distance_to(far))
	_walk(0.0)
	if mode == "client":   # the same island again as someone who joined sees it, with no land worked out yet
		state = w.S.duplicate(true)
		w.S = {}
		w.queue_free()
		await process_frame
		IslandMap._made.clear()
		w = World.new()
		w.island_id = island
		w.setup(false, "Ann", false)
		root.add_child(w)
		await process_frame
		w.set_physics_process(false)
		w.set_process(false)
		w.my_name = "Ann"
		w.cl_parts(w.Parts.pack(w.Parts.all(state)), true)
		w.cl_state(_packed())
	if mode != "server":
		w.cam.position = _players()["Ann"].pos
		w.cam.reset_smoothing()


## A long walk over dry ground, starting near `from`.
func _way(from: Vector2, salt: int) -> PackedVector2Array:
	var out := PackedVector2Array([w.map.near_walkable(from)])
	var rng := RandomNumberGenerator.new()
	rng.seed = salt
	var heading := rng.randf() * TAU
	for i in 4000:
		var next: Vector2 = out[-1] + Vector2.from_angle(heading) * 40.0
		if w.map.natural_ground(next) and w.map.inside(next):
			out.append(next)
			heading += rng.randf_range(-0.1, 0.1)
		else:
			heading += rng.randf_range(0.6, 2.4)
	return out


func _players() -> Dictionary:
	return state.players if mode == "client" and not state.is_empty() else w.S.players


func _walk(dt: float) -> void:
	for nm in ways:
		if not _players().has(nm):
			continue
		var p: Dictionary = _players()[nm]
		var way: Array = ways[nm]
		if not p.asleep:
			way[1] += T.MOVE_SPEED * dt
		var i: int = int(way[1] / 40.0) % (way[0].size() - 1)
		p.pos = way[0][i].lerp(way[0][i + 1], fmod(way[1], 40.0) / 40.0)
		p.input = way[0][i].direction_to(way[0][i + 1]) if not p.asleep else Vector2.ZERO
		p.hunger = 90.0
		p.thirst = 90.0


func _packed() -> PackedByteArray:
	var out := state.duplicate()
	for k in ["deck", "homes", "cut", "big", "burnt"] + w.Parts.LISTS + w.Parts.TABLES:
		out.erase(k)
	out.players = w.Parts.light(state.players)
	return var_to_bytes(out).compress(FileAccess.COMPRESSION_DEFLATE)


func _step() -> void:
	var dt := 1.0 / 60.0
	_walk(dt)
	var had: int = w.map.decor.cells.size()
	var t := Time.get_ticks_usec()
	if mode == "client":
		send_in -= dt
		if send_in <= 0.0:
			send_in = 1.0 / T.SNAPSHOT_HZ
			state.time += dt
			var bytes := _packed()
			t = Time.get_ticks_usec()
			w.cl_state(bytes)
	else:
		w._simulate(dt)
	var ms := (Time.get_ticks_usec() - t) / 1000.0
	step_ms += ms
	steps.append(ms)
	built += w.map.decor.cells.size() - had


func _run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0 if mode != "server" else 60
	for i in 120:   # settle: the first squares, pictures and meshes
		await process_frame
		w._process(1.0 / 60.0)
	steps.clear()
	var wall: Array[float] = []
	var began := Time.get_ticks_usec()
	var last := began
	while Time.get_ticks_usec() - began < secs * 1.0e6:
		step_ms = 0.0
		built = 0
		await process_frame   # the physics step ran just before this
		var decor = w.map.decor
		var known: Dictionary = decor._tasks.duplicate()
		var before: int = decor.cells.size()
		var t := Time.get_ticks_usec()
		w._process((t - last) / 1.0e6 if wall.size() else 1.0 / 60.0)
		var now := Time.get_ticks_usec()
		var frame_ms := (now - t) / 1000.0
		var taken := 0
		for k in known:
			taken += int(decor.cells.has(k))
		var here: int = decor.cells.size() - before - taken
		var total := (now - last) / 1000.0
		last = now
		wall.append(total)
		if total >= spike and mode != "server" or step_ms >= spike:
			print("SPIKE at %.1f s: %.0f ms (world step or message %.0f, before drawing %.0f, rest %.0f) | squares worked out on the spot: %d in the step, %d before drawing" % [
				(now - began) / 1.0e6, total, step_ms, frame_ms, total - step_ms - frame_ms, built, here])
	print("Ann walked %d units; %d squares of land known" % [ways["Ann"][1], w.map.decor.cells.size()])
	_report("steps" if mode != "client" else "messages", steps)
	if mode != "server":
		_report("frames", wall)


func _report(what: String, ms: Array[float]) -> void:
	var over := func(limit: float): return ms.filter(func(v): return v > limit).size()
	var sorted := ms.duplicate()
	sorted.sort()
	var sum := 0.0
	for v in sorted:
		sum += v
	print("WORST %s, friend %s, %s: %d in %.0f s, avg %.2f ms, p99 %.1f, worst %.0f | over 17 ms: %d, over 33: %d, over 100: %d" % [
		mode, friend, what, ms.size(), secs, sum / ms.size(), sorted[int(sorted.size() * 0.99)], sorted[-1],
		over.call(17.0), over.call(33.0), over.call(100.0)])
