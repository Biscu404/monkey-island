extends RefCounted
## Combining, coconuts, lighting campfires, torches, burning builds and clay. Run by selftest.gd, on the small test island.

const World = preload("res://scripts/world.gd")
const Fire = preload("res://scripts/fire.gd")
const T = preload("res://scripts/tune.gd")
const Notebook = preload("res://scripts/notebook.gd")

const SAVE := "user://selftest_fire.save"

var t          # the self-test (check)
var w
var ann: Dictionary


func check(ok: bool, what: String) -> void:
	t.check(ok, what)


func run(selftest) -> void:
	t = selftest
	w = _world()
	_combining()
	_dragging()
	_coconuts()
	_lighting()
	_torches()
	_burning()
	_saving()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


func _world():
	var out = World.new()
	out.setup(true, "Ann", false)
	out.island_id = "small"
	out.save_path = SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	t.root.add_child(out)
	out.set_physics_process(false)
	ann = out.S.players["Ann"]
	return out


# --- helpers -------------------------------------------------------------------

func _reset(a := "", b := "") -> void:
	w.S.builds.clear()
	w.S.stashes.clear()
	w.S.ground.clear()
	w.map.walls.clear()
	w.S.speed = 1.0
	w.set_ap(true, 6)
	w.points["Ann"] = 40
	ann.pos = w.map.test_ground
	ann.act = ""
	ann.sel = 0
	ann.slots = [null if a == "" else w._new_item(a), null if b == "" else w._new_item(b)]


func _kind(i: int) -> String:
	return "" if ann.slots[i] == null else ann.slots[i].type


func _ground() -> Array:
	var out: Array = w.S.ground.map(func(g): return g.item.type)
	out.sort()
	return out


## A finished build right beside Ann.
func _built(kind: String) -> Dictionary:
	var at: Vector2 = ann.pos + Vector2(30, 0)
	var b := {"id": w.S.next_id, "kind": kind, "pos": at, "owner": "Ann", "cost": T.BUILDS[kind].cost.duplicate(), "need": {}, "done": false, "fuel": 0.0, "out": false, "paid": 0, "placed": w.S.time}
	w.S.next_id += 1
	w.S.builds.append(b)
	w._complete(b)
	return b if not T.BUILDS[kind].has("stash") else w.S.stashes.back()


## Press E and let the action run its full time.
func _e() -> String:
	w._on_cmd(1, "interact", 0)
	var act: String = ann.act
	if act != "":
		w._finish(ann)
	return act


## `pick`: the recipe chosen in the pop-up, when two things can make more than one.
func _drag(from: int, to: int, pick := "") -> void:
	var nr := 0
	for n in T.RECIPES.size():
		if T.RECIPES[n].id == pick:
			nr = n + 1
	w._on_cmd(1, "combine", nr * 10000 + from * 100 + to)


# --- checks --------------------------------------------------------------------

func _combining() -> void:
	_reset("coconut", "stone")
	w._on_cmd(1, "slot", 0)
	check(ann.act == "", "a whole coconut can't be eaten")
	_reset("coconut", "stone")
	_drag(0, 1)
	check(_kind(0) == "half_coconut" and _kind(1) == "stone" and _ground() == ["half_coconut"], "coconut + stone: one half in hand, one on the ground, the stone stays")
	_reset("stone", "coconut")
	_drag(0, 1)
	check(_kind(0) == "stone" and _kind(1) == "half_coconut", "dragging the stone onto the coconut does the same")
	_reset("branch", "fibre")
	_drag(1, 0, "fire_bow")
	check(_kind(0) == "fire_bow" and _kind(1) == "" and ann.slots[0].uses == 5, "branch + fibre make a fire bow with 5 fires in it")
	for k in ["husk", "dry_grass", "branch"]:
		_reset(k, "stone")
		_drag(0, 1)
		check(_kind(0) == "tinder" and _kind(1) == "stone", "tinder from %s" % k)
	_reset("can", "stone")
	_drag(0, 1)
	check(_kind(0) == "can" and _kind(1) == "stone" and w.S.ground.is_empty(), "things that don't go together stay as they are")


func _mouse(slot: int, pressed: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = pressed
	ev.position = w.slot_rect(slot, ann.slots.size(), w.hud.size).get_center()
	w._unhandled_input(ev)


## The mouse itself: press on a slot, let go on the other.
func _dragging() -> void:
	_reset("fibre", "branch")
	_mouse(0, true)
	_mouse(0, true)
	check(ann.cs == "", "pressing on a slot is not a strike")
	_mouse(1, false)
	check(w.choose.get("ids", []) == ["fishing_rod", "fire_bow"], "dragging one slot onto the other asks which of two things to make")
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = Notebook.pick_rects(2, w.hud.size)[1].get_center()
	w._unhandled_input(ev)
	check(_kind(1) == "fire_bow" and _kind(0) == "" and w.choose.is_empty() and ann.cs == "", "clicking its picture makes it")
	_reset("can", "")
	_mouse(1, true)
	_mouse(1, false)
	check(ann.sel == 1 and ann.act == "", "a click on a slot selects it")


func _coconuts() -> void:
	var whole: Dictionary = T.ITEMS.coconut
	var half: Dictionary = T.ITEMS.half_coconut
	check(half.food * 2.0 == whole.food and half.water * 2.0 == whole.water, "two halves feed like one coconut")
	_reset("half_coconut")
	ann.hunger = 40.0
	ann.thirst = 40.0
	w._on_cmd(1, "slot", 0)
	w._finish(ann)
	check(ann.hunger == 40.0 + half.food and ann.thirst == 40.0 + half.water and _kind(0) == "shell" and _ground() == ["husk"], "eating a half leaves a shell and husk")
	ann.pos = w.map.thing("water", 0).stand
	var key: String = w.map.thing("water", 0).key
	w.S.stock[key] = 5.0
	check(_e() == "fill" and _kind(0) == "shell_water" and ann.slots[0].uses == 2 and w.stock_left(key) == 3, "the shell fills at a drinking spot with two drinks")
	ann.thirst = 10.0
	w._on_cmd(1, "slot", 0)
	w._finish(ann)
	check(ann.thirst == 35.0 and _kind(0) == "shell_water", "first drink")
	w._on_cmd(1, "slot", 0)
	w._finish(ann)
	check(ann.thirst == 60.0 and _kind(0) == "", "second drink, then the shell cracks")


func _lighting() -> void:
	_reset()
	var b := _built("campfire")
	check(b.out and not w.fire_lit(b) and b.fuel > 0.0, "a finished campfire has to be lit")
	ann.slots = [w._new_item("fire_bow"), null]
	check(_e() == "", "no tinder: the fire bow does nothing")
	ann.slots = [w._new_item("fire_bow"), w._new_item("tinder")]
	check(_e() == "tinder" and b.tinder and _kind(1) == "", "lay the tinder")
	check(_e() == "ignite" and w.fire_lit(b) and ann.slots[0].uses == 4 and w.points["Ann"] == 39, "then light it: always works, 1 point, one use of the bow")
	ann.slots[0].uses = 1
	b.out = true
	b.tinder = true
	check(_e() == "ignite" and _kind(0) == "", "the bow wears out after its last fire")
	b.out = true
	b.tinder = true
	ann.slots = [w._new_item("flint"), w._new_item("steel")]
	check(_e() == "ignite" and w.fire_lit(b) and _kind(0) == "flint" and _kind(1) == "steel", "flint and plane steel light it and don't wear out")
	b.out = true
	b.tinder = true
	ann.slots = [w._new_item("flint"), null]
	check(_e() == "", "flint alone lights nothing")
	w.points["Ann"] = 0
	ann.slots = [w._new_item("fire_bow"), null]
	check(_e() == "" and not w.fire_lit(b), "no points: no fire")
	w.points["Ann"] = 5
	_e()
	w._burn(b.fuel + 1.0)
	check(not w.fire_lit(b) and not b.tinder, "it goes out when the wood is gone")
	b = _built("campfire")
	b.tinder = false
	check(w.S.wreck.has("steel"), "the wreck has plane steel")


func _torches() -> void:
	_reset("torch")
	ann.pos = w.map.wreck + Vector2(0, 40)
	w.S.time = 9.0 * 3600.0
	check(_e() == "torch_plane" and _kind(0) == "torch_lit", "on the first day a torch lights at the plane")
	ann.slots = [w._new_item("torch"), null]
	w.S.time = T.DAY + 9.0 * 3600.0
	check(_e() != "torch_plane" and _kind(0) == "torch", "on the second day the plane is out")
	_reset()
	var b := _built("campfire")
	ann.slots = [w._new_item("torch_lit"), null]
	check(_e() == "ignite" and w.fire_lit(b) and _kind(0) == "torch_lit" and w.points["Ann"] == 39, "a lit torch lights a campfire without tinder")
	ann.slots = [w._new_item("torch"), null]
	check(_e() == "torch" and _kind(0) == "torch_lit", "a torch lights at a fire")
	Fire.tick(w, T.TORCH_SECS - 1.0)
	check(_kind(0) == "torch_lit", "it burns for a few minutes")
	Fire.tick(w, 2.0)
	check(_kind(0) == "", "then it is gone")
	_reset("torch_lit")
	w._on_cmd(1, "drop", 0)
	Fire.tick(w, T.TORCH_SECS + 1.0)
	check(w.S.ground.is_empty(), "a torch on the ground burns out too")


func _burning() -> void:
	_reset("torch_lit")
	var b := _built("leaf_wall")
	check(_e() == "burn" and Fire.burning(b), "a torch sets a leaf wall alight")
	Fire.tick(w, 30.0)
	check(w.S.builds.size() == 1, "it burns slowly")
	Fire.tick(w, T.BURN_SECS.leaf_wall)
	check(w.S.builds.is_empty() and w.map.walls.is_empty(), "and then it is gone")
	b = _built("leaf_wall")
	_e()
	ann.slots = [w._new_item("bottle"), null]
	check(_e() == "douse" and not Fire.burning(b) and _kind(0) == "", "water puts it out")
	_reset("torch_lit")
	b = _built("log_wall")
	check(_e() == "", "a log wall doesn't burn")
	ann.slots = [w._new_item("resin"), w._new_item("torch_lit")]
	check(_e() == "resin" and b.resin, "unless someone smears resin on it")
	ann.sel = 1
	check(_e() == "burn", "then it does")
	_reset("clay")
	b = _built("leaf_wall")
	check(_e() == "clay" and Fire.clayed(w, b), "clay goes on a wall")
	ann.slots = [w._new_item("torch_lit"), null]
	check(_e() == "", "clay makes it fireproof")
	w.S.time += T.CLAY_DAYS * T.DAY + 1.0
	check(_e() == "burn", "until it washes off")
	_reset("torch_lit")
	var st := _built("leaf_stash")
	st.items = [w._new_item("can")]
	check(_e() == "burn", "a leaf stash burns too")
	Fire.tick(w, T.BURN_SECS.leaf_stash + 1.0)
	check(w.S.stashes.is_empty() and _ground() == ["can"], "the stash is lost, what was in it lies there")
	var found := 0
	for s in w.spots_near(w.map.test_ground, 4000.0):
		if s.item == "clay":
			found += 1
	check(found >= 10, "there is clay at the lake and stream banks (%d spots)" % found)
	for p in w.spots_near(w.map.test_ground, 4000.0).filter(func(s): return s.item == "clay"):
		if not w.map.walkable(p.pos):
			check(false, "clay you can't reach at %s" % p.pos)


func _saving() -> void:
	_reset("torch_lit", "shell_water")
	var b := _built("leaf_wall")
	b["clay"] = w.S.time + T.DAY
	ann.slots[0].left = 100.0
	w._save()
	var again = World.new()
	again.setup(true, "Ann", false)
	again.island_id = "small"
	again.save_path = SAVE
	t.root.add_child(again)
	again.set_physics_process(false)
	var p: Dictionary = again.S.players["Ann"]
	check(p.slots[0].left == 100.0 and p.slots[1].type == "shell_water" and Fire.clayed(again, again.S.builds[0]), "torches, shells and clay are saved")
	again.queue_free()
	# an island saved before fire: lit campfires stay lit, and the wreck gets its steel
	again = World.new()
	again.setup(true, "Ann", false)
	again.island_id = "small"
	again.save_path = SAVE
	w.S.wreck.erase("steel")
	w.S.builds.append({"id": 999, "kind": "campfire", "pos": ann.pos, "owner": "Ann", "cost": {}, "need": {}, "done": true, "fuel": 100.0, "out": false})
	w._save()
	t.root.add_child(again)
	again.set_physics_process(false)
	check(again.S.wreck.steel == T.WRECK_LOOT.steel and again.S.builds.any(func(x): return x.id == 999 and again.fire_lit(x)), "old saves load")
	again.queue_free()
