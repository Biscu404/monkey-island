extends RefCounted
## Slow parts of the island are sent when they change: a player who only gets the changes must end up with the same
## island as the host, and what goes out 20 times a second must fit in one packet. Run by selftest.gd.

const World = preload("res://scripts/world.gd")
const Parts = preload("res://scripts/island_parts.gd")
const T = preload("res://scripts/tune.gd")
const SAVE := "user://selftest_parts.save"
const PACKET := 1392

var t
var w
var there: RefCounted   # the player's side
var sent := 0           # bytes of changes sent


func run(selftest) -> void:
	t = selftest
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = "small"
	w.save_path = SAVE
	t.root.add_child(w)
	w.set_physics_process(false)
	for i in 7:
		w._join_player(0, "Friend%d" % i)
	there = Parts.new()
	w.parts.changes(w.S)
	there.take(Parts.unpack(Parts.pack(Parts.all(w.S))), true)
	_same("on joining")
	_a_day()
	_quiet()
	_one_packet()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


func _send() -> void:
	var news: Dictionary = w.parts.changes(w.S)
	if not news.is_empty():
		var bytes := Parts.pack(news)
		sent += bytes.size()
		there.take(Parts.unpack(bytes), false)


## The state as the player has it, against the host's.
func _same(when: String) -> void:
	var state: Dictionary = bytes_to_var(w.snapshot().decompress_dynamic(-1, FileAccess.COMPRESSION_DEFLATE))
	there.fill(state)
	var wrong: Array = []
	for part in Parts.LISTS + Parts.TABLES:
		if part == "stock":
			for key in w.S.stock:
				if int(state.stock.get(key, -1.0) + 0.0001) != int(w.S.stock[key] + 0.0001):
					wrong.append(key)
		elif part == "builds":
			for i in w.S.builds.size():
				var a: Dictionary = w.S.builds[i].duplicate()
				var b: Dictionary = state.builds[i].duplicate() if i < state.builds.size() else {"fuel": -INF}
				if absf(a.fuel - b.fuel) > T.PART_FUEL_STEP or (a.fuel > 0.0) != (b.fuel > 0.0):
					wrong.append("fuel")
				a.erase("fuel")
				b.erase("fuel")
				if a != b:
					wrong.append(part)
			if state.builds.size() != w.S.builds.size():
				wrong.append(part)
		elif state[part] != w.S.get(part, [] if part in Parts.LISTS else {}):
			wrong.append(part)
	for nm in w.S.players:
		for k in Parts.BOOK:
			if state.players[nm][k] != w.S.players[nm][k]:
				wrong.append("%s of %s" % [k, nm])
	t.check(wrong.is_empty(), "parts: a player has the host's island %s %s" % [when, wrong])


func _build(kind: String) -> Dictionary:
	var b := {"id": w.S.next_id, "kind": kind, "pos": w.map.test_ground, "owner": "Ann", "cost": {"branch": 3}, "need": {}, "paid": 0,
		"placed": w.S.time, "done": true, "fuel": 7000.0 if kind == "campfire" else 0.0, "out": false}
	w.S.next_id += 1
	w.S.builds.append(b)
	return b


func _a_day() -> void:
	var fire := _build("campfire")
	var wall := _build("leaf_wall")
	w.S.stashes.append({"id": 90001, "kind": "leaf_stash", "pos": Vector2.ZERO, "owner": "Ann", "items": []})
	w._drop_at(w.map.test_ground, w._new_item("stone"))
	w._drop_at(w.map.test_ground, w._new_item("branch"))
	w.S.picked[Vector2i(5, 6)] = w.S.time
	w.S.players["Ann"].known["vine"] = true
	_send()
	_same("after things were built, dropped, picked and learned")
	w.S.stashes[0].items.append(w._new_item("berries"))   # deep inside an entry
	w.S.ground.remove_at(w.S.ground.size() - 2)
	wall["burn"] = 20.0
	w.S.picked.erase(Vector2i(5, 6))
	_send()
	_same("after a stash was filled, an item taken and a spot grew back")
	w._burn(3000.0)
	_send()
	_same("with a fire half burned down")
	w._burn(5000.0)
	w.S.builds.erase(wall)
	_send()
	t.check(fire.out, "parts: (the fire is out)")
	_same("with the fire out and a wall gone")
	w.S.ground.clear()
	w.S.bags["x"] = true
	_send()
	_same("with the ground cleared")


## A burning fire and filling pools change in every step, but there is nothing to tell.
func _quiet() -> void:
	_build("campfire").fuel = 2001.0
	_send()
	sent = 0
	for i in 60:
		w._burn(0.05)   # real seconds: 20 updates a second
		_send()
	t.check(sent < 400, "parts: a fire burning quietly costs next to nothing (%d bytes in 3 s)" % sent)


## A well-used island with 8 people, each with a full notebook.
func _one_packet() -> void:
	for i in 300:
		w.S.picked[Vector2i(randi_range(-9000, 9000), randi_range(-9000, 9000))] = w.S.time
	for i in 40:
		_build("log_wall")
		w._drop_at(w.map.test_ground + Vector2(i * 7, 0), w._new_item("stone"))
	for p in w.S.players.values():
		for k in T.ITEMS:
			p.known[k] = true
		p.pos = Vector2(randf() * 5000.0, randf() * 5000.0)
		p.input = Vector2.from_angle(randf() * TAU)
		p.aim = p.input
		p.hunger = randf() * 100.0
		p.thirst = randf() * 100.0
		p.slots[0] = w._new_item("stone")
	var size: int = w.snapshot().size()
	t.check(size <= PACKET, "parts: with 8 people the 20-a-second update fits in one packet (%d of %d bytes)" % [size, PACKET])
