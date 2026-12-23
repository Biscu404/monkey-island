extends RefCounted
## What Biscu asked for after playing: one section per group. Run by selftest.gd, on the small test island.

const World = preload("res://scripts/world.gd")
const Debug = preload("res://scripts/debug.gd")
const DebugMenu = preload("res://scripts/debug_menu.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_playtest.save"

var t          # the self-test (check)
var w
var ann: Dictionary
var bob: Dictionary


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
	w.set_physics_process(false)   # time moves only when a check says so
	w._join_player(61, "Bob")
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	bob.peer = 0
	_fighting()
	_items()
	_building()
	_world()
	_debug()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


# --- helpers -------------------------------------------------------------------

func _reset() -> void:
	w.S.builds.clear()
	w.S.stashes.clear()
	w.S.ground.clear()
	w.S.picked.clear()
	w.S.cut.clear()
	w.S.fx.clear()
	w.map.walls.clear()
	for p in [ann, bob]:
		p.act = ""
		p.cs = ""
		p.slots = [null, null]
		p.sel = 0
		p.stash = 0
		p.chest = 0
		p.asleep = false
		p.down = false
		p.downs = 0
		p.calm_t = 0.0
		p.input = Vector2.ZERO
		p.want_aim = Vector2.ZERO
		p.want_guard = false
		p.want_strike = false
		p.guard_cd = 0.0
		p.swing = 0.0
		p.buf = ""
		p.stam = T.STAM_MAX
		p.hp = 100.0
		p.hunger = 70.0
		p.thirst = 70.0
		w.points[p.name] = 40
	w.set_ap(true, 6)
	w.S.speed = 1.0
	ann.pos = w.map.test_ground
	bob.pos = w.map.test_ground + Vector2(30, 0)
	ann.aim = Vector2(1, 0)
	bob.aim = Vector2(-1, 0)


func _item(kind: String) -> Dictionary:
	return w._new_item(kind)


## Runs one survivor's clock on for `sec` real seconds.
func _tick(p: Dictionary, sec: float) -> void:
	for i in int(round(sec / 0.02)):
		w._tick_player(p, 0.02, 0.0)


# --- items ---------------------------------------------------------------------

func _items() -> void:
	# pointing: that one, else the nearest
	_reset()
	w.S.ground.append({"id": 700, "pos": ann.pos + Vector2(12, 0), "item": _item("can")})
	w.S.ground.append({"id": 701, "pos": ann.pos + Vector2(40, 0), "item": _item("bottle")})
	var p: Dictionary = w.point_at_ground(ann.pos, ann.pos + Vector2(41, 3))
	check(p == {"kind": "ground", "id": 701}, "the mouse on the farther item points at it")
	check(w.point_at_ground(ann.pos, ann.pos + Vector2(0, -90)).is_empty(), "the mouse on empty ground points at nothing")
	w._on_cmd(1, "interact", p)
	w._finish(ann)
	check(ann.slots[0] != null and ann.slots[0].type == "bottle" and w.S.ground.size() == 1, "E takes exactly the one pointed at")
	w._on_cmd(1, "interact", 0)
	w._finish(ann)
	check(ann.slots[1] != null and ann.slots[1].type == "can", "without pointing, the nearest")
	_reset()
	w.S.ground.append({"id": 702, "pos": ann.pos + Vector2(500, 0), "item": _item("can")})
	w._on_cmd(1, "interact", {"kind": "ground", "id": 702})
	check(ann.act == "", "pointing out of reach takes nothing")
	for junk in [{"kind": "ground", "id": "x"}, {"kind": "stash", "id": 1}, {"kind": "spot", "key": 3}, {}]:
		w._on_cmd(1, "interact", junk)
	check(ann.act == "", "nonsense from a client is ignored")

	# in a chest
	_reset()
	w.S.stashes.append({"id": 710, "kind": "chest", "pos": ann.pos + Vector2(30, 0), "owner": "Ann", "items": [_item("can"), _item("bottle"), _item("coconut")]})
	w._on_cmd(1, "interact", {"kind": "stash", "id": 710, "i": 2})
	w._finish(ann)
	check(ann.slots[0] != null and ann.slots[0].type == "coconut" and w.S.stashes[0].items.size() == 2, "from a chest, exactly the one pointed at")
	w._on_cmd(1, "interact", {"kind": "stash", "id": 710, "i": 1})
	w.S.stashes[0].items.pop_back()   # somebody else takes it first
	w._finish(ann)
	check(ann.slots[1] == null and w.S.stashes[0].items.size() == 1, "gone meanwhile: you don't get a different one")
	var cells: Array = w.stash_view_cells(w.S.stashes[0], Vector2(1280, 720))
	check(cells.size() == w.stash_slots(w.S.stashes[0]), "the opened view has a box for every space")

	# the selection after dropping or using up
	_reset()
	ann.slots = [_item("can"), _item("bottle")]
	ann.sel = 1
	w._on_cmd(1, "drop", 0)
	check(ann.sel == 0, "after dropping, the first slot that holds something is selected")
	_reset()
	ann.slots = [_item("can"), _item("bottle")]
	w._on_cmd(1, "slot", 0)
	w._finish(ann)
	check(ann.slots[0] == null and ann.sel == 1, "after eating it up too")
	_reset()
	ann.slots = [null, _item("flint_axe")]
	ann.sel = 1
	ann.slots[1].uses = 1
	w._wear(ann)
	check(ann.slots[1] == null and ann.sel == 1, "with nothing left, the selection stays")
	_reset()
	ann.slots = [_item("can"), _item("bottle")]
	w.my_name = "Ann"
	var q := InputEventKey.new()
	q.physical_keycode = KEY_Q
	q.pressed = true
	w._unhandled_input(q)
	q.echo = true
	for i in 5:
		w._unhandled_input(q)
	check(ann.slots[0] == null and ann.slots[1] != null, "holding Q drops one item, not two")

	# the number again: food is eaten, anything else is put away
	_reset()
	ann.slots = [_item("branch"), _item("can")]
	w._on_cmd(1, "slot", 0)
	check(ann.sel == -1 and w._weapon(ann).label == "Fists" and ann.slots[0] != null, "pressing the selected number again selects nothing")
	w._on_cmd(1, "drop", 0)
	w._on_cmd(1, "store", 0)
	w._on_cmd(1, "give", 0)
	check(ann.slots[0] != null and ann.slots[1] != null and ann.act == "", "with nothing selected there is nothing to drop, store or give")
	w._on_cmd(1, "slot", 0)
	check(ann.sel == 0 and w._weapon(ann).label == "Branch", "and once more takes it back")
	w._on_cmd(1, "slot", 1)
	w._on_cmd(1, "slot", 1)
	check(ann.act == "eat", "with food selected, the number again still eats it")

	# the card
	var card := " | ".join(w.item_card("stone_axe", {"type": "stone_axe", "born": w.S.time, "uses": 7}))
	check("Damage 10-14, heavy 20-28" in card and "Uses left: 7 of %d" % T.TOOLS.stone_axe.uses in card, "the card: what it is for, damage and uses (%s)" % card)
	check("Food +20, Water +5" in " ".join(w.item_card("coconut")), "food shows what it gives")
	for k in T.ITEMS:
		check(T.ITEM_USE.has(k) and w.item_card(k).size() >= 2, "%s has a card" % k)
	for k in T.BUILDS:
		check(w.item_card(k).size() >= 2, "the %s recipe has a card" % k)

	# the spot on the edge of its square: taking it used to say someone else got there first
	_reset()
	var strays := 0
	var bad := 0
	for island in [w.map, World.IslandMap.get_map("big")]:
		var k := Vector2i((island.spawns[0] / island.decor.CELL).floor())
		for y in range(-3, 4):
			for x in range(-3, 4):
				for m in island.decor.cell(k + Vector2i(x, y)).mats:
					if Vector2i((m[0] / island.decor.CELL).floor()) == k + Vector2i(x, y):
						continue
					strays += 1
					bad += int(not island.decor.mats_in(Rect2(m[0] - Vector2.ONE, Vector2.ONE * 2.0)).has(m))
	check(strays > 0 and bad == 0, "spots that lie over the edge of their square are still found where they are (%d)" % strays)


# --- world ---------------------------------------------------------------------

func _world() -> void:
	# leaves and vines come back in a quarter of a day, the rest as before
	_reset()
	var key := Vector2i(5, 5)
	w.S.time = 10.0 * T.DAY
	w.S.picked[key] = w.S.time - 0.26 * T.DAY
	check(w._spot_ready(key, 0.0, 1.0, "vine") and w._spot_ready(key, 0.0, 1.0, "palm_leaf") and not w._spot_ready(key, 0.0, 1.0, "stone"), "vines and palm leaves grow back in a quarter of a day")
	w.S.picked[key] = w.S.time - 0.24 * T.DAY
	check(not w._spot_ready(key, 0.0, 1.0, "vine"), "and not sooner")

	for island in [w.map, World.IslandMap.get_map("big")]:
		var spots: Array = island.decor.spawn_flint()
		var found: int = spots.filter(func(p): return island.decor.mats_in(Rect2(p - Vector2.ONE, Vector2.ONE * 2.0)).any(func(m): return m[1] == "flint")).size()
		check(spots.size() == island.spawns.size() * T.SPAWN_FLINT and found >= spots.size() * 3 / 4, "%s: flint on the beach nearest every spawn (%d of %d)" % [island.id, found, spots.size()])
	var big = World.IslandMap.get_map("big")
	var flint := 0
	var stone := 0
	for c in big.decor.spawn_flint():
		for m in big.decor.mats_in(Rect2(c - Vector2.ONE * 700.0, Vector2.ONE * 1400.0)):
			if big.decor.ground_at(m[0]) == "sand" and m[2] > 0.0:
				flint += int(m[1] == "flint")
				stone += int(m[1] == "stone")
	var share := float(flint) / maxf(1.0, flint + stone)
	check(share > 0.23 and share < 0.43, "about 1 in 3 beach stones is flint (%d of %d)" % [flint, flint + stone])
	check(T.BRANCH_GROUND_SIZE < 34.0, "no branch on the ground is longer than a survivor is tall")

	# fishing: anywhere round the spot, on your feet
	_reset()
	var spot = null
	for th in w.map.usable:
		if th.use == "fish":
			spot = th
	ann.asleep = false
	ann.peer = 1
	ann.slots = [_item("fishing_rod"), null]
	ann.pos = spot.stand + Vector2(-70, 0)
	check(w.find_target(ann.pos, "Ann").get("kind", "") == "fish", "you can cast from anywhere round the spot")
	w._on_cmd(1, "interact", 0)
	check(ann.act == "fish", "and start fishing there")
	ann.input = Vector2(0, 1)
	var from: Vector2 = ann.pos
	_tick(ann, 0.2)
	check(ann.act == "fish" and ann.pos != from, "walking about in the area keeps the line out")
	ann.pos = spot.stand + Vector2(-T.FISH_AREA - 20.0, 0)
	_tick(ann, 0.04)
	check(ann.act == "", "leaving the area stops the fishing")
	ann.input = Vector2.ZERO


# --- debug menu -----------------------------------------------------------------

func _debug() -> void:
	var labels: Array = Debug.item_list().map(func(k): return T.ITEMS[k].label.to_lower())
	var sorted := labels.duplicate()
	sorted.sort()
	check(labels == sorted and labels.size() == T.ITEMS.size(), "the item list is in alphabetical order")
	var menu = DebugMenu.new()
	menu.world = w
	t.root.add_child(menu)
	menu.filter_items("AXE")
	var shown: Array = menu.item_rows.keys().filter(func(k): return menu.item_rows[k].visible)
	check(shown.size() == 3 and "flint_axe" in shown and "stone_axe" in shown and "cutlass" in shown, "the search finds the three axes and nothing else")
	menu.filter_items("")
	check(menu.item_rows.values().all(func(r): return r.visible), "an empty search shows everything")
	check(menu.search != null and menu.search.focus_mode != Control.FOCUS_NONE, "the search box can be typed in")
	menu.free()

	# the test survivor's four ways
	_reset()
	bob.peer = 0
	bob.asleep = true
	ann.asleep = false
	ann.peer = 1
	w._on_debug(1, "mode", true)
	w._on_debug(1, "dummy_mode", "guard")
	var d: Dictionary = w.S.players.get(Debug.DUMMY, {})
	check(not d.is_empty() and d.dummy_mode == "guard", "choosing what it does places it too")
	d.pos = ann.pos + Vector2(30, 0)
	_tick(d, 0.1)
	check(d.cs == "guard", "guard: it holds its shield up")
	w._on_debug(1, "dummy_mode", "still")
	_tick(d, 2.0)
	check(d.cs == "" and ann.hp == 100.0, "still: it does nothing")
	for mode in ["quick", "heavy"]:
		_tick(d, 2.0)
		ann.hp = 100.0
		ann.pos = d.pos + Vector2(-30, 0)   # knocked back by the last one
		d.dummy_t = 0.0
		d.stam = T.STAM_MAX
		w._on_debug(1, "dummy_mode", mode)
		var heavy := false
		for i in 100:
			w._tick_player(d, 0.02, 0.0)
			heavy = heavy or (d.cs == "wind" and d.heavy)
			if ann.hp < 100.0:
				break
		var r: Array = T.FIST[mode]
		check(100.0 - ann.hp >= r[0] and 100.0 - ann.hp <= r[1] and heavy == (mode == "heavy"), "%s: it swings that way (%d damage)" % [mode, 100.0 - ann.hp])
	w._on_debug(1, "dummy", false)
	check(not w.S.players.has(Debug.DUMMY), "and it can be removed")


# --- building, crafting and prices ----------------------------------------------

func _place(kind: String, at := Vector2(60, 0), p := {}) -> Dictionary:
	var who: Dictionary = ann if p.is_empty() else p
	var n: int = w.S.builds.size()
	w._on_build(1 if who.name == "Ann" else 61, kind, who.pos + at)
	return w.S.builds[-1] if w.S.builds.size() > n else {}


func _put(b: Dictionary, kind: String) -> void:
	ann.slots = [_item(kind), null]
	ann.sel = 0
	ann.pos = b.pos + Vector2(-40, 0)
	w._on_cmd(1, "interact", 0)
	w._finish(ann)


func _count(kind: String) -> int:
	return w.S.ground.filter(func(g): return g.item.type == kind).size()


func _building() -> void:
	bob.peer = 61
	w.peer_names[61] = "Bob"
	# calling off your own blueprint
	_reset()
	var b := _place("chest")
	_put(b, "plank")
	_put(b, "resin")
	check(w.points["Ann"] == 37, "the chest blueprint was paid")
	w._on_cmd(1, "finish", 0)
	w._finish(ann)
	check(w.S.builds.is_empty() and w.points["Ann"] == 40 and _count("plank") == 1 and _count("resin") == 1, "X removes your half-filled blueprint: points back, parts on the ground")

	# untouched ones vanish after a game day
	_reset()
	b = _place("leaf_wall")
	var used := _place("campfire", Vector2(0, -70))
	_put(used, "stone")
	w.S.time += T.BLUEPRINT_DAYS * T.DAY - 60.0
	w._spoil()
	check(w.S.builds.size() == 2, "not gone before a game day")
	w.S.time += 120.0
	w._spoil()
	check(w.S.builds.size() == 1 and w.S.builds[0].kind == "campfire" and w.points["Ann"] == 40 - 2, "then the untouched one vanishes and gives its points back")

	# nobody is in anybody's way
	_reset()
	bob.pos = ann.pos + Vector2(0, 60)
	b = _place("leaf_stash", Vector2(0, 0), bob)
	ann.pos = b.pos + Vector2(-50, 0)
	check(w.place_error(ann, "campfire", b.pos) == "" and w.map.walkable(b.pos), "somebody else's blueprint blocks neither building nor walking")
	var mine := _place("campfire", Vector2(50, 0))
	for k in ["branch", "branch", "stone", "stone", "dry_grass"]:
		_put(mine, k)
	check(mine.done and not w.S.builds.any(func(x): return x.owner == "Bob") and w.points["Bob"] == 40, "finishing on top of it returns Bob's points")

	# the crafting table's own menu
	_reset()
	check(w.BUILD_GROUPS[1][1] == ["fibre", "flint_axe", "fishing_rod", "torch"] and w.TABLE_GROUPS[0][1] == ["plank", "rope", "stone_axe"], "B and the table each offer their own recipes")
	for k in w.TABLE_GROUPS[0][1]:
		check(_place(k).is_empty(), "%s needs a table" % k)
	b = _place("crafting_table")
	_put(b, "log")
	_put(b, "log")
	_put(b, "fibre")
	ann.pos = b.pos + Vector2(-40, 0)
	ann.slots = [null, null]
	check(w.find_target(ann.pos, "Ann").get("kind", "") == "table", "E at a table is the table")
	w.my_name = "Ann"
	w._press_e()
	check(w.menu_table and w.build_mode == "plank" and ann.act == "", "and opens its menu")
	w._press_e()
	check(w.build_mode == "", "E closes it")
	w.S.ground.append({"id": 720, "pos": ann.pos, "item": _item("can")})
	check(w.find_target(ann.pos, "Ann").get("kind", "") == "ground", "an item by the table is picked up, the table doesn't get in the way")
	w.S.ground.clear()

	# two sets of prices
	_reset()
	var cheap := {"rope": {"fibre": 2}, "flint_axe": {"branch": 1, "flint": 1, "fibre": 1}, "stone_axe": {"branch": 1, "stone": 1, "fibre": 1},
		"crafting_table": {"log": 2, "fibre": 1}, "log_wall": {"log": 3, "rope": 1}, "chest": {"plank": 4, "rope": 1, "resin": 1}}
	var dear := {"rope": {"fibre": 3}, "flint_axe": {"branch": 2, "flint": 2, "fibre": 1}, "stone_axe": {"branch": 2, "stone": 2, "rope": 1},
		"crafting_table": {"log": 4, "fibre": 2}, "log_wall": {"log": 5, "rope": 2}, "chest": {"plank": 8, "rope": 2, "resin": 2}}
	check(w.S.prices == "A" and cheap.keys().all(func(k): return w.cost_of(k) == cheap[k]), "prices A, the cheap ones, are the default")
	b = _place("log_wall")
	w._on_debug(1, "mode", true)
	w._on_debug(1, "prices", "B")
	check(dear.keys().all(func(k): return w.cost_of(k) == dear[k]), "prices B from the debug menu")
	check(b.cost == cheap.log_wall and w.missing_text(b) == "log 0/3 · rope 0/1", "a blueprint keeps the price it was placed with")
	var c := _place("chest", Vector2(0, -70))
	check(c.cost == dear.chest, "a new one gets the new price")
	_put(c, "plank")
	check(w.build_parts(c) == ["chest_part_plank_1"], "a dear blueprint fills in picture by picture")
	w._save()
	w.S = {}
	w._load_or_new()
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	check(w.S.prices == "B" and w.S.builds[1].cost == dear.chest and w.S.builds[0].cost == cheap.log_wall, "prices are saved")
	w.S.prices = "A"

	# a save from before: rope blueprints were 3 fibre, stashes held 6
	var old: Dictionary = str_to_var(FileAccess.get_file_as_string(SAVE))
	old.erase("prices")
	old.builds = [{"id": 30, "kind": "rope", "pos": w.map.test_ground, "owner": "Ann", "need": {"fibre": 1}, "done": false, "fuel": 0.0, "out": false}]
	var five: Array = []
	for i in 5:
		five.append({"type": "can", "born": 0.0})
	old.stashes = [{"id": 31, "kind": "leaf_stash", "pos": w.map.test_ground + Vector2(100, 0), "owner": "Ann", "items": five}]
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	f.store_string(var_to_str(old))
	f.close()
	w._load_or_new()
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	check(w.S.prices == "A" and w.S.builds[0].cost == {"fibre": 3} and w.missing_text(w.S.builds[0]) == "fibre 2/3", "an old blueprint loads with its old price")
	var st: Dictionary = w.S.stashes[0]
	check(st.items.size() == 5 and w.stash_view_cells(st, Vector2(1280, 720)).size() == 5, "nothing stored in an old stash is lost, and all of it shows")
	ann.asleep = false
	ann.peer = 1
	ann.slots = [_item("can"), null]
	ann.pos = st.pos + Vector2(-20, 0)
	w._on_cmd(1, "store", 0)
	check(ann.act == "", "but nothing more goes in while it holds more than 3")
	ann.slots = [null, null]
	w._on_cmd(1, "interact", {"kind": "stash", "id": 31, "i": 4})
	w._finish(ann)
	check(ann.slots[0] != null and st.items.size() == 4, "and it can be taken out")


# --- fighting ------------------------------------------------------------------

func _fighting() -> void:
	var want := {"": [[2, 5], [6, 10]], "branch": [[4, 6], [8, 12]], "stone": [[5, 7], [10, 14]], "flint_axe": [[8, 11], [16, 22]], "stone_axe": [[10, 14], [20, 28]]}
	for k in want:
		var wp: Dictionary = T.FIST if k == "" else T.WEAPONS[k]
		var label: String = wp.label
		for heavy in [false, true]:
			var lo := 999.0
			var hi := 0.0
			for i in 250:
				_reset()
				if k != "":
					ann.slots[0] = _item(k)
				ann.heavy = heavy
				w._resolve_strike(ann)
				lo = minf(lo, 100.0 - bob.hp)
				hi = maxf(hi, 100.0 - bob.hp)
			var r: Array = want[k][int(heavy)]
			check(lo == r[0] and hi == r[1], "%s, %s hit: %d to %d damage (%d to %d)" % [label, "heavy" if heavy else "quick", r[0], r[1], lo, hi])
	_reset()
	ann.slots[0] = _item("coconut")
	check(w._weapon(ann).label == "Fists", "with food selected you fight with your fists")

	check(T.WEAPONS.branch.reach < T.WEAPONS.stone_axe.reach, "the branch reaches less far than an axe")

	# the shield: 90 degrees, and you turn slowly behind it
	_reset()
	w._raise_guard(bob)
	bob.want_guard = true
	bob.guard_t = 1.0
	ann.pos = bob.pos + Vector2.from_angle(PI - deg_to_rad(40.0)) * 30.0
	w._land(ann, bob, 4.0, false)
	check(bob.hp == 100.0, "the shield stops a hit 40 degrees off")
	ann.pos = bob.pos + Vector2.from_angle(PI - deg_to_rad(55.0)) * 30.0
	w._land(ann, bob, 4.0, false)
	check(bob.hp == 96.0, "but not one 55 degrees off")
	check(w.guard_arc(bob) == 90.0, "the shield covers 90 degrees")
	_reset()
	w._raise_guard(bob)
	bob.want_guard = true
	w._set_aim(bob, Vector2(1, 0))   # turn right round
	_tick(bob, 0.5)
	var turned := rad_to_deg(absf(Vector2(-1, 0).angle_to(bob.aim)))
	check(absf(turned - T.GUARD_TURN * 0.5) < 4.0, "guarding, you turn slowly (%d degrees in half a second)" % turned)
	bob.want_guard = false
	_tick(bob, 0.02)
	check(bob.cs == "" and bob.aim.is_equal_approx(Vector2(1, 0)), "lowering the shield, you face where you point at once")
	w._set_aim(bob, Vector2(0, 1))
	check(bob.aim.is_equal_approx(Vector2(0, 1)), "without it you turn at once")

	# the time to be saved: 90, 60, 30, and 90 again after 10 calm minutes
	_reset()
	var times := []
	for i in 4:
		w._down(bob, ann)
		times.append(w.bleed_time(bob))
		ann.pos = bob.pos + Vector2(-30, 0)
		w._finish_downed(ann, "revive", {"name": "Bob"}, 0)
	check(times == [90.0, 60.0, 30.0, 30.0], "the time to be saved: %s" % str(times))
	ann.pos = bob.pos + Vector2(-30, 0)
	w._land(ann, bob, 4.0, false)
	check(bob.hp < T.REVIVE_HP, "no immunity after a revive")
	bob.calm_t = 0.0
	_tick(bob, T.BLEED_CALM - 1.0)
	w._down(bob, ann)
	check(w.bleed_time(bob) == 30.0, "not yet 10 minutes without a fight")
	bob.down = false
	bob.hp = 100.0
	bob.calm_t = T.BLEED_CALM - 0.01
	_tick(bob, 0.04)
	w._down(bob, ann)
	check(w.bleed_time(bob) == 90.0, "after 10 minutes without a fight it is 90 again")
	bob.down_t = 0.0
	_tick(bob, 89.0)
	check(w.S.players.has("Bob"), "still alive after 89 s")
