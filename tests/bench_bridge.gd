extends SceneTree
## Thousands of plank tiles with a crowd of bots on them: what does it cost? Not part of the checks.
##   godot --headless -s tests/bench_bridge.gd              sim, snapshot, join and save costs
##   godot --screen 0 -s tests/bench_bridge.gd -- --draw    frame times on screen (opens a window)

const World = preload("res://scripts/world.gd")
const Bridge = preload("res://scripts/bridge.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://bench_bridge.save"
const BOTS := 30
const TICKS := 600

var w


func _initialize() -> void:
	var draw := "--draw" in OS.get_cmdline_user_args()
	w = World.new()
	w.setup(true, "Ann", false)
	w.save_path = SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	root.add_child(w)
	w.set_physics_process(false)
	await process_frame
	for i in BOTS - 1:
		w._join_player(100 + i, "Bot%d" % i)
		w.S.players["Bot%d" % i].peer = 0
	for n in [0, 2000, 8000]:
		var home: Vector2 = w.S.players["Ann"].pos
		_lay(n, home)
		if draw:
			await _frames(n, home)
		else:
			_costs(n, home)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	quit()


## `n` tiles in a block round `home`, over whatever is there (sea gets a support every few squares).
func _lay(n: int, home: Vector2) -> void:
	w.deck.clear()
	var side := int(ceil(sqrt(n)))
	var first := Bridge.cell(home) - Vector2i(side, side) / 2
	for i in n:
		var c := first + Vector2i(i % side, i / side)
		w.deck[c] = Bridge.SUPPORT if i % (T.BRIDGE_SPAN + 1) == 0 else Bridge.PLANK


func _costs(n: int, home: Vector2) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var bots: Array = w.S.players.values()
	for p in bots:
		p.pos = home
		p.asleep = false
	var sim := 0
	var worst := 0
	for k in TICKS:
		if k % 30 == 0:
			for p in bots:
				p.input = Vector2.from_angle(rng.randf() * TAU)
		var t := Time.get_ticks_usec()
		for p in bots:
			w._tick_player(p, 1.0 / 60.0, 1.0 / 60.0)
		var took := Time.get_ticks_usec() - t
		sim += took
		worst = maxi(worst, took)
	var t := Time.get_ticks_usec()
	var snap: PackedByteArray = w.snapshot()
	var snap_us := Time.get_ticks_usec() - t
	t = Time.get_ticks_usec()
	var join: PackedInt32Array = w.deck_packed()
	var join_us := Time.get_ticks_usec() - t
	t = Time.get_ticks_usec()
	w._save()
	var save_us := Time.get_ticks_usec() - t
	var mid := Bridge.cell(home)
	t = Time.get_ticks_usec()
	for i in 1000:
		Bridge.place_error(w, Bridge.PLANK, mid + Vector2i(i % 90, i % 70))
		Bridge.break_error(w, mid + Vector2i(i % 40, i % 30))
	var check_us := (Time.get_ticks_usec() - t) / 1000.0
	print("%5d tiles, %d bots: tick %.2f ms (worst %.2f) | snapshot %d bytes %.2f ms | join %d bytes %.2f ms | save %d bytes %.1f ms | place+break check %.0f us" % [
		n, bots.size(), sim / 1000.0 / TICKS, worst / 1000.0, snap.size(), snap_us / 1000.0, join.size() * 4, join_us / 1000.0,
		FileAccess.get_file_as_bytes(SAVE).size(), save_us / 1000.0, check_us])


func _frames(n: int, home: Vector2) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	w.S.players["Ann"].pos = home
	for zoom in [1.5, 0.71]:
		w.zoom_now = zoom
		w.zoom_target = zoom
		for i in 60:
			await process_frame
		var t := Time.get_ticks_usec()
		for i in 240:
			await process_frame
		print("%5d tiles, zoom %.2f: frame %.2f ms, %d draw calls" % [n, zoom, (Time.get_ticks_usec() - t) / 1000.0 / 240,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
