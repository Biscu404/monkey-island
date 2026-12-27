extends RefCounted
## Making things: the wheel, blueprints on the ground, the crafting table's menu, old saves, and every recipe
## reachable from nothing in sector 1. Run by selftest.gd.

const World = preload("res://scripts/world.gd")
const T = preload("res://scripts/tune.gd")
const Craft = preload("res://scripts/craft.gd")
const Wheel = preload("res://scripts/wheel.gd")
const TableMenu = preload("res://scripts/table_menu.gd")

const SAVE := "user://selftest_make.save"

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
	_discovery()
	_blueprints()
	_no_doubles()
	_calling_off()
	_wheel()
	_table()
	_table_menu()
	_old_saves()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	_sector()


# --- helpers ---------------------------------------------------------------------

func _item(kind: String) -> Dictionary:
	return w._new_item(kind)


func _reset(a := "", b := "") -> void:
	w.S.builds.clear()
	w.S.corpses.clear()   # a body from an earlier death would take E first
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
	w.paid["Ann"] = T.SURVIVOR_MAX   # crafting XP must not add level points here
	w.set_ap(true, 6)
	w._close_crafting()


func _kind(i: int) -> String:
	return "" if ann.slots[i] == null else ann.slots[i].type


func _held() -> Array:
	var out: Array = ann.slots.filter(func(it): return it != null).map(func(it): return it.type)
	out.sort()
	return out


func _ground_count(kind: String) -> int:
	return w.S.ground.filter(func(g): return g.item.type == kind).size()


## Runs whatever action was started to its end.
func _finish() -> String:
	var act: String = ann.act
	if act != "":
		w._finish(ann)
	return act


func _e() -> String:
	w._on_cmd(1, "interact", 0)
	return _finish()


## A blueprint of `kind` beside Ann, or {} if it was refused.
func _place(kind: String) -> Dictionary:
	var before: int = w.S.builds.size()
	w._on_build(1, kind, ann.pos + Vector2(30, 0))
	return {} if w.S.builds.size() == before else w.S.builds.back()


## Takes one `kind` into a free hand and adds it with E.
func _add(kind: String) -> String:
	var i: int = w._free_slot(ann)
	ann.slots[i] = _item(kind)
	ann.sel = i
	return _e()


func _table_at() -> Dictionary:
	var b := {"id": w.S.next_id, "kind": "crafting_table", "pos": ann.pos + Vector2(40, 0), "owner": "Ann", "cost": T.BUILDS.crafting_table.cost.duplicate(), "need": {},
		"parts": [], "paid": 0, "placed": w.S.time, "done": true, "fuel": 0.0, "out": false}
	w.S.next_id += 1
	w.S.builds.append(b)
	return b


func _menu(b: Dictionary, act: String, slot := -1, recipe := "", n := -1) -> String:
	w._on_cmd(1, "table", {"id": b.id, "do": act, "slot": slot, "recipe": recipe, "n": n})
	return _finish()


func _click(at: Vector2, button := MOUSE_BUTTON_LEFT) -> void:
	for pressed in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = button
		ev.pressed = pressed
		ev.position = at
		w._unhandled_input(ev)


func _key(code: Key) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.pressed = true
	w._unhandled_input(ev)


# --- the checks -------------------------------------------------------------------

func _rule() -> void:
	check(Craft.table_ids() == ["rope", "plank", "stone_axe", "stone_pickaxe"], "rope, planks, the stone axe and stone pickaxe need the table")
	check(T.RECIPES.all(func(r): return r.parts.keys().all(func(k): return T.ITEMS.has(k)) and T.ITEMS.has(r.makes)), "every recipe is made of real items")
	check(Craft.parts(w, "flint_axe") == {"branch": 1, "flint": 1, "fibre": 1} and Craft.parts(w, "stone_axe") == {"branch": 1, "stone": 2, "rope": 1}, "the flint axe takes fibre, the higher stone axe rope and two stones")
	var on_wheel: Array = []
	for g in T.WHEEL:
		for id in g.ids:
			if id != "plant":   # planting is on the wheel but makes nothing
				on_wheel.append_array(Craft.variants(id))
	var ground := Craft.all_ids().filter(func(id): return Craft.place_of(id) == "ground")
	check(ground.all(func(id): return on_wheel.count(id) == 1) and on_wheel.size() == ground.size(), "everything that isn't table work is on the wheel once")
	check(T.WHEEL.map(func(g): return g.name) == ["Tools", "Fire", "Camp", "Building", "Animals", "Fight"], "six groups")
	for id in ground:
		var pics: Array = w.Art.BUILD_PARTS.get(id, [])
		check(w.Art.BUILD_ART.has(id) and w.Art.BUILD_FOOT.has(id) and Craft.parts(w, id).keys().all(func(k): return pics.any(func(p): return p[0] == k)), "%s: a blueprint picture for every part" % id)
		check(pics.all(func(p): return ResourceLoader.exists("res://art/builds/%s_part_%s_%d.png" % [id, p[0], p[1]])) and ResourceLoader.exists("res://art/builds/%s_outline.png" % id), "%s: and the files are there" % id)


func _discovery() -> void:
	_reset()
	var seen := func() -> Array: return Craft.all_ids().filter(func(id): return Craft.discovered(w, ann, id))
	var first: Array = seen.call()
	first.sort()
	check(first.is_empty(), "a new survivor has discovered nothing (%s)" % str(first))
	ann.slots = [_item("branch"), null]
	Craft.notice(w, ann)
	var with_branch: Array = seen.call()
	var uses_branch: Array = Craft.all_ids().filter(func(id): return Craft.variants(id).any(func(v): return Craft.parts(w, v).has("branch")))
	with_branch.sort()
	uses_branch.sort()
	check(not with_branch.is_empty() and with_branch == uses_branch, "one branch shows what uses a branch and nothing else (%s)" % str(with_branch))
	w._die(ann, "test")
	w.respawn_at.clear()
	w._join_player(1, "Ann")
	ann = w.S.players["Ann"]
	check(seen.call().is_empty(), "the next survivor knows nothing again")
	ann.slots = [_item("log"), null]
	Craft.notice(w, ann)
	check(Craft.discovered(w, ann, "plank") and Craft.discovered(w, ann, "crafting_table") and Craft.discovered(w, ann, "log_wall"), "one part held is enough to see it")
	check(not Craft.discovered(w, ann, "chest"), "the rest stays hidden")
	ann.slots = [_item("husk"), null]
	Craft.notice(w, ann)
	check(Craft.discovered(w, ann, "tinder_husk"), "any kind of tinder material shows tinder")
	w.my_name = "Ann"
	w._save()
	w.S = {}
	w._load_or_new()
	ann = w.S.players["Ann"]
	check(ann.known.has("log") and ann.made is Dictionary, "discoveries are saved")


func _blueprints() -> void:
	# every small thing, filled in the recipe's order and backwards
	for r in T.RECIPES:
		if r.at != "ground":
			continue
		var order: Array = []
		for k in r.parts:
			for n in r.parts[k]:
				order.append(k)
		for way in 2:
			_reset()
			var b := _place(r.id)
			check(not b.is_empty() and w.points["Ann"] == 40 - r.get("points", 0), "%s: placed, its points paid" % r.id)
			if b.is_empty():
				continue
			for i in order.size():
				check(_add(order[i]) == "add", "%s: %s goes in with E" % [r.id, order[i]])
			var got: int = _held().count(r.makes) + _ground_count(r.makes)
			check(got == r.get("count", 1) and w.S.builds.is_empty(), "%s: made, the blueprint is gone" % r.id)
			check(w.points["Ann"] == 40 - r.get("points", 0), "%s: nothing more to pay" % r.id)
			if r.has("keep"):
				check(_held().has(r.keep), "%s: the %s comes back to your hand" % [r.id, r.keep])
			order.reverse()

	_reset()
	_place("half_coconut")
	_add("stone")
	_add("coconut")
	check(_held() == ["half_coconut", "stone"] and _ground_count("half_coconut") == 1, "coconut halves: one in hand, one on the ground, and the stone back")

	# one tinder blueprint takes whichever of the three you have
	for k in ["husk", "dry_grass", "branch"]:
		_reset()
		var b := _place("tinder_husk")
		_add("stone")
		check(_add(k) == "add" and _held() == ["stone", "tinder"] and b.kind.begins_with("tinder"), "tinder from %s" % k)

	# a flint knife does for the stone, in either order, and comes back as worn as it was
	for order in [["flint_knife", "dry_grass"], ["husk", "flint_knife"], ["flint_knife", "branch"]]:
		_reset()
		var b := _place("tinder_husk")
		for k in order:
			ann.slots = [_item(k), null]
			if k == "flint_knife":
				ann.slots[0]["uses"] = 7
			ann.sel = 0
			check(_e() == "add", "%s goes into tinder" % k)
		var got: Array = ann.slots.filter(func(it): return it != null and it.type == "flint_knife")
		check(_held().has("tinder") and got.size() == 1 and int(got[0].uses) == 7, "tinder with a knife: %s" % str(order))

	_reset("can")
	var b := _place("fibre")
	check(_e() == "" and _kind(0) == "can" and b.need == b.cost, "the wrong thing is not taken")
	ann.slots = [_item("vine"), null]
	ann.pos = b.pos + Vector2(400, 0)
	check(_e() != "add", "too far away, nothing goes in")
	ann.pos = w.map.test_ground

	_reset()
	w.points["Ann"] = 0
	check(_place("flint_axe").is_empty() and w.points["Ann"] == 0, "no points, no blueprint")
	_reset()
	ann.pos = w.map.test_ground
	w.S.prices = "B"
	b = _place("flint_axe")
	check(b.cost == T.PRICES_B.flint_axe, "a blueprint takes the island's prices")
	w.S.prices = "A"


## One of each material: a blueprint full of one thing turns a second one away, and two of a kind make nothing.
func _no_doubles() -> void:
	var bad: Array = []
	for id in Craft.all_ids():
		if Craft.place_of(id) != "ground" or T.BUILDS.has(id):
			continue
		var cost := Craft.parts(w, id)
		for k in cost:
			var b := {"kind": id, "done": false, "cost": cost.duplicate(), "need": cost.duplicate()}
			b.need[k] = 0
			if Craft.fits(w, b, k) != "":
				bad.append("%s takes %s twice" % [id, k])
	check(bad.is_empty(), "no recipe takes one material in place of another (%s)" % str(bad))
	_reset()
	var fibre := _place("fibre")
	_add("vine")
	check(fibre.need == {"vine": 0, "palm_leaf": 1} and _add("vine") != "add" and w.S.builds.has(fibre), "a second vine does not make fibre")


func _calling_off() -> void:
	_reset()
	var b := _place("torch")
	_add("branch")
	var born: float = b.parts[0].born
	w.S.time += 100.0
	_add("fibre")
	check(w.points["Ann"] == 39 and b.parts.size() == 2, "a torch with two of its four parts")
	check(w.missing_text(b) != "" and w.break_target(ann).get("id", -1) == b.id, "it shows what is missing and X finds it")
	w._on_cmd(1, "finish", 0)
	_finish()
	check(w.S.builds.is_empty() and w.points["Ann"] == 40 and _ground_count("branch") == 1 and _ground_count("fibre") == 1, "X removes your blueprint and gives everything back")
	check(w.S.ground.any(func(g): return g.item.type == "branch" and g.item.born == born), "the very same items")

	_reset()
	b = _place("leaf_stash")
	_add("palm_leaf")
	w._on_cmd(1, "finish", 0)
	_finish()
	check(_ground_count("palm_leaf") == 1 and w.points["Ann"] == 40, "a building's blueprint too")


func _wheel() -> void:
	var size := Vector2(1280, 720)
	var screen := Rect2(Vector2.ZERO, size)
	for g in T.WHEEL.size():
		var l := Wheel.layout(size, g)
		var boxes: Array = l.items.map(func(i): return Rect2(i.at - Vector2.ONE * Wheel.SPOT / 2.0, Vector2.ONE * Wheel.SPOT))
		check(boxes.all(func(a): return screen.encloses(a) and boxes.all(func(c): return a == c or a.get_center().distance_to(c.get_center()) >= Wheel.SPOT)) and screen.encloses(l.paper), "%s fits the screen without overlapping" % T.WHEEL[g].name)
		check(l.items.all(func(i): return Wheel.hit(size, g, i.at) == {"item": i.id}), "%s: a click finds its thing" % T.WHEEL[g].name)
	_reset()
	ann.pos = w.map.test_ground
	size = w.hud.size
	w.wheel_group = 0
	_key(KEY_B)
	check(w.wheel_open, "B opens the wheel")
	ann.known = {"flint": true}   # the flint axe shows once one of its parts has been held
	var l := Wheel.layout(size, 0)
	_click(l.items[T.WHEEL[0].ids.find("pen_charcoal")].at)
	check(w.wheel_open and w.build_mode == "", "a '?' can't be picked")
	_click(l.items[T.WHEEL[0].ids.find("flint_axe")].at)
	check(not w.wheel_open and w.build_mode == "flint_axe" and ann.cs == "", "picking a thing gives its blueprint, and is no punch")
	_key(KEY_ESCAPE)
	check(w.build_mode == "", "Esc puts it away")
	_key(KEY_B)
	_click(l.tabs[1].get_center())
	check(w.wheel_group == 1 and w.wheel_open, "a tab changes the group")
	_click(Vector2(20, 400))
	check(not w.wheel_open and ann.cs == "", "a click beside the wheel closes it")
	w.wheel_group = 0


func _table() -> void:
	_reset("fibre")
	var table := _table_at()
	check(w.find_target(ann.pos, "Ann").get("kind", "") == "table", "E finds the table")
	check(_menu(table, "put", 0, "rope") == "put" and table.on.size() == 1 and _kind(0) == "", "a fibre goes on the table")
	check(_menu(table, "takeback", -1, "", 0) == "takeback" and table.on.is_empty() and _kind(0) == "fibre", "and can be taken back")
	_menu(table, "put", 0, "rope")
	ann.slots = [_item("log"), _item("fibre")]
	check(_menu(table, "put", 0, "plank") == "" and _kind(0) == "log", "one thing at a time: the rope first")
	_menu(table, "put", 1, "rope")
	check(table.on.is_empty() and table.ready.size() == 1 and table.ready[0].type == "rope" and ann.made.has("rope"), "two fibre become rope, which waits on the table")
	check(_menu(table, "put", 0, "plank") == "", "pick it up before the next one")
	check(_menu(table, "pickup", -1, "", 0) == "pickup" and table.ready.is_empty() and _held() == ["log", "rope"], "and it is yours")
	_menu(table, "put", 0 if _kind(0) == "log" else 1, "plank")
	check(table.ready.size() == 2, "a log becomes two planks")
	ann.slots = [_item("can"), null]
	table.ready = []
	check(_menu(table, "put", 0, "rope") == "" and _kind(0) == "can", "the table refuses what it can't use")
	ann.slots = [_item("fibre"), _item("fibre")]
	ann.pos = table.pos + Vector2(400, 0)
	check(_menu(table, "put", 0, "rope") == "", "too far away, nothing happens")
	w._on_cmd(1, "table", {"id": "x", "do": 4})
	w._on_cmd(1, "table", {"id": table.id, "do": "break", "slot": 9})
	check(ann.act == "", "nonsense from a client is ignored")
	w.S.prices = "B"
	ann.pos = table.pos + Vector2(-35, 0)
	_menu(table, "put", 0, "rope")
	_menu(table, "put", 1, "rope")
	check(table.on.size() == 2 and table.ready.is_empty(), "at prices B rope waits for a third fibre")
	w.S.prices = "A"
	table.ready = [_item("plank")]
	ann.slots = [null, null]
	w._on_cmd(1, "finish", 0)
	_finish()
	check(_ground_count("fibre") == 2 and _ground_count("plank") >= 1, "breaking the table drops what was on it")


func _table_menu() -> void:
	_reset("fibre", "fibre")
	var table := _table_at()
	var size: Vector2 = w.hud.size
	w.table_pick = "rope"
	_key(KEY_E)
	check(w.table_id == table.id and ann.act == "", "E opens the table's menu")
	var l := TableMenu.layout(w, table, size, "rope", 2)
	check(Rect2(Vector2.ZERO, size).encloses(l.panel) and l.cards.size() == 4 and l.spots.size() == 2 and l.slots.size() == 2, "rope, planks and the stone axe, a place for each part, your two slots")
	_click(l.slots[0].get_center())
	_finish()
	check(table.on.size() == 1 and ann.cs == "", "a click on a slot puts that part on")
	l = TableMenu.layout(w, table, size, "rope", 2)
	_click(l.spots[0].rect.get_center())
	_finish()
	check(table.on.is_empty() and _held() == ["fibre", "fibre"], "a click on the part takes it back")
	_key(KEY_E)
	_finish()
	_key(KEY_E)
	_finish()
	check(table.get("ready", []).size() == 1, "E twice makes the rope")
	_key(KEY_E)
	_finish()
	check(_held() == ["rope"], "E again picks it up")
	_click(l.cards[1].rect.get_center())
	check(w.table_pick == "plank", "a click on a card shows that recipe")
	_key(KEY_ESCAPE)
	check(w.table_id == 0, "Esc closes the menu")
	_key(KEY_E)
	ann.pos = table.pos + Vector2(200, 0)
	w._update_pointing()
	check(w.table_id == 0, "walking away closes it")


func _old_saves() -> void:
	_reset()
	var half := {"type": "unfinished", "of": "torch", "parts": [_item("branch"), _item("resin")], "paid": 1, "born": w.S.time}
	ann.slots = [half, null]
	w.points["Ann"] = 39
	w.S.ground.append({"id": 960, "pos": ann.pos, "item": half.duplicate(true)})
	w.S.stashes.append({"id": 961, "kind": "leaf_stash", "pos": ann.pos + Vector2(80, 0), "owner": "Ann", "items": [half.duplicate(true)]})
	# half-filled blueprints: an axe from before the dragging system, and table work that was once built on the ground
	for k in [["flint_axe", {"branch": 1, "flint": 1, "fibre": 1}, {"branch": 0, "flint": 1, "fibre": 1}], ["rope", {"fibre": 2}, {"fibre": 1}]]:
		w.S.builds.append({"id": w.S.next_id, "kind": k[0], "pos": ann.pos, "owner": "Ann", "cost": k[1], "need": k[2], "paid": 0, "placed": w.S.time, "done": false, "fuel": 0.0, "out": false})
		w.S.next_id += 1
	w.my_name = "Ann"
	w._save()
	w.S = {}
	w._load_or_new()
	ann = w.S.players["Ann"]
	check(_held() == ["branch", "resin"] and w.points["Ann"] == 40, "a half-made thing in your hand is its parts again, and the point comes back")
	check(w.S.stashes[0].items.size() == 2 and _ground_count("unfinished") == 0 and _ground_count("resin") == 1, "in stashes and on the ground too")
	check(w.S.builds.map(func(b): return b.kind) == ["flint_axe"] and _ground_count("fibre") == 1, "an old axe blueprint stays; table work gives its parts back")
	ann.asleep = false
	ann.cs = ""
	w._on_cmd(1, "finish", 0)
	_finish()
	check(_ground_count("branch") == 2, "and calling off an old blueprint returns what it had counted")
	# a batch blueprint from the other build: asks for many, holds what was put in
	_reset()
	w.points["Ann"] = 30
	w.S.builds.append({"id": w.S.next_id, "kind": "pen", "pos": ann.pos, "owner": "Ann", "cost": {"branch": 21, "flint": 21}, "need": {"branch": 20, "flint": 21}, "paid": 5, "quantity": 21, "stock": [_item("branch")], "placed": w.S.time, "done": false, "fuel": 0.0, "out": false})
	w.S.next_id += 1
	w._save()
	w.S = {}
	w._load_or_new()
	check(w.S.builds.is_empty() and _ground_count("branch") == 1 and _ground_count("flint") == 0 and w.points["Ann"] == 35, "a batch blueprint gives back only what was put in, and its points")
	# a campfire from when it took dry grass, and a fibre that took two vines
	_reset()
	var fire := {"id": 970, "kind": "campfire", "pos": ann.pos, "owner": "Ann", "cost": {"branch": 2, "stone": 2, "dry_grass": 1}, "need": {"branch": 0, "stone": 1, "dry_grass": 0}, "paid": 0, "placed": w.S.time, "done": false, "fuel": 0.0, "out": false}
	var twice := {"id": 971, "kind": "fibre", "pos": ann.pos + Vector2(60, 0), "owner": "Ann", "cost": {"vine": 1, "palm_leaf": 1}, "need": {"vine": -1, "palm_leaf": 1}, "parts": [_item("vine"), _item("vine")], "paid": 0, "placed": w.S.time, "done": false, "fuel": 0.0, "out": false}
	w.S.builds.append_array([fire, twice])
	w._save()
	w.S = {}
	w._load_or_new()
	fire = w._find_by_id(w.S.builds, 970)
	twice = w._find_by_id(w.S.builds, 971)
	check(fire.need == {"branch": 0, "stone": 1} and not fire.done and _ground_count("dry_grass") == 1, "an old campfire gives the grass back and waits for its stone")
	check(twice.need == {"vine": 0, "palm_leaf": 1} and twice.parts.size() == 1 and _ground_count("vine") == 1, "a doubled vine comes back")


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
	if m.decor.palms_near(m.spawns[0], 100000.0).any(func(x): return m.inside(x.pos)):
		out["coconut"] = true   # the wild palms carry them
	for th in m.usable:
		if th.use == "berries":
			out["berries"] = true
		elif th.use == "fish":
			out["_fish"] = true
		elif th.use == "water":
			out["_water"] = true
	for home in m.animal_homes:   # chickens drop feathers, crabs leave claws
		out[{"chicken": "feather_white", "crab": "red_claw", "parrot_red": "feather_red", "parrot_blue": "feather_blue", "lizard": "lizard_tail"}[home.kind]] = true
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
	s.name = "MakeSector"
	s.island_id = "sector1"
	s.setup_server("user://make_sector.save", 0.0)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://make_sector.save"))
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
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://make_sector.save"))
