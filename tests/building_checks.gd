extends RefCounted
## The new building system, step 1 (scripts/building.gd): the switch, the wheel, the frame and the three walls it
## can become, upgrading, breaking, calling off, burning and saving. Run by selftest.gd, on the small test island.

const World = preload("res://scripts/world.gd")
const T = preload("res://scripts/tune.gd")
const Craft = preload("res://scripts/craft.gd")
const Wheel = preload("res://scripts/wheel.gd")
const Fire = preload("res://scripts/fire.gd")
const Building = preload("res://scripts/building.gd")
const Damage = preload("res://scripts/damage.gd")
const Stockpile = preload("res://scripts/stockpile.gd")
const Gate = preload("res://scripts/gate.gd")
const Roof = preload("res://scripts/roof.gd")
const BuildArt = preload("res://scripts/build_art.gd")
const Workshop = preload("res://scripts/workshop.gd")
const TableMenu = preload("res://scripts/table_menu.gd")
const Plants = preload("res://scripts/plants.gd")
const Lizards = preload("res://scripts/lizards.gd")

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
	_stockpile_placing()
	_stockpile_hands()
	_stockpile_draw()
	_stockpile_gone()
	_gate_build()
	_gate_open_close()
	_gate_untying()
	_gate_knife()
	_gate_showing()
	_gate_breaking()
	_gate_saving()
	_roof_placing()
	_roof_building()
	_roof_falling()
	_roof_fire()
	_roof_under()
	_roof_hiding()
	_roof_saving()
	_damage()
	_repair()
	_tools()
	_taking_down()
	_stone_foot()
	_spikes()
	_shelf()
	_lamp()
	_bell()
	_daub()
	_hearth()
	_spit()
	_table()
	_mending()
	_pictures()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


## What goes onto walls and roofs is drawn for every shape they can take.
func _on_top_pictures() -> void:
	var files: Array = ["lamp", "lamp_full", "lamp_burning_1", "lamp_burning_2", "lamp_burning_3", "shelf", "shelf_side",
		"shelf_side_left", "bell_shell", "bell_shell_side", "bell_empty_can", "bell_empty_can_side", "bell_moss", "bell_moss_side",
		"hearth", "spit", "whetstone", "saw_edge", "stockpile", "seat", "mat", "bed_dry_grass", "bed_moss", "bed_husk",
		"cosy_house_part_house"]
	for bits in 16:
		var how := BuildArt.shape_of(bits & 1 > 0, bits & 2 > 0, bits & 4 > 0, bits & 8 > 0)
		files.append_array(["stone_foot" + how, "spikes" + how])
		var faces: Array = ["leaf_wall" + how, "log_wall" + how, "stone_wall" + how, "gate" + how]
		for face in faces + ["gate_open", "gate_side_open", "gate_untied", "gate_side_untied"]:
			files.append_array([face + "_damage_1", face + "_damage_2"])
			if not face.begins_with("stone"):
				files.append("daub_" + face)
		var panel := Roof.pick(bits & 1 > 0, bits & 2 > 0, bits & 4 > 0, bits & 8 > 0)
		files.append_array(["daub_" + panel[0], panel[0] + "_damage_1", panel[0] + "_damage_2"])
		if panel[1] != "":
			files.append("daub_" + panel[1])
	for tool_ in T.MENDS:
		files.append("mended_" + tool_)
	var missing := files.filter(func(x): return BuildArt.tex(x) == null)
	check(missing.is_empty(), "every picture that goes on top is there: %s" % [missing])


## Every picture build_art.gd can ask for is there, and walls join the right neighbours.
func _pictures() -> void:
	var missing: Array = []
	for bits in 16:
		var how := BuildArt.shape_of(bits & 1 > 0, bits & 2 > 0, bits & 4 > 0, bits & 8 > 0)
		for kind in BuildArt.WALLS:
			var files := [kind + how, kind + how + "_outline"]
			for row in BuildArt.PARTS[kind]:
				files.append("%s%s_part_%s_%d" % [kind, how, row[0], row[1]])
			missing.append_array(files.filter(func(x): return BuildArt.tex(x) == null and not x in missing))
		var panel := Roof.pick(bits & 1 > 0, bits & 2 > 0, bits & 4 > 0, bits & 8 > 0)
		for file in panel.filter(func(x): return x != ""):
			missing.append_array([file, file + "_outline"].filter(func(x): return BuildArt.tex(x) == null))
	check(missing.is_empty(), "every building picture is there: %s" % [missing])
	_on_top_pictures()
	check(BuildArt.part_files("log_wall", "_side", {"log": 2, "rope": 1}, {"log": 0, "rope": 1}).size() == 3, "both logs show all three drawn logs")
	_reset()
	var mid := _made("frame", {"branch": 2})
	var right := _made("frame", {"branch": 2})
	right.pos = mid.pos + Vector2(T.WALL_SIZE, 0)
	w._index_walls()
	check(BuildArt.shape(w, right.pos) == "" and BuildArt.shape(w, mid.pos + Vector2(0, T.WALL_SIZE)) == "_end", "walls take the shape of their neighbours")
	w.S.building = "old"
	check(not BuildArt.uses(w, "leaf_wall") and BuildArt.uses(w, "stone_wall"), "old leaf walls keep their picture with the switch off")
	w.S.building = "new"


# --- helpers ---------------------------------------------------------------------

func _reset(mode := "new") -> void:
	w.S.builds.clear()
	w.S.corpses.clear()
	w.S.stashes.clear()
	w.S.ground.clear()
	w.map.walls.clear()
	w.S.building = mode
	ann = w.S.players["Ann"]   # a load makes new dictionaries
	bob = w.S.players["Bob"]
	bob.peer = 62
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
	check(building == ["frame", "hut_roof", "stockpile", "plank_tile", "bridge_support"] and groups.size() == T.WHEEL.size() + 1, "switch on: the frame takes the walls' place, and there is a Home group")
	w._on_build(1, "leaf_wall", ann.pos + Vector2(60, 0))
	w._on_build(1, "stone_wall", ann.pos + Vector2(60, 0))
	check(w.S.builds.is_empty(), "switch on: leaf and stone walls are not placed by themselves")
	var tabs: Array = Wheel.layout(Vector2(1280, 720), 0, groups).tabs
	check(groups.size() == 7 and tabs.all(func(r): return Rect2(0, 0, 1280, 720).encloses(r)), "seven groups fit on the screen")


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
		bob.pos = b.pos + Vector2(-30, 0)   # your own gives back all of it (_taking_down)
		w._break(bob, b)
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
	Building.fits = real.filter(func(f): return f.has("into")) + [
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


# --- the stockpile ---------------------------------------------------------------

func _pile(kind := "", n := 0, owner := "Ann") -> Dictionary:
	var b := _made("stockpile", {"branch": 2}, owner)
	b["items"] = []
	for i in n:
		b.items.append(w._new_item(kind))
	return b


## Ann's hands hold `a` and `c` ("" = empty), slot 1 selected.
func _hold(a := "", c := "", p: Dictionary = {}) -> void:
	if p.is_empty():
		p = ann
	p.slots = [null if a == "" else w._new_item(a), null if c == "" else w._new_item(c)]
	p.sel = 0


func _held(p: Dictionary = {}) -> Array:
	if p.is_empty():
		p = ann
	return p.slots.map(func(it): return "" if it == null else it.type)


func _kinds(b: Dictionary) -> Array:
	return b.items.map(func(it): return it.type)


func _stockpile_placing() -> void:
	_reset("old")
	ann.known = {"branch": true}
	w._on_build(1, "stockpile", ann.pos + Vector2(60, 0))
	check(w.S.builds.is_empty(), "switch off: no stockpile can be placed")
	_reset()
	ann.known = {"branch": true}
	w._on_build(1, "stockpile", ann.pos + Vector2(60, 0))
	var b: Dictionary = {} if w.S.builds.is_empty() else w.S.builds.back()
	check(b.get("kind", "") == "stockpile" and w.points["Ann"] == 39, "a stockpile outline costs 1 point")
	_put(b, "branch")
	_put(b, "branch")
	check(b.done and b.get("items", null) == [] and not _mark_cell(b), "two branches finish it, empty, and it doesn't block")
	for i in [1, 2]:
		w._on_build(1, "stockpile", ann.pos + Vector2(60, i * 60))
	check(w.S.builds.size() == 3, "three stockpiles each")
	w._on_build(1, "stockpile", ann.pos + Vector2(60, -60))
	check(w.S.builds.size() == 3, "and no fourth")


func _stockpile_hands() -> void:
	_reset()
	var b := _pile()
	_hold("berries")
	check(_press(b) == "" and b.items.is_empty(), "only building materials go in")
	_hold("stone", "stone")
	_press(b)
	check(_kinds(b) == ["stone", "stone"] and _held() == ["", ""], "E puts in all you carry of one kind")
	_hold("log")
	_press(b)
	check(b.items.size() == 1 and _held() == ["log", "stone"], "one kind: with another kind in hand, E takes one")
	_hold()
	_press(b)
	check(_held() == ["stone", ""] and b.items.is_empty(), "E with nothing that fits takes one")
	_hold("log")
	_press(b)
	check(_kinds(b) == ["log"], "once empty, another kind goes in")
	_reset()
	b = _pile("branch", 11)
	_hold("branch", "branch")
	_press(b)
	check(b.items.size() == 12 and _held().count("branch") == 1, "12 and no more")
	_press(b)
	check(b.items.size() == 11 and _held() == ["branch", "branch"], "from a full one, E takes")
	_press(b)
	check(b.items.size() == 12 and _held().count("branch") == 1, "and with room again, E puts in")
	_reset()
	b = _pile("plank", 1)
	_hold("", "", ann)
	_hold("", "", bob)
	ann.pos = b.pos + Vector2(-30, 0)
	bob.pos = b.pos + Vector2(30, 0)
	w._use_build(ann, b)
	w._use_build(bob, b)
	w._finish(ann)
	w._finish(bob)
	check(_held(ann) == ["plank", ""] and _held(bob) == ["", ""] and b.items.is_empty(), "two people, one last piece: one of them gets it")
	_reset()
	b = _pile("clay", 2, "Bob")
	_hold()
	_press(b)
	check(_held() == ["clay", ""], "anybody can take from it")
	w.S.building = "old"
	_hold()
	_press(b)
	check(_held() == ["clay", ""] and b.items.is_empty(), "switch off: a built one still works")
	_reset()
	b = _pile("stone", 1)
	var old: float = b.items[0].born - 100.0
	b.items[0].born = old
	_hold()
	_press(b)
	check(ann.slots[0].born == old, "a piece keeps its age")


## A frame outline at Ann's feet, and a stockpile `far` units from it.
func _outline_and_pile(far: float, kind: String, n: int, owner := "Ann") -> Array:
	var f := _made("frame", {"branch": 2})
	f.done = false
	f.need = {"branch": 2}
	var s := _pile(kind, n, owner)
	s.pos = f.pos + Vector2(0, -far)
	_hold()
	return [f, s]


func _stockpile_draw() -> void:
	_reset()
	var x := _outline_and_pile(199.0, "branch", 3)
	var f: Dictionary = x[0]
	var s: Dictionary = x[1]
	_press(f)
	check(f.need.branch == 1 and s.items.size() == 2, "empty hands at an outline: the piece comes from a stockpile 199 away")
	_hold("berries")
	_press(f)
	check(f.done and s.items.size() == 1 and _held() == ["berries", ""], "carrying nothing that fits draws too")
	_reset()
	x = _outline_and_pile(201.0, "branch", 3)
	check(_press(x[0]) == "" and x[1].items.size() == 3, "201 away is too far")
	_reset()
	x = _outline_and_pile(60.0, "branch", 3, "Bob")
	check(_press(x[0]) == "" and x[1].items.size() == 3, "a stranger's pile is not drawn from")
	_reset()
	x = _outline_and_pile(60.0, "branch", 3)
	x[0].owner = "Bob"
	_hold("", "", bob)
	check(_press(x[0], bob) == "" and x[1].items.size() == 3, "a third person's pile doesn't serve the owner")
	_reset()
	x = _outline_and_pile(60.0, "branch", 3, "Bob")
	x[0].owner = "Bob"
	_press(x[0])
	check(x[1].items.size() == 2, "the outline owner's pile serves whoever helps")
	_reset()
	x = _outline_and_pile(60.0, "branch", 3)
	_hold("branch")
	_press(x[0])
	check(x[1].items.size() == 3 and _held() == ["", ""], "what you carry goes in first")
	_reset()
	x = _outline_and_pile(60.0, "stone", 3)
	check(_press(x[0]) == "", "a pile of the wrong thing is no help")
	_reset()
	x = _outline_and_pile(60.0, "branch", 1)
	_hold("", "", bob)
	x[0].owner = "Bob"
	x[1].owner = "Bob"
	ann.pos = x[0].pos + Vector2(-30, 0)
	bob.pos = x[0].pos + Vector2(30, 0)
	w._use_build(ann, x[0])
	w._use_build(bob, x[0])
	w._finish(ann)
	w._finish(bob)
	check(x[0].need.branch == 1 and x[1].items.is_empty(), "two builders, one last piece: it goes in once")
	# started improvements and walls on a frame draw as well
	_reset()
	f = _new_frame()
	s = _pile("log", 2)
	s.pos = f.pos + Vector2(0, -80)
	_hold()
	check(_press(f) == "", "a pile never starts anything by itself")
	_put(f, "log")
	_hold("rope")
	_press(f)
	_hold()
	_press(f)
	check(f.kind == "log_wall" and s.items.size() == 1 and f.cost == {"branch": 2, "log": 2, "rope": 1}, "a started wall takes its log from the pile")
	# a group need
	_reset()
	f = _new_frame()
	s = _pile("palm_leaf", 1)
	s.pos = f.pos + Vector2(0, -80)
	_put(f, "vine")
	_hold()
	_press(f)
	check(f.kind == "leaf_wall" and f.cost == {"branch": 2, "vine": 1, "palm_leaf": 1}, "leaves from the pile cover a leaf wall")


func _stockpile_gone() -> void:
	_reset()
	var b := _pile("log", 5)
	bob.pos = b.pos + Vector2(-30, 0)
	w._break(bob, b)
	check(w.S.builds.is_empty() and _lying() == {"log": 5, "branch": 1}, "breaking it drops all that lies in it, and half of itself")
	_reset()
	b = _pile("stone", 4)
	var id: int = b.id
	w.my_name = "Ann"
	w._save()
	w.S = {}
	w._load_or_new()
	ann = w.S.players["Ann"]
	b = w._find_by_id(w.S.builds, id)
	check(_kinds(b) == ["stone", "stone", "stone", "stone"], "what lies in it is saved")
	ann.pos = b.pos + Vector2(-20, 0)
	preload("res://scripts/debug.gd")._remove_build(w, ann)
	check(w.S.builds.is_empty() and _lying() == {"stone": 4}, "an admin removing it drops the pieces")


# --- the gate --------------------------------------------------------------------

## A finished gate of Ann's, with Bob standing well away.
func _gate() -> Dictionary:
	w.S.gate_known.clear()
	return _made("gate", {"branch": 2, "plank": 2, "rope": 1})


## `p` stands beside `b` with `held` selected, and holds E. Returns the act that started.
func _hold_e(b: Dictionary, p: Dictionary, held := "", finish := true) -> String:
	p.slots[0] = null if held == "" else w._new_item(held)
	p.sel = 0
	p.pos = b.pos + Vector2(-30, 0)
	w._on_cmd(p.peer, "hold", 0)
	var act: String = p.act
	if act != "" and finish:
		w._finish(p)
	return act


func _tap(b: Dictionary, p: Dictionary, held := "") -> void:
	p.slots[0] = null if held == "" else w._new_item(held)
	p.sel = 0
	p.pos = b.pos + Vector2(-30, 0)
	w._use_build(p, b)


func _gate_build() -> void:
	_reset()
	var b := _new_frame()
	_wall(b, ["plank", "rope"])
	check(b.kind == "frame" and w.points["Ann"] == 39, "a plank starts a gate on a frame, for 1 point")
	w._join_player(63, "Cid")
	var cid: Dictionary = w.S.players["Cid"]
	cid.pos = b.pos
	_put(b, "plank")
	check(b.kind == "frame", "the last part doesn't go in while somebody stands there")
	w.S.players.erase("Cid")
	_put(b, "plank")
	check(b.kind == "gate" and b.cost == {"branch": 2, "plank": 2, "rope": 1} and Gate.tied(b), "2 planks and a rope make a closed, tied gate")
	check(_mark_cell(b), "a closed gate blocks its square")
	check(not Building.offered(w, "gate"), "a gate is never placed by itself")
	check(Fire.burnable(w, b), "a gate burns like a leaf wall")
	check(_put(b, "clay") == "add" and Fire.clayed(w, b), "clay can be smeared on a gate, and starts its daub")


func _gate_open_close() -> void:
	_reset()
	var b := _gate()
	_tap(b, ann)
	check(Gate.is_open(b) and not _mark_cell(b), "the owner opens at once and the way is free")
	_tap(b, ann)
	check(not Gate.is_open(b) and Gate.tied(b) and _mark_cell(b), "closing ties it again")
	_tap(b, ann)
	bob.pos = b.pos
	_tap(b, ann)
	check(Gate.is_open(b), "it never closes on somebody")
	bob.pos = w.map.test_ground + Vector2(0, 200)
	_tap(b, bob)
	check(not Gate.is_open(b) and not Gate.tied(b), "a stranger can close it, but it is then untied")
	_tap(b, bob)
	check(Gate.is_open(b), "anyone opens an untied gate at once")
	_reset("old")
	b = _gate()
	_tap(b, ann)
	check(Gate.is_open(b), "a standing gate works with the switch off")


func _gate_untying() -> void:
	_reset()
	var b := _gate()
	_tap(b, bob)
	check(bob.act == "" and Gate.tied(b), "a tap does nothing for a stranger at a tied gate")
	check(_hold_e(b, bob, "", false) == "gate_untie" and is_equal_approx(bob.act_len, T.GATE_UNTIE_SECS - T.HOLD_TAP), "a stranger holds E for 6 seconds")
	w._on_cmd(bob.peer, "unhold", 0)
	check(bob.act == "" and Gate.tied(b), "letting go stops it")
	w.sounds.recent.clear()
	_hold_e(b, bob, "", false)
	w._tick_player(bob, 0.05, 0.05)
	check(w.sounds.recent.keys().any(func(k): return k[0] == "knot"), "untying can be heard")
	w._finish(bob)
	check(Gate.is_open(b) and b.cost.rope == 1, "then the gate is open")


func _gate_knife() -> void:
	_reset()
	var b := _gate()
	check(_hold_e(b, bob, "flint_knife", false) == "gate_untie" and is_equal_approx(bob.act_len, T.GATE_CUT_SECS - T.HOLD_TAP), "with a knife in hand it takes 2 seconds")
	w._finish(bob)
	check(Gate.is_open(b) and Gate.cut(b) and not b.cost.has("rope") and bob.slots[0].uses < w._new_item("flint_knife").uses, "the rope is cut, and the knife wears")
	_tap(b, ann)
	check(not Gate.is_open(b) and not Gate.tied(b), "a cut gate can't be tied")
	_tap(b, ann, "rope")
	check(Gate.tied(b) and not Gate.cut(b) and b.cost.rope == 1 and ann.slots[0] == null, "a new rope ties it again")


func _gate_showing() -> void:
	_reset()
	var b := _gate()
	bob.pos = b.pos + Vector2(-30, 200)
	check(_hold_e(b, ann) == "", "nobody close: nothing to show")
	bob.pos = b.pos + Vector2(-60, 0)
	check(_hold_e(b, ann, "", false) == "gate_show" and is_equal_approx(ann.act_len, T.GATE_SHOW_SECS - T.HOLD_TAP), "the owner holds E for a second to show it")
	w._finish(ann)
	check(w.S.gate_known[b.id] == ["Bob"] and Gate.known_to(w, "Bob") == [b.id] and Gate.known_to(w, "Ann").is_empty(), "Bob is known; each is told only about themselves")
	var state: Dictionary = bytes_to_var(w.snapshot().decompress_dynamic(-1, FileAccess.COMPRESSION_DEFLATE))
	check(not state.has("gate_known") and not b.has("known"), "no client is sent the list")
	bob.pos = b.pos + Vector2(0, 200)
	_tap(b, bob)
	check(Gate.is_open(b), "someone shown opens at once")
	_tap(b, bob)
	check(Gate.tied(b), "and closing ties it")
	ann.pos = b.pos + Vector2(0, 200)
	w._join_player(63, "Cid")
	w.S.players["Cid"].pos = b.pos + Vector2(-50, 0)
	check(_hold_e(b, bob) == "", "someone shown can't pass it on")
	w.S.players.erase("Cid")
	w.S.players["Bob"].peer = 0
	w._die(bob, "a test")
	check(w.S.gate_known[b.id].is_empty(), "death takes the name off the list")
	w.S.players.erase("Bob")
	w.respawn_at.clear()
	w._join_player(62, "Bob")
	bob = w.S.players["Bob"]


func _gate_breaking() -> void:
	_reset()
	var b := _gate()
	w.S.gate_known[b.id] = ["Bob"]
	ann.pos = b.pos + Vector2(-30, 0)
	ann.pos = b.pos + Vector2(0, 200)
	bob.pos = b.pos + Vector2(-30, 0)
	w._break(bob, b)
	var total := 0
	for k in _lying():
		total += _lying()[k]
	check(w.S.builds.is_empty() and total == 2 and not _mark_cell(b), "breaking gives half the parts back and frees the square")
	check(Gate.known_to(w, "Bob").is_empty() and w.S.gate_known.is_empty(), "its list goes with it")
	b = _gate()
	b["burn"] = 1.0
	Fire.tick(w, 2.0)
	check(w.S.builds.is_empty() and not _mark_cell(b), "a gate burns down")


func _gate_saving() -> void:
	_reset()
	var b := _gate()
	_tap(b, ann)
	w.S.gate_known[b.id] = ["Bob"]
	w._save()
	w.S = {}
	w._load_save()
	b = w.S.builds[0]
	check(Gate.is_open(b) and not _mark_cell(b) and w.S.gate_known[b.id] == ["Bob"], "open and who is known come back from a save")
	w.S.erase("gate_known")
	w._save()
	w._load_save()
	check(w.S.gate_known == {}, "a save from before the gate gets an empty list")
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]


# --- the roof --------------------------------------------------------------------

## A corner of squares well away from the test ground's own spot, with a frame in the square left of the panel.
func _corner() -> Vector2:
	return Roof.snap(w.map.test_ground + Vector2(96, 0))


func _frame_beside(at: Vector2, dx := -1.5, dy := -0.5) -> Dictionary:
	var f := _made("frame", {"branch": 2})
	f.pos = at + Vector2(dx, dy) * T.WALL_SIZE
	w._index_walls()
	return f


## A finished panel at `at`, made directly.
func _panel(at: Vector2) -> Dictionary:
	var b := _made("hut_roof", {"branch": 2, "palm_leaf": 2})
	b.pos = at
	w._index_walls()
	return b


func _why(at: Vector2) -> String:
	ann.pos = at + Vector2(0, 60)
	return w.place_error(ann, "hut_roof", at)


func _roof_placing() -> void:
	_reset("old")
	check(not Building.offered(w, "hut_roof"), "no roof with the switch off")
	_reset()
	var at := _corner()
	check(Building.offered(w, "hut_roof") and w.snap_build("hut_roof", at + Vector2(9, -11)) == at, "it snaps to the corner between four squares")
	check(_why(at) == Roof.NEEDS, "a panel without support is refused, and says why")
	var f := _frame_beside(at)
	check(_why(at) == "", "a frame beside it holds it up")
	f.pos = at + Vector2(-0.5, -0.5) * T.WALL_SIZE
	check(_why(at) == "", "a frame in one of its squares too")
	f.pos = at + Vector2(-1.5, -1.5) * T.WALL_SIZE
	check(_why(at) == Roof.NEEDS, "one that only touches a corner does not")
	for kind in ["leaf_wall", "log_wall", "stone_wall", "gate"]:
		f.kind = kind
		f.pos = at + Vector2(1.5, 0.5) * T.WALL_SIZE
		check(Roof.supported(w, at), "a finished %s holds it up" % kind)
	f.done = false
	check(not Roof.supported(w, at), "an outline does not")
	f.done = true
	_panel(at)
	check(_why(at + Vector2(T.WALL_SIZE, 0)) == "There is already a roof there.", "two panels never overlap")
	_frame_beside(at + Vector2(2, 0) * T.WALL_SIZE, 1.5, 0.5)
	check(_why(at + Vector2(2, 0) * T.WALL_SIZE) == "", "but they may lie side by side")
	_reset()
	var fire := _made("campfire", {"branch": 2})
	fire.pos = at + Vector2(0.5, 0.5) * T.WALL_SIZE
	fire.out = true
	_frame_beside(at)
	check(_why(at) == "", "an unlit fire may stand under it")
	fire.out = false
	check(_why(at) == Roof.FIRE, "a burning one may not")
	_reset()
	_frame_beside(at)
	w.S.stashes.append({"id": w.S.next_id, "kind": "leaf_stash", "pos": at, "owner": "Ann", "items": []})
	w.S.next_id += 1
	check(_why(at) == "", "what stands below is not in its way")
	_panel(at)
	ann.pos = at + Vector2(0, 40)
	w.S.stashes.clear()
	check(w.place_error(ann, "crafting_table", at + Vector2(16, 16)) == "", "and it is not in the way of what goes under it")


func _roof_building() -> void:
	_reset()
	var at := _corner()
	var f := _frame_beside(at)
	ann.pos = at + Vector2(0, 40)
	var had: int = w.points["Ann"]
	w._on_build(1, "hut_roof", at)
	var b: Dictionary = w.S.builds.back()
	check(b.kind == "hut_roof" and b.pos == at and not b.done and w.points["Ann"] == had - 1, "the outline goes down for 1 point")
	for k in ["branch", "branch", "palm_leaf"]:
		_put(b, k)
	w.S.builds.erase(f)
	w._index_walls()
	_put(b, "palm_leaf")
	check(not b.done and b.need.palm_leaf == 1, "the last part stays in your hand when the support is gone")
	w.S.builds.append(f)
	w._index_walls()
	_put(b, "palm_leaf")
	check(b.done and Roof.covers(w, at + Vector2(20, 20)) and not Roof.covers(w, at + Vector2(40, 0)), "with a support it finishes, and covers 2 x 2 squares")
	ann.pos = at + Vector2(0, 40)
	check(w.break_target(ann).get("id", -1) == b.id or w.break_target(ann).get("id", -1) == f.id, "X finds something there")
	ann.pos = at + Vector2(-48, -16)
	check(w.break_target(ann).id == f.id, "what stands under or beside it comes before the roof")


func _roof_falling() -> void:
	_reset()
	var at := _corner()
	var f := _frame_beside(at)
	var g := _frame_beside(at, 1.5, 0.5)
	var b := _panel(at)
	w.S.builds.erase(f)
	w._index_walls()
	Roof.tick(w, 1.0)
	check(not b.has("fall"), "one support is enough")
	w.S.builds.erase(g)
	w._index_walls()
	Roof.tick(w, 0.1)
	Roof.tick(w, 2.8)
	check(w.S.builds.has(b) and b.has("fall"), "the last support goes: it creaks")
	w.S.builds.append(g)
	w._index_walls()
	Roof.tick(w, 1.0)
	check(w.S.builds.has(b) and not b.has("fall"), "a support back in time holds it")
	w.S.builds.erase(g)
	w._index_walls()
	Roof.tick(w, 0.1)
	Roof.tick(w, 0.0)
	Roof.tick(w, 3.1)
	var total := 0
	for k in _lying():
		total += _lying()[k]
	check(w.S.builds.is_empty() and total == 2 and not Roof.covers(w, at), "after 3 s it falls and half its parts drop")


func _roof_fire() -> void:
	_reset()
	var at := _corner()
	_frame_beside(at)
	var roof := _panel(at)
	var fire := _made("campfire", {"branch": 2})
	fire.pos = at + Vector2(0.5, 0.5) * T.WALL_SIZE
	fire.out = true
	fire.fuel = 60.0
	_put(fire, "torch_lit")
	check(fire.out and Roof.would_catch(w, fire), "lighting a fire under a roof is refused")
	fire["fits"] = {"foot": "hearth"}
	check(not Roof.would_catch(w, fire), "a hearth makes it safe")
	fire.erase("fits")
	roof["fits"] = {"coat": "daub"}
	check(not Roof.would_catch(w, fire), "so does a daubed roof")
	roof.erase("fits")
	roof.pos = at + Vector2(200, 0)
	w._index_walls()
	_put(fire, "torch_lit")
	check(not fire.out, "in the open it lights")
	_reset()
	_frame_beside(at)
	roof = _panel(at)
	ann.pos = at + Vector2(0, 20)
	_put(roof, "torch_lit")
	check(Fire.burning(roof) and roof.burn == 60.0, "a torch sets the roof alight")
	Fire.tick(w, 61.0)
	check(not w.S.builds.has(roof) and not Roof.covers(w, at), "and it burns down in a minute")


func _roof_under() -> void:
	_reset()
	var at := _corner()
	_frame_beside(at)
	var spot := at + Vector2(10, 10)
	check(not Plants.shade_at(w, spot), "sun before the roof")
	_panel(at)
	check(Plants.shade_at(w, spot) and not Plants.shade_at(w, at + Vector2(40, 0)), "shade under it, sun beside it")
	var under := {"id": w.S.next_id, "kind": "leaf_stash", "pos": spot, "owner": "Ann", "items": [w._new_item("berries")]}
	var open := {"id": w.S.next_id + 1, "kind": "leaf_stash", "pos": at + Vector2(100, 0), "owner": "Bob", "items": [w._new_item("berries")]}
	w.S.next_id += 2
	w.S.stashes.append_array([under, open])
	w.S.ground.append({"id": w.S.next_id, "pos": spot, "item": w._new_item("berries")})
	w.S.next_id += 1
	var born: float = w.S.time
	w.S.time += 900.0
	Roof.keep_food(w, 900.0)
	check(is_equal_approx(under.items[0].born, born + 300.0) and is_equal_approx(w.S.ground[0].item.born, born + 300.0) and open.items[0].born == born,
		"food under it, in a stash or on the ground, rots a third slower")
	under.items.append(w._new_item("lizard"))
	born = under.items[0].born
	w.S.time += 900.0
	Lizards.keep_food(w, 900.0)
	Roof.keep_food(w, 900.0)
	check(is_equal_approx(under.items[0].born, born + 900.0 * T.LIZARD_KEEP), "with a lizard too, only the better of the two counts")


func _roof_hiding() -> void:
	_reset()
	var at := _corner()
	_frame_beside(at)
	_panel(at)
	_panel(at + Vector2(2, 0) * T.WALL_SIZE)
	_frame_beside(at + Vector2(2, 0) * T.WALL_SIZE, 1.5, 0.5)
	var lone := at + Vector2(0, 5) * T.WALL_SIZE
	_frame_beside(lone)
	_panel(lone)
	var inside := at + Vector2(-20, 0)
	var other_end := at + Vector2(80, 0)
	var outside := at + Vector2(0, 100)
	check(Roof.hides(w, inside, outside), "from outside nobody sees who is under it")
	check(not Roof.hides(w, inside, other_end), "from under the same connected roof you do")
	check(not Roof.hides(w, inside, inside + Vector2(0, 47)) and Roof.hides(w, inside, inside + Vector2(0, 49)), "and from 48 units away")
	check(Roof.hides(w, inside, lone), "another roof is not the same one")
	check(not Roof.hides(w, outside, inside), "from inside you see out")


func _roof_saving() -> void:
	_reset()
	var at := _corner()
	_frame_beside(at)
	_panel(at)
	w.S.building = "old"
	w._save()
	w.S = {}
	w._load_save()
	check(Roof.covers(w, at) and Plants.shade_at(w, at), "a roof comes back from a save and works with the switch off")
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]


# --- damage, repair, tools, taking down (step 5) ---------------------------------

## A finished wall of Ann's with Bob beside it, ready to break it.
func _raid(kind := "log_wall", cost := {"branch": 2, "log": 2, "rope": 1}) -> Dictionary:
	_reset()
	var b := _made(kind, cost)
	bob.pos = b.pos + Vector2(-30, 0)
	ann.pos = b.pos + Vector2(0, 200)
	return b


## X at what is in reach, then up to `secs` of work. Returns how long the whole act would take, 0 if none started.
func _break_for(p: Dictionary, secs: float) -> float:
	w._on_cmd(p.peer, "finish", 0)
	if p.act != "break":
		return 0.0
	var whole: float = p.act_len
	var at := 0.0
	while at < secs - 0.001 and p.act == "break":
		w._tick_player(p, 0.1, 0.0)
		at += 0.1
	p.act = ""
	return whole


func _damage() -> void:
	var b := _raid()
	var full := _break_for(bob, 0.0)
	check(full > 0.0 and not b.has("hurt"), "starting to break does no damage yet")
	_break_for(bob, full / 8.0 - 0.2)
	check(not b.has("hurt"), "less than an eighth is lost when you stop")
	_break_for(bob, full / 2.0 + 0.1)
	check(b.get("hurt", 0) == 4 and w.S.builds.size() == 1, "stopping halfway leaves it half broken")
	check(Damage.look(w, b) == 1, "half broken shows the first damaged look")
	check(absf(_break_for(bob, full / 4.0 + 0.1) - full / 2.0) < 0.01, "carrying on takes only what is left")
	check(b.hurt == 6 and Damage.look(w, b) == 2, "from 2/3 it looks worse")
	w.S.building = "old"
	check(Damage.look(w, b) == 0, "switch off: no damaged looks")
	check(absf(_break_for(bob, full * 0.9) - full) < 0.01 and b.hurt == 6 and w.S.builds.size() == 1,
		"switch off: all or nothing again, and the damage is kept but not used")
	w.S.building = "new"
	_break_for(bob, full / 4.0 + 0.2)
	check(w.S.builds.is_empty(), "the last quarter brings it down")
	# two at once add up, and a repair in the middle counts
	b = _raid()
	full = _break_for(bob, 0.0)
	w._on_cmd(62, "finish", 0)
	for i in int(full / 2.0 / 0.1) + 1:
		w._tick_player(bob, 0.1, 0.0)
	b.hurt -= 4
	for i in int(full / 2.0 / 0.1) + 2:
		w._tick_player(bob, 0.1, 0.0)
	check(w.S.builds.size() == 1 and bob.act == "break", "repaired while somebody breaks it: it stands longer")
	for i in int(full / 2.0 / 0.1) + 2:
		w._tick_player(bob, 0.1, 0.0)
	check(w.S.builds.is_empty() and bob.act == "", "and then it comes down")
	# an upgrade is a new wall
	_reset()
	b = _made("leaf_wall", {"branch": 2, "moss": 1, "vine": 1})
	b["hurt"] = 5
	_wall(b, ["stone", "stone", "stone", "clay"])
	check(b.kind == "stone_wall" and not b.has("hurt"), "upgrading a damaged wall makes it whole")


func _repair() -> void:
	for row in [["frame", {"branch": 2}, "branch"], ["leaf_wall", {"branch": 2, "palm_leaf": 1, "vine": 1}, "moss"],
			["leaf_wall", {"branch": 2, "moss": 1, "vine": 1}, "palm_leaf"], ["log_wall", {"branch": 2, "log": 2, "rope": 1}, "log"],
			["stone_wall", {"branch": 2, "stone": 3, "clay": 1}, "stone"], ["gate", {"branch": 2, "plank": 2, "rope": 1}, "plank"],
			["hut_roof", {"branch": 2, "palm_leaf": 2}, "palm_leaf"]]:
		_reset()
		var b := _made(row[0], row[1])
		b["hurt"] = 6
		w.points["Ann"] = 10
		var xp: Dictionary = ann.get("xp", {}).duplicate()
		var act := _put(b, row[2])
		check(act == "repair" and b.get("hurt", 0) == 2 and ann.slots[0] == null, "one %s repairs half of a %s" % [row[2], row[0]])
		check(b.cost == row[1] and w.points["Ann"] == 10 and ann.get("xp", {}) == xp, "no points, no XP, and nothing more in the %s" % row[0])
		_put(b, row[2])
		check(not b.has("hurt"), "the second makes a %s whole" % row[0])
	_reset()
	var b := _made("log_wall", {"branch": 2, "log": 2, "rope": 1})
	check(_put(b, "log") != "repair", "a whole wall needs no repair")
	b["hurt"] = 3
	ann.slots = [null, w._new_item("log")]
	ann.sel = 0
	check(Building.use(w, ann, b).is_empty(), "only the selected piece repairs")
	w.S.building = "old"
	check(_put(b, "log") != "repair" and b.hurt == 3, "switch off: no repairing")
	w.S.building = "new"
	bob.pos = b.pos + Vector2(-30, 0)
	check(_put(b, "log", bob) == "repair", "a friend can repair your wall")


func _tools() -> void:
	for row in [["log_wall", "flint_axe"], ["leaf_wall", "stone_axe"], ["gate", "flint_axe"], ["frame", "stone_axe"],
			["hut_roof", "flint_axe"], ["stone_wall", "stone_pickaxe"]]:
		var b := _raid(row[0], {"branch": 2})
		var by_hand := _break_for(bob, 0.0)
		bob.slots[0] = w._new_item(row[1])
		var uses: int = bob.slots[0].uses
		var with_tool := _break_for(bob, 0.0)
		check(absf(with_tool - by_hand / T.TOOL_BREAK) < 0.01, "%s breaks a %s faster" % [row[1], row[0]])
		_break_for(bob, with_tool + 0.3)
		check(w.S.builds.is_empty() and bob.slots[0].uses == uses - 2, "and it costs the tool 2 uses (%s)" % row[0])
	for row in [["stone_wall", "stone_axe"], ["log_wall", "stone_pickaxe"], ["stockpile", "stone_axe"]]:
		var b := _raid(row[0], {"branch": 2})
		var by_hand := _break_for(bob, 0.0)
		bob.slots[0] = w._new_item(row[1])
		var uses: int = bob.slots[0].uses
		check(absf(_break_for(bob, by_hand + 0.3) - by_hand) < 0.01 and bob.slots[0].uses == uses, "a %s is no help with a %s" % [row[1], row[0]])
	var b := _raid()
	bob.slots = [w._new_item("stone_axe"), null]
	w._on_cmd(62, "finish", 0)
	bob.sel = 1
	for i in 400:
		if bob.act == "":
			break
		w._tick_player(bob, 0.1, 0.0)
	check(bob.act == "" and w.S.builds.size() == 1 and not b.has("hurt"), "put the axe away and the work stops")
	w.S.building = "old"
	bob.sel = 0
	var uses: int = bob.slots[0].uses
	var secs := _break_for(bob, 0.0)
	check(absf(secs - _plain_secs(b)) < 0.01, "switch off: an axe is no faster")
	_break_for(bob, secs + 0.3)
	check(bob.slots[0].uses == uses, "and does not wear")


func _plain_secs(b: Dictionary) -> float:
	return preload("res://scripts/skills.gd").break_secs(w, bob, b, float(Craft.def(b.kind).break))


func _take_down(p: Dictionary, b: Dictionary) -> Dictionary:
	p.pos = b.pos + Vector2(-30, 0)
	w._break(p, b)
	return _lying()


func _taking_down() -> void:
	# your own: everything that is in it, after an upgrade and an improvement
	var real: Array = Building.fits
	Building.fits = real.filter(func(f): return f.has("into")) + [{"id": "test_shelf", "on": ["stone_wall"], "place": "hook", "start": ["plank"], "parts": {"plank": 1, "tie": 1}, "points": 1}]
	for by in ["Ann", "Bob"]:
		_reset()
		var b := _new_frame()
		_wall(b, ["moss", "vine"])
		_wall(b, ["stone", "stone", "stone", "clay"])
		_wall(b, ["plank", "fibre"])
		w.S.ground.clear()   # the old leaf skin that fell off
		w.points["Ann"] = 10
		var all: Dictionary = b.cost.duplicate()
		var got := _take_down(ann if by == "Ann" else bob, b)
		var total := 0
		for k in got:
			total += got[k]
		if by == "Ann":
			check(got == all and w.points["Ann"] == 10, "your own gives back everything and no points")
		else:
			check(total == 4, "somebody else's gives half")
	Building.fits = real
	_reset("old")
	var b := _made("log_wall", {"log": 3, "rope": 1})
	_take_down(ann, b)
	check(_lying().values().reduce(func(a, n): return a + n, 0) == 2, "switch off: your own gives half, as today")
	# a fire gives back only the wood that has not burned
	_reset()
	b = _made("campfire", {"branch": 2, "stone": 2})
	b.fuel = T.FUEL.branch * 1.4
	check(_take_down(ann, b) == {"branch": 1, "stone": 2}, "burnt wood does not come back")


# --- improvements on walls and gates (step 6) ----------------------------------------

## A finished wall of Ann's with `parts` put in as an improvement.
func _fitted(kind: String, parts: Array) -> Dictionary:
	_reset()
	var cost: Dictionary = {"leaf_wall": {"branch": 2, "palm_leaf": 1, "vine": 1}, "log_wall": {"branch": 2, "log": 2, "rope": 1},
		"stone_wall": {"branch": 2, "stone": 3, "clay": 1}, "gate": {"branch": 2, "plank": 2, "rope": 1}, "frame": {"branch": 2}}[kind]
	var b := _made(kind, cost)
	_wall(b, parts)
	return b


func _stone_foot() -> void:
	var b := _fitted("log_wall", [])
	var plain: float = _break_secs_of(b)
	_wall(b, ["stone", "stone"])
	check(b.fits == {"foot": "stone_foot"} and b.cost.stone == 2, "two stones make a stone foot on a log wall")
	check(absf(_break_secs_of(b) - plain * T.FOOT_TOUGHER) < 0.01, "a stone foot takes half as long again to break")
	w.S.building = "old"
	check(absf(_break_secs_of(b) - plain) < 0.01, "with the switch off a stone foot changes nothing")
	check(Building.starts(w, ann, _made("leaf_wall", {"branch": 2}), "stone").is_empty(), "nothing is started with the switch off")
	_reset()
	check(Building.starts(w, ann, _made("stone_wall", {"branch": 2}), "stone").is_empty(), "no foot on a stone wall")


## How long Bob would take to break `b`, from the start.
func _break_secs_of(b: Dictionary) -> float:
	bob.slots = [null, null]
	bob.pos = b.pos + Vector2(-30, 0)
	b.erase("hurt")
	w._on_cmd(bob.peer, "finish", 0)
	var secs: float = bob.act_len
	bob.act = ""
	return secs


func _spikes() -> void:
	var b := _fitted("log_wall", ["flint", "resin"])
	check(b.fits == {"foot": "spikes"} and not b.get("resin", false), "resin goes into started spikes, not onto the wall")
	bob.hp = 100.0
	bob.pos = b.pos + Vector2(-30, 0)
	_break_for(bob, T.SPIKE_EVERY + 0.5)
	check(bob.hp == 100.0 - T.SPIKE_HURT, "breaking by hand against spikes costs health")
	bob.hp = T.SPIKE_FLOOR + 1.0
	bob.act = ""
	_break_for(bob, T.SPIKE_EVERY + 0.5)
	check(bob.hp == T.SPIKE_FLOOR, "spikes stop at the floor")
	for tool_ in ["flint_axe", "stone_pickaxe"]:
		bob.hp = 100.0
		bob.act = ""
		bob.spiked = 0.0
		bob.slots[0] = w._new_item(tool_)
		_break_for(bob, T.SPIKE_EVERY + 0.5)
		check(bob.hp == 100.0, "spikes spare somebody with a %s" % tool_)
	b.erase("hurt")
	ann.hp = 100.0
	ann.spiked = 0.0
	ann.pos = b.pos + Vector2(-30, 0)
	bob.pos = b.pos + Vector2(0, 200)
	_break_for(ann, T.SPIKE_EVERY + 0.5)
	check(ann.hp == 100.0, "spikes spare the owner")


func _shelf() -> void:
	var b := _fitted("log_wall", ["plank", "vine"])
	check(b.fits == {"hook": "shelf"}, "a plank and a tie make a shelf")
	for kind in ["moss", "shell", "branch"]:
		check(_put(b, kind) == "shelf_put", "%s goes on the shelf" % kind)
	check(_put(b, "coconut") == "shelf_take" and b.shelf.size() == 2, "a full shelf holds three; with a free hand E takes")
	check(ann.slots.any(func(it): return it != null and it.type == "branch"), "the last one comes off first")
	bob.slots = [null, null]
	check(_press(b, bob) == "shelf_take" and bob.slots[0].type == "shell", "anybody can take from a shelf")
	w.S.building = "old"
	check(_put(b, "branch") == "shelf_put", "a shelf keeps working with the switch off")
	w.S.building = "new"
	_wall(b, ["empty_bottle", "vine"])
	check(not b.has("shelf") and _lying().get("moss", 0) == 1 and _lying().get("branch", 0) == 1, "replacing a shelf drops what was on it")
	b = _fitted("log_wall", ["plank", "vine"])
	_put(b, "shell")
	ann.slots = [null, null]
	ann.pos = b.pos + Vector2(-30, 0)
	w._break(ann, b)
	check(_lying().get("shell", 0) == 1 and _lying().get("plank", 0) == 1 and _lying().get("log", 0) == 2, "breaking drops the shelf, what was on it and the wall")
	_reset()
	var walls: Array = []
	for i in T.SHELF_EACH + 1:
		var x := _made("log_wall", {"branch": 2})
		x.pos += Vector2(0, 32 * i)
		walls.append(x)
		if i < T.SHELF_EACH:
			x["fits"] = {"hook": "shelf"}
			x["fit_cost"] = {"hook": {}}
	_put(walls.back(), "plank")
	check(not walls.back().has("fit") and ann.slots[0] != null, "no more than four shelves each")


func _lamp() -> void:
	var b := _fitted("frame", ["empty_bottle", "vine"])
	check(b.fits == {"hook": "lamp"} and Fire.light_radius(b) == 0.0, "a bottle and a tie make a lamp, dark at first")
	check(_put(b, "torch_lit") == "", "an empty lamp can't be lit")
	check(_put(b, "resin") == "lamp_fill" and b.oil == T.LAMP_SECS and ann.slots[0] == null, "one resin fills it")
	check(_put(b, "resin") == "", "only one at a time")
	check(_put(b, "torch_lit") == "lamp_light" and b.lit and Fire.light_radius(b) == T.LAMP_LIGHT and ann.slots[0] != null, "a burning torch lights it")
	Building.Improve.burn(w, int(T.LAMP_SECS) - 1)
	check(b.lit, "it burns a night")
	Building.Improve.burn(w, 1)
	check(not b.has("lit") and not b.has("oil") and Fire.light_radius(b) == 0.0, "then it goes out and is empty")
	_put(b, "resin")
	check(_put(b, "fire_bow") == "lamp_light" and ann.slots[0].uses == T.TOOLS.fire_bow.uses - 1, "a fire bow lights it too")
	b = _fitted("log_wall", ["empty_bottle", "vine"])
	check(_put(b, "resin") == "lamp_fill", "resin goes into an empty lamp before the wall")
	check(_put(b, "resin") == "resin" and b.resin, "and onto the wall when the lamp is full")
	ann.slots = [null, null]
	w._break(ann, b)
	check(_lying().get("resin", 0) == 1 and _lying().get("empty_bottle", 0) == 1, "unburnt resin comes back")


func _bell() -> void:
	for made in [["shell", "shell", "shell"], ["shell", "empty_can", "can"]]:
		var b := _fitted("gate", [made[0], made[1], "vine"])
		check(b.fits == {"hook": "bell"}, "two shells or cans and a tie make a bell")
		w.S.fx.clear()
		_tap(b, ann)
		check(w.S.fx.is_empty(), "the bell is silent for somebody the gate knows")
		_tap(b, ann)
		_hold_e(b, bob)
		check(w.S.fx.any(func(f): return f.kind == T.ALARMS[made[2]].fx), "it rings for a stranger who unties: %s" % made[2])
	var b := _fitted("gate", ["shell", "shell", "vine"])
	check(_put(b, "moss", bob) == "bell_muffle" and b.quiet, "moss muffles it")
	w.S.fx.clear()
	_hold_e(b, bob)
	check(w.S.fx.is_empty() and not b.has("quiet") and Gate.is_open(b), "muffled once")
	b = _fitted("gate", ["shell", "shell", "vine"])
	b.tied = false
	w.S.fx.clear()
	_tap(b, bob)
	check(not w.S.fx.is_empty(), "it rings when a stranger opens an untied gate")


func _daub() -> void:
	var b := _fitted("leaf_wall", [])
	check(_put(b, "clay") == "add" and b.fit.id == "daub" and Fire.clayed(w, b), "clay starts the daub and works at once")
	var until: float = b.clay
	w.S.time = until + 1.0
	check(Fire.burnable(w, b), "clay alone washes off after three days")
	_wall(b, ["dry_grass"])
	check(b.fits == {"coat": "daub"} and not Fire.burnable(w, b), "with dry grass it never burns")
	_wall(b, ["stone", "stone", "stone", "clay"])
	check(b.kind == "stone_wall" and not b.has("fits") or b.fits.is_empty(), "a stone wall takes no daub")
	check(not b.cost.has("dry_grass") and _lying().get("dry_grass", 0) == 1, "the daub drops in the upgrade")
	b = _fitted("leaf_wall", ["flint", "resin"])
	_wall(b, ["log", "log", "rope"])
	check(b.kind == "log_wall" and b.fits == {"foot": "spikes"} and b.cost == {"branch": 2, "log": 2, "rope": 1, "flint": 1, "resin": 1} and _lying() == {"palm_leaf": 1, "vine": 1}, "an upgrade keeps the spikes and drops only the old skin")
	b = _fitted("gate", [])
	_put(b, "clay")
	ann.slots = [null, null]
	ann.pos = b.pos + Vector2(-30, 0)
	w._break(ann, b)
	check(not b.has("fit") and not b.has("clay") and _lying() == {"clay": 1}, "taking a started daub off takes the clay with it")
	w.S.building = "old"
	b = _made("log_wall", {"log": 3, "rope": 1})
	check(_put(b, "clay") == "clay" and not b.has("fit"), "with the switch off clay is as today")


# --- fire and table (step 7) -----------------------------------------------------

func _fire(lit := false) -> Dictionary:
	_reset()
	var b := _made("campfire", {"branch": 2, "stone": 2})
	b.out = not lit
	b.fuel = T.FUEL.branch * 2.0
	return b


func _hearth() -> void:
	var b := _fire(true)
	ann.slots = [w._new_item("stone"), w._new_item("branch")]
	ann.sel = 0
	check(_press(b) == "add" and b.fit.id == "hearth" and b.fuel == T.FUEL.branch * 2.0, "a selected stone starts a hearth, with a branch in the other hand")
	check(_put(b, "branch") == "feed", "a branch still feeds the fire")
	_wall(b, ["stone", "stone", "clay"])
	check(b.fits == {"foot": "hearth"} and b.cost == {"branch": 2, "stone": 5, "clay": 1}, "three stones and a clay make a hearth")
	ann.xp = {"survival": 100000}
	var lv: int = w.level(ann, "survival")
	b.fuel = 0.0
	b.out = false
	check(lv > 0 and _put(b, "branch") == "feed" and absf(b.fuel - T.FUEL.branch * Building.Sk.fuel_mult(lv)) < 0.01, "the Survival bonus goes on once")
	var lasts: float = b.fuel * T.HEARTH_FUEL
	Fire.burn(w, lasts - 1.0)
	check(not b.out, "on a hearth it lasts a third longer")
	Fire.burn(w, 1.5)
	check(b.out and b.fuel == 0.0, "and no longer than that")
	ann.xp = {}
	check(Fire.light_radius(b) > 0.0 and not Roof.would_catch(w, b), "a fire on a hearth may burn under a leaf roof")
	b = _fire()
	_put(b, "stone")
	ann.slots = [null, null]
	ann.pos = b.pos + Vector2(-30, 0)
	w._break(ann, b)
	check(not b.has("fit") and b in w.S.builds and _lying() == {"stone": 1}, "X takes a started hearth off first")
	b = _fire()
	_wall(b, ["stone", "stone", "stone", "clay"])
	w.S.building = "old"
	b.out = false
	b.fuel = 30.0
	Fire.burn(w, 39.0)
	check(not b.out, "a hearth keeps working with the switch off")
	b = _fire()
	w.S.building = "old"
	check(_put(b, "stone") == "" and not b.has("fit"), "with the switch off a stone does nothing at a fire")


func _spit() -> void:
	var b := _fire(true)
	check(_put(b, "branch") == "feed", "a branch alone is fuel")
	check(_put(b, "vine") == "add" and b.fit.id == "spit", "a tie starts a spit")
	var fuel: float = b.fuel
	check(_put(b, "branch") == "add" and b.fits == {"hook": "spit"} and b.fuel == fuel, "the branch goes into the started spit")
	ann.slots = [w._new_item("fish"), w._new_item("meat")]
	ann.sel = 0
	check(_press(b) == "cook" and ann.slots.map(func(it): return it.type) == ["cooked_fish", "cooked_meat"], "a spit cooks both raw foods in one go")
	check(_take_down(ann, b) == {"branch": 3, "stone": 2, "vine": 1}, "taking your own fire down gives the spit back too")
	b = _fire(true)
	ann.slots = [w._new_item("fish"), w._new_item("meat")]
	ann.sel = 0
	_press(b)
	check(ann.slots[1].type == "meat", "without a spit, one at a time")


func _bench(fits := {}) -> Dictionary:
	_reset()
	var b := _made("crafting_table", {"log": 2, "branch": 2})
	if not fits.is_empty():
		b["fits"] = fits
		b["fit_cost"] = {}
		for place in fits:
			b.fit_cost[place] = {}
	return b


## `p` puts one `item` on the table for card `id`. True if it left their hands.
func _lay(b: Dictionary, id: String, item: Variant, p: Dictionary = {}) -> bool:
	if p.is_empty():
		p = ann
	p.slots = [w._new_item(item) if item is String else item, null]
	p.sel = 0
	p.pos = b.pos + Vector2(-30, 0)
	w._on_cmd(1 if p == ann else p.peer, "table", {"id": b.id, "do": "put", "slot": 0, "recipe": id, "n": -1})
	if p.act != "":
		w._finish(p)
	return p.slots[0] == null


func _table() -> void:
	var b := _bench()
	check(Workshop.cards(w, b) == Craft.table_ids() + ["whetstone", "saw_edge"], "switch on: whetstone and saw edge are cards of the table")
	check(_lay(b, "whetstone", "stone") and Craft.table_plan(w, b) == "whetstone", "a stone laid for a whetstone is not a stone axe")
	var points: int = w.points.Ann
	check(_lay(b, "whetstone", "clay") and b.fits == {"left": "whetstone"} and b.on.is_empty() and w.points.Ann == points - 1, "stone and clay make it, for a point")
	check(Workshop.cards(w, b) == Craft.table_ids() + ["saw_edge", "mend"], "then the card is gone and mending shows")
	check(_lay(b, "saw_edge", "flint") and _lay(b, "saw_edge", "rope") and b.fits.right == "saw_edge", "flint and rope make a saw edge")
	check(Workshop.cards(w, b) == Craft.table_ids() + ["mend"], "")
	check(_lay(b, "plank", "log") and b.ready.size() == T.SAW_PLANKS, "a log gives three planks with a saw edge")
	b.ready = []
	w.S.building = "old"
	check(Workshop.cards(w, b) == Craft.table_ids(), "switch off: no mending card")
	check(_lay(b, "plank", "log") and b.ready.size() == T.SAW_PLANKS, "the saw edge keeps working")
	b.ready = []
	ann.slots = [null, null]
	w.S.building = "new"
	check(_take_down(ann, b) == {"log": 2, "branch": 2, "stone": 1, "clay": 1, "flint": 1, "rope": 1}, "your own table gives everything back")
	b = _bench()
	_lay(b, "stone_pickaxe", "branch")
	_lay(b, "stone_pickaxe", "stone")
	check(Craft.table_plan(w, b) == "stone_pickaxe", "the card you picked is the one that gets made")
	_lay(b, "stone_pickaxe", "stone")
	_lay(b, "stone_pickaxe", "rope")
	check(b.get("ready", []).size() >= 1 and b.ready[0].type == "stone_pickaxe", "a stone pickaxe can be made at the table")
	b = _bench()
	_lay(b, "whetstone", "clay")
	w.S.building = "old"
	check("whetstone" in Workshop.cards(w, b) and _lay(b, "whetstone", "stone") and b.fits == {"left": "whetstone"}, "a started whetstone can be finished with the switch off")
	b = _bench()
	w.S.building = "old"
	check(Workshop.cards(w, b) == Craft.table_ids() and not _lay(b, "whetstone", "clay"), "switch off: the table is today's")
	_reset()
	b = _bench()
	ann.slots = [null, null]
	for n in [Vector2(1280, 720)]:
		var l: Dictionary = TableMenu.layout(w, _bench({"left": "whetstone"}), n, "rope", 2)
		check(l.cards.size() == 6, "six cards with a whetstone")
		l = TableMenu.layout(w, _bench(), n, "rope", 2)
		var apart := true
		for i in range(1, l.cards.size()):
			apart = apart and l.cards[i].rect.position.y >= l.cards[i - 1].rect.end.y
		check(apart and l.cards.back().rect.end.y < l.slots[0].position.y, "the lower cards don't overlap and end above your slots")


func _mending() -> void:
	for kind in T.MENDS:
		var b := _bench({"left": "whetstone"})
		var it: Dictionary = w._new_item(kind)
		var most: int = T.TOOLS[kind].uses
		var piece: String = T.MENDS[kind]
		var tops: Array = []
		for n in T.MEND_TIMES:
			it.uses = 1
			check(_lay(b, "mend", it) and _lay(b, "mend", piece) and b.ready == [it], "%s: tool and piece make a mending" % kind)
			b.ready = []
			tops.append(it.max)
			check(it.uses == it.max, "%s: full again" % kind)
		check(tops == [roundi(most * 0.8), roundi(most * 0.6), roundi(most * 0.4)] and it.max0 == most, "%s: a fifth of the first top off each time" % kind)
		it.uses = 1
		check(not _lay(b, "mend", it), "%s: no fourth mending" % kind)
	var b := _bench({"left": "whetstone"})
	var axe: Dictionary = w._new_item("flint_axe")
	check(not _lay(b, "mend", axe), "a new tool needs no mending")
	axe.uses = 28
	check(not _lay(b, "mend", axe), "nor one that would come back with less")
	axe["max"] = 40   # made by a good crafter
	axe.uses = 1
	var points: int = w.points.Ann
	check(_lay(b, "mend", "flint") and Craft.table_plan(w, b) == "mend" and not _lay(b, "mend", "stone"), "the piece can go first")
	check(_lay(b, "mend", axe) and axe.max == 32 and axe.max0 == 40 and w.points.Ann == points, "the crafter's top is the first one, and mending costs no points")
	b.ready = []
	check(_lay(b, "mend", axe) == false, "")
	axe.uses = 1
	_lay(b, "mend", axe)
	check(not _lay(b, "mend", "stone"), "a flint axe takes flint")
	w.S.building = "old"
	check("mend" in Workshop.cards(w, b) and not _lay(b, "mend", "flint"), "switch off: no mending, the tool can be taken back")
	ann.slots = [null, null]
	w._on_cmd(1, "table", {"id": b.id, "do": "takeback", "n": 0})
	w._finish(ann)
	check(ann.slots[0] == axe and not b.has("plan") and Workshop.cards(w, b) == Craft.table_ids(), "taken back")
	b = _bench()
	axe.uses = 1
	check(not _lay(b, "mend", axe), "no mending without a whetstone")
