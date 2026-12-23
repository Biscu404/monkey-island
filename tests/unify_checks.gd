extends RefCounted
## One way to make things: hands, the table, drags onto the world, the notebook, and every recipe reachable
## from nothing in sector 1. Run by selftest.gd.

const World = preload("res://scripts/world.gd")
const T = preload("res://scripts/tune.gd")
const Craft = preload("res://scripts/craft.gd")
const Fire = preload("res://scripts/fire.gd")
const Notebook = preload("res://scripts/notebook.gd")

const SAVE := "user://selftest_unify.save"

var t
var w
var ann: Dictionary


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
	ann = w.S.players["Ann"]
	_rule()
	_hands()
	_popup()
	_apart()
	_table()
	_world_drags()
	_notebook()
	_old_saves()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	_sector()


# --- helpers ---------------------------------------------------------------------

func _item(kind: String) -> Dictionary:
	return w._new_item(kind)


func _reset(a := "", b := "") -> void:
	w.S.builds.clear()
	w.S.stashes.clear()
	w.S.ground.clear()
	w.map.walls.clear()
	w.S.prices = "A"
	ann.slots = [null if a == "" else _item(a), null if b == "" else _item(b)]
	ann.sel = 0
	ann.act = ""
	ann.cs = ""
	ann.down = false
	ann.asleep = false
	ann.known = {}
	ann.made = {}
	ann.pos = w.map.test_ground
	w.points["Ann"] = 40
	w.set_ap(true, 6)


func _kind(i: int) -> String:
	return "" if ann.slots[i] == null else ann.slots[i].type


func _drag(from: int, to: int, pick := "") -> void:
	var nr := 0
	for n in T.RECIPES.size():
		if T.RECIPES[n].id == pick:
			nr = n + 1
	w._on_cmd(1, "combine", nr * 10000 + from * 100 + to)


func _ground_count(kind: String) -> int:
	return w.S.ground.filter(func(g): return g.item.type == kind).size()


## Runs whatever action was started to its end.
func _finish() -> String:
	var act: String = ann.act
	if act != "":
		w._finish(ann)
	return act


func _use_on(slot: int, kind: String, id: int) -> String:
	w._on_cmd(1, "use_on", {"slot": slot, "kind": kind, "id": id})
	return _finish()


func _build(kind: String, off := Vector2(40, 0)) -> Dictionary:
	var b := {"id": w.S.next_id, "kind": kind, "pos": ann.pos + off, "owner": "Ann", "cost": T.BUILDS[kind].cost.duplicate(), "need": {},
		"paid": 0, "placed": w.S.time, "done": true, "fuel": 0.0, "out": true}
	w.S.next_id += 1
	w.S.builds.append(b)
	return b


# --- the checks -------------------------------------------------------------------

func _rule() -> void:
	var at := {"hand": [], "table": []}
	for r in T.RECIPES:
		at[r.at].append(r.id)
	check(at.table == ["rope", "plank"], "only woodwork and twisting need the table: rope and planks")
	check(["flint_axe", "stone_axe", "torch", "fishing_rod", "fire_bow", "fibre"].all(func(id): return at.hand.has(id)), "everything tied from loose parts is made by hand")
	check(T.BUILDS.values().all(func(b): return not b.has("makes") and not b.has("table")), "no items are built on the ground any more")
	check(T.RECIPES.all(func(r): return r.parts.keys().all(func(k): return T.ITEMS.has(k)) and T.ITEMS.has(r.makes)), "every recipe is made of real items")
	check(Craft.parts(w, "flint_axe") == {"branch": 1, "flint": 1, "fibre": 1} and Craft.parts(w, "stone_axe") == {"branch": 1, "stone": 1, "rope": 1}, "the flint axe takes fibre, the stronger stone axe rope")


## Fills a recipe by dragging one part after another, in the order given.
func _make(id: String, order: Array) -> void:
	_reset(order[0], order[1])
	for k in order:   # already in the notebook, so it can be started from any two of its parts
		ann.known[k] = true
	_drag(0, 1, id)
	for i in range(2, order.size()):
		var free: int = w._free_slot(ann)
		ann.slots[free] = _item(order[i])
		var half := 0 if free == 1 else 1
		_drag(free, half)


func _hands() -> void:
	for r in T.RECIPES:
		if r.at != "hand":
			continue
		var order: Array = []
		for k in r.parts:
			for n in r.parts[k]:
				order.append(k)
		for way in 2:
			_make(r.id, order)
			var got: int = ann.slots.filter(func(it): return it != null and it.type == r.makes).size() + _ground_count(r.makes)
			check(got == r.get("count", 1), "%s: made by dragging %s" % [r.id, " then ".join(order)])
			check(w.points["Ann"] == 40 - r.get("points", 0), "%s: costs its points once" % r.id)
			check(ann.made.has(r.id) and not ann.slots.any(func(it): return it != null and it.type == Craft.UNFINISHED), "%s: written down, nothing half-made left" % r.id)
			if r.has("keep"):
				check(_kind(0) == r.keep or _kind(1) == r.keep, "%s: the %s stays in your hand" % [r.id, r.keep])
			order.reverse()

	# the half-made thing in your hand
	_reset("branch", "flint")
	ann.known = {"fibre": true}
	_drag(0, 1, "flint_axe")
	check(_kind(1) == Craft.UNFINISHED and _kind(0) == "" and ann.slots[1].need == {"branch": 0, "flint": 0, "fibre": 1}, "branch and flint make a half-made axe in one slot")
	check(Craft.item_label(ann.slots[1]) == "Half-made flint axe" and w.build_parts({"kind": "crafting_table", "cost": {"log": 2}, "need": {"log": 1}}).size() >= 1, "it has a name")
	check(w.Art.part_files("flint_axe", ann.slots[1].cost, ann.slots[1].need) == ["flint_axe_part_branch_1", "flint_axe_part_flint_1"], "and shows the parts that are in")
	ann.slots[0] = _item("can")
	_drag(0, 1)
	check(_kind(0) == "can" and _kind(1) == Craft.UNFINISHED, "a part that doesn't fit is not lost")
	ann.slots[0] = _item("fibre")
	_drag(1, 0)
	check(_kind(1) == "flint_axe" or _kind(0) == "flint_axe", "dragging it onto the last part finishes it too")

	_reset("can", "bottle")
	_drag(0, 1)
	check(_kind(0) == "can" and _kind(1) == "bottle", "things that don't go together are left alone")
	_reset("branch", "flint")
	ann.known = {"fibre": true}
	w.points["Ann"] = 0
	_drag(0, 1, "flint_axe")
	check(_kind(0) == "branch" and _kind(1) == "flint", "no points, no axe, nothing lost")


func _popup() -> void:
	_reset("branch", "fibre")
	var ids := Craft.options(w, ann, "branch", "fibre")
	check(ids == ["fishing_rod", "fire_bow"], "branch and fibre offer the rod and the fire bow (%s)" % str(ids))
	_drag(0, 1)
	check(_kind(0) == "branch" and _kind(1) == "fibre", "with more than one choice nothing happens until you pick")
	ann.known = {"flint": true, "resin": true, "dry_grass": true}
	ids = Craft.options(w, ann, "branch", "fibre")
	check(ids.has("flint_axe") and ids.has("torch") and ids.size() == 4, "what you have discovered joins the choices")
	_drag(0, 1, "fire_bow")
	check(_kind(0) == "fire_bow", "and you get the one you picked")
	_reset("branch", "flint")
	check(Craft.options(w, ann, "branch", "flint") == ["pen"], "before you have held fibre, branch and flint just make a pen")
	check(Notebook.pick_rects(3, Vector2(1280, 720)).size() == 3, "one picture per choice")


func _apart() -> void:
	_reset("branch", "resin")
	_drag(0, 1, "torch")
	ann.slots[0] = _item("fibre")
	_drag(0, 1)
	check(_kind(1) == Craft.UNFINISHED and ann.slots[1].parts.size() == 3 and w.points["Ann"] == 39, "a torch with three of its four parts")
	ann.slots[0] = _item("can")
	w._on_cmd(1, "apart", 1)
	check(_kind(0) == "can" and ["branch", "resin", "fibre"].has(_kind(1)) and w.S.ground.size() == 2 and w.points["Ann"] == 40,
		"taking it apart gives back every part and the point; what doesn't fit drops")
	_reset("branch", "resin")
	_drag(0, 1, "torch")
	var half: Dictionary = ann.slots[1]
	ann.sel = 1
	w._on_cmd(1, "drop", 0)
	check(w.S.ground.size() == 1 and w.S.ground[0].item == half, "a half-made thing can be dropped")
	ann.pos = w.S.ground[0].pos
	w._on_cmd(1, "interact", 0)
	_finish()
	check(ann.slots.has(half), "and picked up again")
	w.S.stashes.clear()


func _table() -> void:
	_reset("fibre")
	var table := _build("crafting_table")
	ann.pos = table.pos + Vector2(-40, 0)
	check(_use_on(0, "build", table.id) == "put" and table.on.size() == 1 and _kind(0) == "", "a fibre dragged onto the table lies on it")
	ann.sel = 0
	w._on_cmd(1, "interact", 0)
	check(_finish() == "takeback" and table.on.is_empty() and _kind(0) == "fibre", "E with an empty hand takes it back")
	w._on_cmd(1, "interact", 0)
	check(_finish() == "put", "E puts the selected item on")
	check(_use_on(1, "build", table.id) == "takeback" and _kind(1) == "fibre", "or drag it off the table into a slot")
	_use_on(1, "build", table.id)
	ann.slots = [_item("fibre"), null]
	_use_on(0, "build", table.id)
	check(table.on.is_empty() and _ground_count("rope") == 1 and ann.made.has("rope"), "two fibre on the table become rope")
	ann.slots = [_item("log"), null]
	_use_on(0, "build", table.id)
	check(_ground_count("plank") == 2, "a log becomes two planks")
	ann.slots = [_item("can"), null]
	_use_on(0, "build", table.id)
	check(table.on.is_empty() and _kind(0) == "can", "the table refuses what it can't use")
	w.S.prices = "B"
	ann.slots = [_item("fibre"), _item("fibre")]
	_use_on(0, "build", table.id)
	_use_on(1, "build", table.id)
	check(table.on.size() == 2 and _ground_count("rope") == 1, "at prices B rope waits for a third fibre")
	ann.slots = [null, null]
	ann.pos = table.pos + Vector2(-35, 0)
	w._on_cmd(1, "finish", 0)
	_finish()
	check(_ground_count("fibre") == 2, "breaking the table drops what was on it")
	w.S.prices = "A"


func _world_drags() -> void:
	# onto an outline: only the thing you dragged goes in
	_reset("stone", "branch")
	w._on_build(1, "campfire", ann.pos + Vector2(50, 0))
	var fire: Dictionary = w.S.builds[-1]
	check(w.drag_target(ann, fire.pos) == {"kind": "build", "id": fire.id}, "a drag lands on what is under the mouse")
	check(_use_on(1, "build", fire.id) == "add" and _kind(0) == "stone" and _kind(1) == "" and fire.need.branch == 1, "dragging the branch adds the branch")
	ann.slots = [_item("can"), null]
	check(_use_on(0, "build", fire.id) == "" and _kind(0) == "can", "the wrong thing is refused")
	ann.pos = fire.pos + Vector2(400, 0)
	ann.slots = [_item("stone"), null]
	check(_use_on(0, "build", fire.id) == "" and _kind(0) == "stone", "too far away, nothing happens")
	w._on_cmd(1, "use_on", {"slot": 9, "kind": "build", "id": fire.id})
	w._on_cmd(1, "use_on", {"slot": "x", "kind": "build"})
	check(ann.act == "", "nonsense from a client is ignored")

	# fires: fuel, tinder, fire bow, cooking, torch, pen
	_reset("tinder", "fire_bow")
	fire = _build("campfire")
	fire.fuel = 3600.0
	check(_use_on(0, "build", fire.id) == "tinder", "tinder onto a campfire")
	check(_use_on(1, "build", fire.id) == "ignite" and not fire.out, "a fire bow onto it lights it")
	ann.slots = [_item("fish"), _item("torch")]
	check(_use_on(0, "build", fire.id) == "cook" and _kind(0) == "cooked_fish", "a fish onto a lit fire cooks")
	check(_use_on(1, "build", fire.id) == "torch" and _kind(1) == "torch_lit", "a torch onto a fire")

	# charcoal: a pile you can take with E, drag into a slot, or dip a pen in
	_reset()
	fire = _build("campfire")
	check(Fire.charcoal_in(fire) == T.CHARCOAL_PER_FIRE and w._take_target(ann, fire.pos) == fire.id, "a burnt-out fire has a pile to drag from")
	w._on_cmd(1, "interact", 0)
	check(_finish() == "charcoal" and _kind(0) == "charcoal", "E takes charcoal")
	ann.slots = [_item("can"), null]
	check(_use_on(1, "build", fire.id) == "charcoal" and _kind(1) == "charcoal", "or drag it into the slot you want")
	fire["char"] = 1
	ann.slots = [_item("pen"), null]
	check(_use_on(0, "build", fire.id) == "dip" and _kind(0) == "pen_charcoal" and Fire.charcoal_in(fire) == 0, "a pen onto the pile is dipped")

	# walls, stashes and water
	_reset("clay")
	var wall := _build("leaf_wall")
	check(_use_on(0, "build", wall.id) == "clay" and wall.get("clay", 0.0) > w.S.time, "clay onto a wall")
	_reset("can")
	w.S.stashes.append({"id": 900, "kind": "leaf_stash", "pos": ann.pos + Vector2(30, 0), "owner": "Ann", "items": []})
	check(_use_on(0, "stash", 900) == "store" and w.S.stashes[0].items.size() == 1, "an item onto a stash is stored")
	_reset("shell")
	var water: Dictionary = w.map.usable.filter(func(th): return th.use == "water")[0]
	ann.pos = water.stand
	w.S.stock[w.water_key(water.id)] = 5.0
	check(w.drag_target(ann, water.stand).get("kind", "") == "water" and _use_on(0, "water", water.id) == "fill" and _kind(0) == "shell_water", "a shell onto water fills it")


func _notebook() -> void:
	var size := Vector2(1280, 720)
	_reset()
	check(Notebook.layout(w, ann, size).tiles.is_empty(), "a new survivor's notebook is empty")
	ann.slots = [_item("vine"), null]
	Craft.notice(w, ann)
	check(not Craft.discovered(w, ann, "fibre"), "one of two parts is not enough")
	ann.slots = [_item("palm_leaf"), null]
	Craft.notice(w, ann)
	var ids: Array = Notebook.layout(w, ann, size).tiles.map(func(x): return x.id)
	check(ids == ["fibre", "leaf_stash"], "once both have been in your hands, the pages appear (%s)" % str(ids))
	for k in ["branch", "stone", "dry_grass", "log", "fibre"]:
		ann.slots = [_item(k), null]
		Craft.notice(w, ann)
	check(Craft.discovered(w, ann, "campfire") and Craft.discovered(w, ann, "crafting_table"), "campfire and table come early")
	for k in T.ITEMS:
		ann.known[k] = true
	var tiles: Array = Notebook.layout(w, ann, size).tiles
	check(tiles.size() == T.RECIPES.size() + T.BUILDS.size(), "everything has a page")
	var fits := tiles.all(func(a): return Rect2(Vector2.ZERO, size).encloses(a.rect) and tiles.all(func(b): return a == b or not a.rect.intersects(b.rect)))
	check(fits, "and they all fit a 1280x720 screen without overlapping")
	var first: Dictionary = tiles[0]
	check(Notebook.id_at(w, ann, size, first.rect.get_center()) == first.id, "a click finds its page")
	w.my_name = "Ann"
	w._save()
	w.S = {}
	w._load_or_new()
	ann = w.S.players["Ann"]
	check(ann.known.has("vine") and ann.made is Dictionary, "discoveries are saved")


func _old_saves() -> void:
	_reset("stone_axe")
	var b := _build("campfire")
	ann.erase("known")
	ann.erase("made")
	# a half-filled rope blueprint, as saved before this update
	w.S.builds.append({"id": 950, "kind": "rope", "pos": ann.pos, "owner": "Ann", "cost": {"fibre": 2}, "need": {"fibre": 1}, "paid": 0, "placed": w.S.time, "done": false, "fuel": 0.0, "out": false})
	w._save()
	w.S = {}
	w._load_or_new()
	ann = w.S.players["Ann"]
	check(w.S.builds.size() == 1 and w.S.builds[0].kind == "campfire" and _ground_count("fibre") == 1, "an old item blueprint gives its parts back")
	check(ann.known.has("stone_axe") and ann.made.has("campfire"), "an old survivor knows what they hold and built")


# --- from nothing, in sector 1 ------------------------------------------------------

## What can be picked up, climbed, searched or cut inside the sector's line.
func _sector_sources(s) -> Dictionary:
	var out := {}
	var m = s.map
	for y in range(int(8000 * m.scale), int(17000 * m.scale), 700):
		for x in range(int(1000 * m.scale), int(13500 * m.scale), 700):
			var p := Vector2(x, y)
			if not m.inside(p):
				continue
			for spot in s.spots_near(p, 500.0):
				if m.inside(spot.pos):
					out[spot.item] = true
	for th in m.usable:
		if th.use == "palm":
			out["coconut"] = true
		elif th.use == "berries":
			out["berries"] = true
		elif th.use == "fish":
			out["_fish"] = true
		elif th.use == "water":
			out["_water"] = true
	for k in T.WRECK_LOOT:
		out[k] = true
	for k in T.SECTOR_BAGS.values():
		out[k] = true
	for y in range(-20, 21):   # the small trees are a walk from the start
		if out.has("_trees"):
			break
		for x in range(-20, 21):
			if m.decor.young_near(m.spawns[0] + Vector2(x, y) * 1000.0, 500.0).any(func(tr): return m.inside(tr[0])):
				out["_trees"] = true
				break
	return out


func _sector() -> void:
	var s = World.new()
	s.name = "UnifySector"
	s.island_id = "sector1"
	s.setup_server("user://unify_sector.save", 0.0)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://unify_sector.save"))
	t.root.add_child(s)
	s.set_process(false)
	s.set_physics_process(false)
	s._join_player(300, "Eve", "eve-key")
	var eve: Dictionary = s.S.players["Eve"]
	s.points["Eve"] = 500
	var have := _sector_sources(s)
	var held := {}       # what has been in Eve's hands
	var done := {}       # recipes and buildings made
	var hold := func(k: String) -> void:
		have[k] = true
		if not held.has(k):
			held[k] = true
			eve.slots = [s._new_item(k), null]
			Craft.notice(s, eve, true)
	var moved := true
	while moved:
		moved = false
		for k in have.keys():
			if not k.begins_with("_") and not held.has(k):
				hold.call(k)
				moved = true
		# what using things leaves behind
		var from: Array = []
		if done.has("half_coconut"):
			from.append_array(["shell", "husk"])
		if have.has("can"):
			from.append("empty_can")
		if done.has("campfire"):
			from.append("charcoal")
		if have.has("shell") and have.has("_water"):
			from.append("shell_water")
		if have.has("flint_axe") and have.has("_trees"):
			from.append_array(["log", "resin"])
		for k in from:
			if not have.has(k):
				have[k] = true
				moved = true
		for id in Craft.all_ids():
			if done.has(id):
				continue
			var parts := Craft.parts(s, id)
			if not parts.keys().all(func(k): return have.has(k)) or (Craft.place_of(id) == "table" and not done.has("crafting_table")):
				continue
			if not Craft.discovered(s, eve, id):
				continue
			done[id] = true
			moved = true
			if not T.BUILDS.has(id):
				have[Craft.makes(id)] = true
	var missing: Array = Craft.all_ids().filter(func(id): return not done.has(id))
	check(missing.is_empty(), "sector 1: every recipe and building can be discovered and made from nothing (missing %s)" % str(missing))
	check(have.has("steel") and have.has("charcoal") and have.has("torch") and have.has("pen_charcoal"), "sector 1: so can the things you find and use")
	s.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://unify_sector.save"))
