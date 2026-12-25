extends RefCounted
## Recipes, tools and their wear, small trees, the new builds and old saves. Run by selftest.gd, on the small test island.

const World = preload("res://scripts/world.gd")
const T = preload("res://scripts/tune.gd")
const Felling = preload("res://scripts/felling.gd")

const SAVE := "user://selftest_craft.save"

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
	w.set_physics_process(false)
	w._join_player(61, "Bob")
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	bob.peer = 0
	_recipes()
	_flint()
	_tools()
	_trees()
	_fishing()
	_builds()
	_saving()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	_big_island()


# --- helpers -------------------------------------------------------------------

func _reset() -> void:
	w.S.builds.clear()
	w.S.stashes.clear()
	w.S.ground.clear()
	w.S.cut.clear()
	w.S.picked.clear()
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
		p.input = Vector2.ZERO
		p.hp = 100.0
		p.hunger = 70.0
		p.thirst = 70.0
		w.points[p.name] = 40
	w.set_ap(true, 6)
	w.S.speed = 1.0
	ann.pos = w.map.test_ground
	bob.pos = w.map.test_ground + Vector2(0, 200)


func _item(kind: String) -> Dictionary:
	return w._new_item(kind)


func _interact(p: Dictionary, peer := 1) -> String:
	w._on_cmd(peer, "interact", 0)
	var did: String = p.act
	if did != "":
		w._finish(p)
	return did


func _place(kind: String, at := Vector2(60, 0)) -> Dictionary:
	var n: int = w.S.builds.size()
	w._on_build(1, kind, ann.pos + at)
	return w.S.builds[-1] if w.S.builds.size() > n else {}


## Ann brings everything an outline still needs, one at a time.
func _fill(b: Dictionary) -> void:
	for k in b.need.keys():
		while b.need[k] > 0:
			ann.slots = [_item(k), null]
			ann.sel = 0
			ann.pos = b.pos + Vector2(-40, 0)
			if _interact(ann) != "add":
				return


func _on_ground(kind: String) -> int:
	return w.S.ground.filter(func(g): return g.item.type == kind).size()


func _table() -> Dictionary:
	var at: Vector2 = ann.pos
	var b := _place("crafting_table", Vector2(0, -70))
	_fill(b)
	ann.pos = at
	return b


# --- the checks ----------------------------------------------------------------

func _recipes() -> void:
	# the buildings that take crafted materials; hand and table recipes are in unify_checks.gd
	var want := {"crafting_table": [{"log": 2, "fibre": 1}, 2], "log_wall": [{"log": 3, "rope": 1}, 2], "chest": [{"plank": 4, "rope": 1, "resin": 1}, 3]}
	for kind in want:
		_reset()
		var def: Dictionary = T.BUILDS[kind]
		check(def.cost == want[kind][0] and def.points == want[kind][1], "%s: its parts and points" % kind)
		var b := _place(kind)
		check(not b.is_empty() and w.points["Ann"] == 40 - want[kind][1], "%s: the yellow outline is placed and paid" % kind)
		if b.is_empty():
			continue
		_fill(b)
		check((def.has("stash") and w.S.stashes.size() == 1) or b.done, "%s is built" % kind)
	for kind in T.BUILDS.keys() + T.RECIPES.filter(func(r): return r.at == "table" or r.parts.values().reduce(func(n, x): return n + x, 0) > 2).map(func(r): return r.id):
		check(w.Art.BUILD_PARTS.has(kind) and w.Art.BUILD_PARTS[kind].size() > 0, "%s has blueprint pictures" % kind)
		for part in w.Art.BUILD_PARTS.get(kind, []):
			check(ResourceLoader.exists("res://art/builds/%s_part_%s_%d.png" % [kind, part[0], part[1]]), "%s: picture for %s %d" % [kind, part[0], part[1]])

	# an unfinished outline can be called off by whoever placed it: what went in comes back
	_reset()
	var b := _place("leaf_stash")
	ann.slots = [_item("palm_leaf"), null]
	ann.pos = b.pos + Vector2(-40, 0)
	_interact(ann)
	bob.pos = b.pos + Vector2(40, 0)
	w._on_cmd(61, "finish", 0)
	check(bob.act != "break", "someone else can't call off your outline")
	bob.act = ""
	w._on_cmd(1, "finish", 0)
	w._finish(ann)
	check(w.S.builds.is_empty() and _on_ground("palm_leaf") == 1, "calling off a half-filled outline drops its parts")


func _flint() -> void:
	var stones := 0
	var flints := 0
	var astray := 0
	var big = World.IslandMap.get_map("big")
	var k := Vector2i((big.spawns[0] / big.decor.CELL).floor())
	for y in range(-8, 9):
		for x in range(-8, 9):
			for m in big.decor.cell(k + Vector2i(x, y)).mats:
				if big.decor.ground_at(m[0]) == "sand":
					stones += int(m[1] == "stone")
					flints += int(m[1] == "flint")
				else:
					astray += int(m[1] == "flint")
	check(astray == 0, "flint only turns up on a beach")
	var share := float(flints) / maxi(1, stones)
	check(flints > 0 and share > 0.07 and share < 0.6, "flint turns up among the beach stones, and most are plain stone (%d flint, %d stone)" % [flints, stones])


func _tools() -> void:
	_reset()
	check(not w.S.ground.any(func(g): return T.TOOLS.has(g.item.type)) and w.S.players.values().all(func(p): return p.slots.all(func(i): return i == null)), "nobody starts with a tool")
	for k in T.TOOLS:
		check(_item(k).uses == {"stone_axe": 60, "flint_axe": 30, "fishing_rod": 30, "fire_bow": 5, "shell_water": 2, "pen": 5000, "pen_charcoal": 5000, "hook_rod": 60, "pen_quill": 10000, "pen_red": 5000, "flint_knife": 40, "flint_spear": 25, "digging_stick": 25, "flint_pickaxe": 8, "stone_pickaxe": 40}[k], "%s lasts %d uses" % [k, T.TOOLS[k].uses])
	check(T.TOOLS.stone_axe.cut == 4 and T.TOOLS.flint_axe.cut == 3, "a stone axe cuts deeper than a flint one")
	for k in ["stone_axe", "flint_axe"]:
		check(T.WEAPONS[k].quick[0] > T.WEAPONS.stone.quick[1] and T.WEAPONS[k].heavy[0] > T.WEAPONS.stone.heavy[1], "%s hits harder than a stone" % k)
		ann.slots = [_item(k), null]
		check(w._weapon(ann).label == T.ITEMS[k].label, "a selected %s is what you fight with" % k)
	ann.slots = [_item("fishing_rod"), null]
	check(w._weapon(ann).label == "Fists", "a rod is no weapon")


func _tree() -> Dictionary:
	var best := {}
	for tree in w.map.decor.young_near(w.map.spawns[0], 1500.0):
		if tree[1] != "small_tree":
			continue
		if best.is_empty() or tree[0].distance_to(w.map.spawns[0]) < best.pos.distance_to(w.map.spawns[0]):
			best = {"pos": tree[0], "key": Vector2i(tree[0])}
	return best


func _swing(p: Dictionary, tree: Dictionary) -> void:
	p.aim = (tree.pos - p.pos).normalized()
	p.swing_item = w._held_type(p)
	p.heavy = false
	p.fought = 0.0
	w._resolve_strike(p)


## Ann swings until the tree starts to fall (or `most` times), then it comes down. How many swings it took.
func _chop(tree: Dictionary, most := 20) -> int:
	for i in most:
		_swing(ann, tree)
		if not w.S.falls.is_empty():
			Felling.tick(w, T.SMALL_FALL_SECS + 0.1)
			return i + 1
	return 0


func _trees() -> void:
	_reset()
	var tree := _tree()
	check(not tree.is_empty() and not w.map.walkable(tree.pos), "there is a small tree near the spawn, and it blocks")
	check(not w.map.decor.young_near(w.map.D.AREA_POLYS[0][0] * Vector2.ONE + Vector2(1400, 1900), 700.0).is_empty(), "the test forest has small trees")
	var beside: Vector2 = tree.pos + Vector2(-30, 0)
	ann.pos = beside
	check(w.find_target(ann.pos, "Ann").get("kind", "") != "tree", "without an axe, E ignores the tree")
	ann.slots = [_item("flint_axe"), _item("can")]
	check(w.find_target(ann.pos, "Ann").get("kind", "") == "tree", "with an axe selected, E aims at it (even with full hands)")
	w._on_cmd(1, "interact", 0)
	check(ann.act == "" and w.S.chips.is_empty(), "E only hints: trees are cut by swinging")
	w.points["Ann"] = 0
	_swing(ann, tree)
	check(w.S.chips.is_empty(), "cutting a tree takes a point")
	w.points["Ann"] = 5
	check(_chop(tree) == 8, "a flint axe needs 8 swings")
	check(w.S.fx.any(func(f): return f.kind == "chop"), "chopping is loud")
	check(w.S.cut.has(tree.key) and _on_ground("log") == 2 and w.points["Ann"] == 4, "it falls: 2 logs and 1 point")
	check(_on_ground("palm_leaf") >= 2 and _on_ground("palm_leaf") <= 4, "and a few leaves")
	check(ann.slots[0].uses == 29, "the axe wore once")
	check(w.map.walkable(tree.pos), "a stump doesn't block")
	ann.slots = [_item("stone_axe"), null]
	check(w.find_target(beside, "Ann").get("kind", "") != "tree", "a stump can't be cut")

	var days: float = T.TREE_SIZES.small.days * T.DAY
	ann.pos = w.map.test_ground
	w.S.time += days - 100.0
	w._spoil()
	check(w.S.cut.has(tree.key), "not grown back before 3 days")
	w.S.time += 200.0
	w.S.builds.append({"id": 9001, "kind": "campfire", "pos": tree.pos, "owner": "Ann", "need": {}, "done": true, "fuel": 0.0, "out": true})
	w._spoil()
	check(w.S.cut.has(tree.key), "never grows back on top of a building")
	w.S.builds.clear()
	ann.pos = tree.pos
	w._spoil()
	check(not w.S.cut.has(tree.key) and not w.map.walkable(tree.pos), "grows back once the stump is free, survivor or not")

	ann.pos = tree.pos + Vector2(-60, 0)
	check(_place("campfire", Vector2(60, 0)).is_empty(), "nothing is built on a standing tree")

	ann.pos = beside
	w.S.ground.clear()
	ann.slots = [_item("stone_axe"), null]
	check(_chop(tree) == 6, "a stone axe needs 6 swings")

	var resin := 0
	for i in 300:
		w.S.cut.clear()
		w.S.ground.clear()
		w.points["Ann"] = 40
		ann.pos = beside
		ann.slots = [_item("flint_axe"), null]
		_chop(tree)
		resin += _on_ground("resin")
	check(resin > 60 and resin < 140, "resin from about a third of the trees (%d of 300)" % resin)

	ann.pos = beside
	ann.slots = [_item("stone_axe"), null]
	ann.slots[0].uses = 1
	w.S.cut.clear()
	w.S.ground.clear()
	_chop(tree)
	check(ann.slots[0] == null, "a worn out axe breaks")


func _fishing() -> void:
	_reset()
	var th: Dictionary = w.map.thing("fish", 0)
	w.S.stock[th.key] = 40.0
	ann.pos = th.stand
	w._on_cmd(1, "interact", 0)
	check(ann.act == "", "no rod, no fishing")
	ann.slots = [null, _item("fishing_rod")]
	w._on_cmd(1, "interact", 0)
	check(ann.act == "", "a rod in the other slot doesn't count")
	ann.sel = 1
	w._on_cmd(1, "interact", 0)
	check(ann.act == "fish", "with the rod selected you can cast")
	w._finish(ann)
	check(ann.slots[1].uses == 29, "a cast wears the rod")
	ann.slots = [null, _item("fishing_rod")]
	ann.slots[1].uses = 1
	_interact(ann)
	check(ann.slots[1] == null, "the last cast breaks it")


func _builds() -> void:
	# a chest: twice a leaf stash, one each besides the stash, and open to thieves
	_reset()
	var b := _place("chest")
	check(_place("chest", Vector2(-60, -40)).is_empty(), "one chest each, outline included")
	_fill(b)
	var chest: Dictionary = w.S.stashes[0]
	check(chest.kind == "chest" and w.stash_slots(chest) == T.CHEST_SLOTS and T.CHEST_SLOTS == 12 and T.LEAF_STASH_SLOTS == 3, "a chest holds 12, a leaf stash 3")
	ann.pos = w.map.test_ground + Vector2(0, -80)
	check(not _place("leaf_stash", Vector2(-20, -60)).is_empty(), "you can have a leaf stash too")
	for i in T.CHEST_SLOTS:
		ann.pos = chest.pos + Vector2(-20, 0)
		ann.slots = [_item("can"), null]
		w._on_cmd(1, "store", 0)
		w._finish(ann)
	check(chest.items.size() == T.CHEST_SLOTS, "and takes all of them")
	bob.pos = chest.pos + Vector2(20, 0)
	_interact(bob, 61)
	check(bob.slots[0] != null and bob.slots[0].type == "can", "it can be stolen from")

	# a log wall blocks like a leaf wall and takes four times as long to break
	_reset()
	b = _place("log_wall")
	_fill(b)
	check(b.done and not w.map.walkable(b.pos), "a log wall blocks walking")
	ann.pos = b.pos + Vector2(-35, 0)
	ann.slots = [null, null]
	w._on_cmd(1, "finish", 0)
	check(ann.act == "break" and ann.act_len == 4.0 * T.TIME_BREAK, "and takes four times as long to break")
	ann.act = ""

	# resin is not fuel: it stays for torches and log walls
	_reset()
	b = _place("campfire")
	_fill(b)
	ann.pos = b.pos + Vector2(-30, 0)
	var fuel: float = b.fuel
	ann.slots = [_item("resin"), null]
	_interact(ann)
	check(ann.slots[0] != null and is_equal_approx(b.fuel, fuel), "resin can't be put on a fire")


func _saving() -> void:
	_reset()
	var tree := _tree()
	w.S.cut[tree.key] = w.S.time
	var b := _place("chest")
	_fill(b)
	ann.slots = [_item("stone_axe"), null]
	ann.slots[0].uses = 7
	w._save()
	w.S = {}
	w._load_or_new()
	ann = w.S.players["Ann"]
	check(w.S.cut.has(tree.key) and w.map.walkable(tree.pos), "felled trees stay felled after loading")
	check(w.S.stashes[0].kind == "chest" and ann.slots[0].uses == 7, "chests and tool wear are saved")

	# a save from before this update: no felled trees, a stash without a kind, no chest on the survivor
	var old: Dictionary = str_to_var(FileAccess.get_file_as_string(SAVE))
	old.erase("cut")
	old.stashes = [{"id": 5, "pos": w.map.test_ground, "owner": "Ann", "items": []}]
	old.players["Ann"].erase("chest")
	old.players["Ann"].stash = 5
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	f.store_string(var_to_str(old))
	f.close()
	w._load_or_new()
	ann = w.S.players["Ann"]
	check(w.S.cut.is_empty() and not w.map.walkable(tree.pos), "an old save loads, with every tree standing")
	check(w.stash_slots(w.S.stashes[0]) == T.LEAF_STASH_SLOTS, "an old stash is still a leaf stash")
	old.stashes[0].pos = tree.pos
	old.erase("tree_layout")   # saved before the trees moved: that is when a base can be where one stands
	f = FileAccess.open(SAVE, FileAccess.WRITE)
	f.store_string(var_to_str(old))
	f.close()
	w._load_or_new()
	ann = w.S.players["Ann"]
	check(w.S.treeless.has(tree.key) and w.map.walkable(tree.pos), "no tree comes up inside an old base")
	w.S.stashes[0].pos = w.map.test_ground
	w.S.cut.clear()
	ann.pos = w.map.test_ground + Vector2(0, 100)
	ann.asleep = false   # loading puts everyone to sleep
	check(not _place("chest").is_empty() and _place("leaf_stash", Vector2(-60, 0)).is_empty(), "old survivors can build a chest, and still only one stash")


func _big_island() -> void:
	var big = World.IslandMap.get_map("big")
	var forest: Vector2 = Vector2(5300, 4700) * big.scale
	var n: int = big.decor.young_near(forest, 1500.0).size()
	check(n >= 20, "the Great Forest has small trees (%d within 1500)" % n)
