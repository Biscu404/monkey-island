extends SceneTree
## What the island update (20 a second) is made of on a played island with 8 people, and how often each part changes.
## Not part of the checks. APPDATA must point at an empty folder.
##   godot --headless -s tests/bench_update.gd

const World = preload("res://scripts/world.gd")
const T = preload("res://scripts/tune.gd")
const SAVE := "user://bench_update.save"


func _initialize() -> void:
	seed(7)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	var w = World.new()
	w.island_id = "sector1"
	w.setup_server(SAVE, 10.0)
	root.add_child(w)
	await process_frame
	w.set_physics_process(false)
	var start: Vector2 = w.map.spawns[0]
	for i in 8:
		var nm: String = w._join_player(-1 - i, "Player%d" % i)
		var p: Dictionary = w.S.players[nm]
		p.pos = w.map.near_walkable(start + Vector2(i * 60, 0))
		for k in ["branch", "stone", "vine", "palm_leaf", "flint", "log"]:
			p.known[k] = true
		p.slots[0] = w._new_item("branch")
	for i in 300:   # what a few evenings leave behind
		w.S.picked[Vector2i(randi_range(-20000, 20000), randi_range(-20000, 20000))] = w.S.time - randf() * 80000.0
	var kinds := ["campfire", "leaf_wall", "log_wall", "crafting_table"]
	for i in 40:
		w.S.builds.append({"id": w.S.next_id, "kind": kinds[i % 4], "pos": (start + Vector2(i % 8 * 80, i / 8 * 80)).round(),
			"owner": "Player0", "cost": {"branch": 3}, "need": {}, "paid": 2, "placed": w.S.time, "done": true, "fuel": 50000.0, "out": i > 3})
		w.S.next_id += 1
	for i in 40:
		w._drop_at(start + Vector2(randf() * 900, randf() * 900), w._new_item("stone"))
	var total: PackedByteArray = w.snapshot()
	print("UPDATE %d bytes = %d packets" % [total.size(), ceili(total.size() / 1392.0)])
	var last := {}
	var changes := {}
	for n in 60:   # three seconds
		for i in 3:
			for p in w.S.players.values():
				p.input = Vector2.from_angle(n * 0.1)
			w._simulate(1.0 / 60.0)
		for k in w.S:
			var h: int = hash(w.S[k])
			changes[k] = changes.get(k, 0) + int(last.has(k) and last[k] != h)
			last[k] = h
	var rows: Array = []
	for k in w.S:
		if not k in ["deck", "homes", "cut", "big", "burnt"]:
			rows.append([var_to_bytes(w.S[k]).compress(FileAccess.COMPRESSION_DEFLATE).size(), k, changes[k]])
	rows.sort_custom(func(a, b): return a[0] > b[0])
	for r in rows.slice(0, 12):
		print("  %5d bytes on its own  %-10s changed in %d of 59 updates" % [r[0], r[1], r[2]])
	var t := Time.get_ticks_usec()
	for i in 200:
		w.parts.changes(w.S)
	var look := Time.get_ticks_usec() - t
	t = Time.get_ticks_usec()
	for i in 200:
		w.snapshot()
	print("UPDATE looking for changes %.2f ms, packing the update %.2f ms, each 20 times a second" % [look / 200000.0, (Time.get_ticks_usec() - t) / 200000.0])
	w.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	quit()
