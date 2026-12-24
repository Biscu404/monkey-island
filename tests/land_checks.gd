extends RefCounted
## Nobody waits for land: a square is slow to work out (34 ms on average, 470 at worst), so neither a player's screen
## nor the server's step may do it on the spot because somebody walks about far away. Run by selftest.gd.

const World = preload("res://scripts/world.gd")
const T = preload("res://scripts/tune.gd")
const SAVE := "user://selftest_land.save"
const DT := 1.0 / 60.0

var t
var w
var known := {}      # the squares other checks had worked out, put back at the end


func run(selftest) -> void:
	t = selftest
	await _open(false)
	_far_friend()
	await _open(true)
	_server_walk()
	w.map.decor.finish()
	w.map.decor.cells.merge(known, true)
	w.queue_free()
	await t.process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


func _open(server: bool) -> void:
	if w != null:
		w.queue_free()
		await t.process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	w = World.new()
	w.island_id = "sector1"
	if server:
		w.setup_server(SAVE, 0.0)
	else:
		w.setup(true, "Ann", false)
		w.save_path = SAVE
	t.root.add_child(w)
	w.set_physics_process(false)
	w.set_process(false)
	w.map.decor.finish()
	if known.is_empty():
		known = w.map.decor.cells
	w.map.decor.cells = {}   # other checks may have looked at the whole island already
	w._join_player(0, "Bob")   # 0: nobody there to send anything to


## The middle of a square nobody has worked out yet, whose neighbour to the west is dry too, or INF.
func _new_ground() -> Vector2:
	var decor = w.map.decor
	var c: float = decor.CELL
	var box: Rect2 = w.map._entry(w.map.sector).rect
	for y in range(int(box.position.y / c) + 2, int(box.end.y / c) - 2):
		for x in range(int(box.position.x / c) + 3, int(box.end.x / c) - 2):
			var at := (Vector2(x, y) + Vector2(0.5, 0.5)) * c
			var free := at.distance_to(w.S.players["Bob"].pos) > 6000.0
			for dy in [-1, 0, 1]:
				for dx in [-2, -1, 0, 1]:
					var k := Vector2i(x + dx, y + dy)
					free = free and not decor.cells.has(k) and not decor._tasks.has(k)
			if free and w.map.natural_ground(at) and w.map.natural_ground(at - Vector2(c, 0)):
				return at
	return Vector2.INF


func _far_friend() -> void:
	var at := _new_ground()
	t.check(at != Vector2.INF, "land: found ground nobody has seen")
	var bob: Dictionary = w.S.players["Bob"]
	bob.pos = at
	for i in 5:
		w._process(DT)
		w._hidden_from_me("Bob")   # the name labels ask this too, for everyone
	t.check(not w.map.decor.cells.has(w.map.decor._cell_of(at)), "land: a friend far off my screen costs my screen nothing")
	w.disp["Bob"] = w.disp["Ann"] + Vector2(40, 0)
	w.cam.make_current()   # another check may have left its own camera on
	w.cam.position = w.disp["Ann"]
	w.cam.reset_smoothing()
	w.cam.force_update_scroll()
	t.check(w._view_rect().has_point(w.disp["Bob"]), "land: the camera is on me")
	t.check(not w._hidden_from_me("Bob") or w.map.decor.under_canopy(w.disp["Bob"] + Vector2(0, -16)), "land: a friend beside me is still seen")


func _server_walk() -> void:
	var decor = w.map.decor
	var at := _new_ground() - Vector2(decor.CELL, 0)
	var bob: Dictionary = w.S.players["Bob"]
	bob.pos = at
	bob.input = Vector2.RIGHT
	w._simulate(DT)   # arriving somewhere new may wait once
	_let_work_finish()
	var before: int = decor.waited
	for i in 150:
		bob.pos = at + Vector2(i * 10.0, 0)
		w._simulate(DT)
		_let_work_finish()   # a step here is far shorter than the walk it stands for
	t.check(decor.cells.has(decor._cell_of(bob.pos)), "land: the server worked out the land that was walked over")
	t.check(decor.waited == before, "land: the server never stops to work out land while somebody walks (waited %d times)" % (decor.waited - before))


func _let_work_finish() -> void:
	var decor = w.map.decor
	for k in decor._tasks:
		while not WorkerThreadPool.is_task_completed(decor._tasks[k]):
			OS.delay_msec(1)
