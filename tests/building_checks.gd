extends RefCounted
## The new building system, step 1 (scripts/building.gd): the switch, the wheel, the frame and the three walls it
## can become, upgrading, breaking, calling off, burning and saving. Run by selftest.gd, on the small test island.

const World = preload("res://scripts/world.gd")
const T = preload("res://scripts/tune.gd")
const Craft = preload("res://scripts/craft.gd")
const Wheel = preload("res://scripts/wheel.gd")
const Fire = preload("res://scripts/fire.gd")
const Building = preload("res://scripts/building.gd")

const SAVE := "user://selftest_building.save"

var t
var w
var ann: Dictionary   # the host
var bob: Dictionary   # a normal player


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	w = World.new()
	w.setup(true, "Ann", false)
	w.island_id = "small"
	w.save_path = SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	t.root.add_child(w)
	w.set_physics_process(false)
	w._join_player(62, "Bob")
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	_switch()
	_wheel()
	_frame()
	_skins()
	_owner_and_points()
	_upgrade()
	_break_and_call_off()
	_burning()
	_places()
	_saving()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


# --- helpers ---------------------------------------------------------------------

func _reset(mode := "new") -> void:
	w.S.builds.clear()
	w.S.corpses.clear()
	w.S.stashes.clear()
	w.S.ground.clear()
	w.map.walls.clear()
	w.S.building = mode
	for p in [ann, bob]:
		p.slots = [null, null]
		p.sel = 0
		p.act = ""
		p.cs = ""
		p.down = false
		p.asleep = false
		p.known = {}
		p.made = {}
		p.pos = w.map.test_ground
		w.points[p.name] = 40
		w.paid[p.name] = T.SURVIVOR_MAX
	bob.pos = w.map.test_ground + Vector2(0, 120)
	w.set_ap(true, 6)


## A finished build of `kind` beside Ann, made directly.
func _made(kind: String, cost: Dictionary, owner := "Ann") -> Dictionary:
	var b := {"id": w.S.next_id, "kind": kind, "pos": w.snap_build(kind, ann.pos + Vector2(40, 0)), "owner": owner,
		"cost": cost.duplicate(), "need": {}, "paid": 0, "placed": w.S.time, "done": true, "fuel": 0.0, "out": false}
	w.S.next_id += 1
	w.S.builds.append(b)
	w._index_walls()
	return b


func _new_frame() -> Dictionary:
	return _made("frame", {"branch": 2})


## `p` takes one `kind` into the selected slot and runs what E does at `b`. Returns the act that started.
func _put(b: Dictionary, kind: String, p: Dictionary = {}) -> String:
	if p.is_empty():
		p = ann
	p.slots[0] = w._new_item(kind)
	p.sel = 0
	return _press(b, p)


func _press(b: Dictionary, p: Dictionary = {}) -> String:
	if p.is_empty():
		p = ann
	p.pos = b.pos + Vector2(-30, 0)
	w._use_build(p, b)
	var act: String = p.act
	if act != "":
		w._finish(p)
	return act


func _wall(b: Dictionary, parts: Array) -> void:
	for k in parts:
		_put(b, k)


## What lies on the ground, {kind: how many}.
func _lying() -> Dictionary:
	var out := {}
	for g in w.S.ground:
		out[g.item.type] = out.get(g.item.type, 0) + 1
	return out


func _mark_cell(b: Dictionary) -> bool:
	return w.map.walls.has(Vector2i((b.pos / T.WALL_SIZE).floor()))


# --- the switch ------------------------------------------------------------------

func _switch() -> void:
	_reset("old")
	check(w._new_world().building == "old", "a new island has the switch off")
	bob.asleep = false
	w._on_debug(62, "building", "new")
	check(w.S.building == "old", "a player with no right to it can't throw the switch")
	w._on_debug(1, "mode", true)   # the host, as an admin
	w._on_debug(1, "building", "nonsense")
	check(w.S.building == "old", "only old and new are settings")
	w._on_debug(1, "building", "new")
	check(w.S.building == "new", "the host can")
	preload("res://scripts/debug.gd")._reset(w)
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	check(w.S.building == "new", "a reset island keeps the setting")
	w._on_debug(1, "building", "old")
	check(w.S.building == "old", "and it goes back")


func _wheel() -> void:
	_reset("old")
	check(Craft.wheel(w) == T.WHEEL, "switch off: the wheel is today's")
	ann.known = {"branch": true}
	ann.pos = w.map.test_ground
	w._on_build(1, "frame", ann.pos + Vector2(60, 0))
	check(w.S.builds.is_empty(), "switch off: no frame can be placed")
	w.S.building = "new"
	var groups: Array = Craft.wheel(w)
	var building: Array = groups.filter(func(g): return g.name == "Building")[0].ids
	check(building == ["frame", "plank_tile", "bridge_support"] and groups.size() == T.WHEEL.size(), "switch on: the frame takes the walls' place")
	w._on_build(1, "leaf_wall", ann.pos + Vector2(60, 0))
	w._on_build(1, "stone_wall", ann.pos + Vector2(60, 0))
	check(w.S.builds.is_empty(), "switch on: leaf and stone walls are not placed by themselves")
	var seven: Array = groups.duplicate()
	seven.append({"name": "Home", "ids": ["sign"]})
	var tabs: Array = Wheel.layout(Vector2(1280, 720), 0, seven).tabs
	check(tabs.all(func(r): return Rect2(0, 0, 1280, 720).encloses(r)), "seven groups fit on the screen")


# --- the frame and the walls -----------------------------------------------------

func _frame() -> void:
	_reset()
	ann.known = {"branch": true}
	w._on_build(1, "frame", ann.pos + Vector2(60, 0))
	var b: Dictionary = {} if w.S.builds.is_empty() else w.S.builds.back()
	check(b.get("kind", "") == "frame" and w.points["Ann"] == 39, "a frame outline costs 1 point")
	_put(b, "branch")
	_put(b, "branch")
	check(b.done and b.cost == {"branch": 2}, "two branches finish it")
	check(b.pos == w.snap_build("frame", b.pos) and not _mark_cell(b), "it sits on a wall square and doesn't block")
	check(w.place_error(ann, "frame", b.pos) != "", "no second frame in the same square")


func _skins() -> void:
	for cover in T.GROUPS.cover.items:
		for tie in T.GROUPS.tie.items:
			for first in [cover, tie]:
				_reset()
				var b := _new_frame()
				_put(b, first)
				var other: String = tie if first == cover else cover
				check(b.kind == "frame" and b.has("fit") and not _mark_cell(b), "%s starts a leaf wall, still walk-through" % first)
				_put(b, other)
				check(b.kind == "leaf_wall" and not b.has("fit") and b.cost == {"branch": 2, cover: 1, tie: 1} and _mark_cell(b), "%s + %s: a leaf wall holding just those" % [cover, tie])
	_reset()
	var b := _new_frame()
	_wall(b, ["log", "rope"])
	check(b.kind == "frame" and w.missing_text(b) == "log 1/2", "a started log wall says what is missing")
	_put(b, "log")
	check(b.kind == "log_wall" and b.cost == {"branch": 2, "log": 2, "rope": 1} and _mark_cell(b), "2 logs and a rope: a log wall")
	_reset()
	b = _new_frame()
	_wall(b, ["stone", "stone", "clay", "stone"])
	check(b.kind == "stone_wall" and b.cost == {"branch": 2, "stone": 3, "clay": 1} and _mark_cell(b), "3 stones and a clay: a stone wall")
	check(not Fire.burnable(w, b), "stone never burns")
	_reset()
	b = _new_frame()
	ann.slots = [w._new_item("stone"), w._new_item("log")]
	ann.sel = 0
	ann.slots[0] = w._new_item("berries")
	check(_press(b) == "" and not b.has("fit"), "only the selected thing starts something")
	_put(b, "vine")
	ann.slots = [w._new_item("berries"), w._new_item("moss")]
	ann.sel = 0
	_press(b)
	check(b.kind == "leaf_wall" and ann.slots[1] == null, "once started, any slot counts")
	# the last part waits while somebody stands there
	_reset()
	b = _new_frame()
	_put(b, "vine")
	bob.pos = b.pos
	_put(b, "moss")
	check(b.kind == "frame" and ann.slots[0] != null, "no wall is finished on top of somebody")
	# switch off: what is started can be finished, nothing new is started
	w.S.building = "old"
	bob.pos = w.map.test_ground + Vector2(0, 120)
	_put(b, "moss")
	check(b.kind == "leaf_wall", "switch off: a half-filled frame can still be finished")
	var empty := _new_frame()
	empty.pos += Vector2(0, 40)
	check(_put(empty, "log") == "" and not empty.has("fit"), "switch off: nothing new is started on a frame")


func _owner_and_points() -> void:
	_reset()
	var b := _new_frame()
	_put(b, "stone", bob)
	check(w.points["Bob"] == 38 and b.has("fit"), "whoever starts a stone wall pays its 2 points, on anybody's frame")
	_reset()
	b = _new_frame()
	w.points["Ann"] = 0
	_put(b, "log")
	check(not b.has("fit") and ann.slots[0] != null, "without the points nothing starts")
	w.points["Ann"] = 40
	_wall(b, ["vine", "moss"])
	check(w.points["Ann"] == 40, "a leaf skin costs nothing")
	_reset()
	b = _new_frame()
	_wall(b, ["vine", "moss"])
	check(_put(b, "log", bob) == "" and not b.has("fit"), "only the owner upgrades a leaf wall")


func _upgrade() -> void:
	for to in [["log_wall", ["log", "log", "rope"], {"branch": 2, "log": 2, "rope": 1}], ["stone_wall", ["stone", "stone", "stone", "clay"], {"branch": 2, "stone": 3, "clay": 1}]]:
		_reset()
		var b := _new_frame()
		_wall(b, ["moss", "fibre"])
		var id: int = b.id
		_put(b, to[1][0])
		check(b.kind == "leaf_wall" and _mark_cell(b) and _lying().is_empty(), "upgrading to %s it stays a wall" % to[0])
		for k in to[1].slice(1):
			_put(b, k)
		check(b.kind == to[0] and b.id == id and b.cost == to[2] and _lying() == {"moss": 1, "fibre": 1}, "%s: the old leaf and tie drop, the branches stay" % to[0])
	# a leaf wall made the old way upgrades too
	_reset()
	var old := _made("leaf_wall", T.BUILDS.leaf_wall.cost)
	_wall(old, ["log", "log", "rope"])
	check(old.kind == "log_wall" and old.cost == {"branch": 2, "log": 2, "rope": 1} and _lying() == {"vine": 1, "moss": 1, "palm_leaf": 1}, "today's leaf wall upgrades the same way")


func _break_and_call_off() -> void:
	_reset()
	var b := _new_frame()
	_wall(b, ["log", "rope"])
	check(w.points["Ann"] == 39 and Building.removable(ann, b) and not Building.removable(bob, b), "a started wall can be taken off by its starter or the owner")
	w._break(ann, b)
	check(w.S.builds.size() == 1 and not b.has("fit") and b.kind == "frame", "X takes the started wall off first")
	check(_lying() == {"log": 1, "rope": 1} and w.points["Ann"] == 40, "its parts drop and the point comes back")
	for wall in [["moss", "vine"], ["log", "log", "rope"], ["stone", "stone", "stone", "clay"]]:
		_reset()
		b = _new_frame()
		_wall(b, wall)
		var put_in: int = 2 + wall.size()
		ann.pos = b.pos + Vector2(-30, 0)
		w._break(ann, b)
		var got := 0
		for n in _lying().values():
			got += n
		check(w.S.builds.is_empty() and got == put_in / 2 and not _mark_cell(b), "breaking a %s gives half back" % b.kind)
	# somebody else breaking the whole thing: the started parts all drop
	_reset()
	b = _new_frame()
	_wall(b, ["stone", "clay"])
	bob.pos = b.pos + Vector2(-30, 0)
	w._break(bob, b)
	var lying := _lying()
	check(w.S.builds.is_empty() and lying.get("stone", 0) == 1 and lying.get("clay", 0) == 1 and lying.get("branch", 0) == 1 and w.points["Ann"] == 40, "breaking a build drops what was started on it")


func _burning() -> void:
	_reset()
	var b := _new_frame()
	_wall(b, ["moss", "vine"])
	_wall(b, ["log"])
	check(Fire.burnable(w, b), "a leaf wall burns, started upgrade or not")
	b["burn"] = 1.0
	check(Building.use(w, ann, b).is_empty(), "nothing is added to a burning wall")
	Fire.tick(w, 2.0)
	check(w.S.builds.is_empty() and _lying() == {"log": 1} and w.points["Ann"] == 40, "burnt down: the wall is gone, the started parts and point come back")


## The engine for improvements (their rows come with later steps): tried with a made-up shelf.
func _places() -> void:
	var real: Array = Building.fits
	Building.fits = real + [
		{"id": "test_shelf", "on": ["log_wall"], "place": "hook", "start": ["plank"], "parts": {"plank": 1, "tie": 1}, "points": 1},
		{"id": "test_lamp", "on": ["log_wall"], "place": "hook", "start": ["empty_bottle"], "parts": {"empty_bottle": 1, "tie": 1}, "points": 1},
	]
	_reset()
	var b := _made("log_wall", {"log": 3, "rope": 1})
	_wall(b, ["plank", "fibre"])
	check(b.fits == {"hook": "test_shelf"} and b.cost == {"log": 3, "rope": 1, "plank": 1, "fibre": 1}, "an improvement's parts join what the wall is made of")
	check(_put(b, "plank") == "", "the same one isn't started twice")
	check(_put(b, "empty_bottle", bob) == "", "only the owner replaces one")
	_wall(b, ["empty_bottle", "vine"])
	check(b.fits == {"hook": "test_lamp"} and b.cost == {"log": 3, "rope": 1, "empty_bottle": 1, "vine": 1} and _lying() == {"plank": 1, "fibre": 1}, "a new one in the same place drops the old")
	Building.fits = real


func _saving() -> void:
	_reset()
	var wall := _new_frame()
	_wall(wall, ["stone", "stone", "stone", "clay"])
	var half := _new_frame()
	half.pos += Vector2(0, 40)
	_put(half, "log")
	var ids := [wall.id, half.id]
	w.my_name = "Ann"
	w._save()
	w.S = {}
	w._load_or_new()
	ann = w.S.players["Ann"]
	check(w.S.building == "new", "the switch is saved")
	w.S.building = "old"
	w._save()
	w.S = {}
	w._load_or_new()
	ann = w.S.players["Ann"]
	ann.asleep = false
	ann.cs = ""
	wall = w._find_by_id(w.S.builds, ids[0])
	half = w._find_by_id(w.S.builds, ids[1])
	check(wall.kind == "stone_wall" and _mark_cell(wall), "switch off and loaded again: the walls stand")
	_wall(half, ["rope", "log"])
	check(half.kind == "log_wall", "and the half-filled frame can be finished")
	w.S.erase("building")
	w._save()
	w.S = {}
	w._load_or_new()
	ann = w.S.players["Ann"]
	check(w.S.building == "old", "a save from before loads with the switch off")
