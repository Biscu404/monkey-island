extends RefCounted
## Cutting trees down: the giants (two axes), the fall, what it leaves and how it grows back.
## Run by selftest.gd, on the small test island. The rules for where trees grow are checked on sector 1.

const World = preload("res://scripts/world.gd")
const Felling = preload("res://scripts/felling.gd")
const Decor = preload("res://scripts/island_decor.gd")
const Debug = preload("res://scripts/debug.gd")
const T = preload("res://scripts/tune.gd")

const SAVE := "user://selftest_tree.save"

var t          # the self-test (check)
var w
var ann: Dictionary
var bob: Dictionary
var cat: Dictionary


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
	w._join_player(62, "Cat")
	for nm in ["Bob", "Cat"]:
		w.S.players[nm].peer = 0
	_people()
	_two_axes()
	_points_and_fights()
	_fall_and_drops()
	_hurt()
	_roof()
	_regrow()
	_saving()
	_dummy()
	_sizes()
	_free_wood()
	_medium_and_small()
	_fallen()
	_old_island()
	_art()
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	_sector()


func _people() -> void:
	ann = w.S.players["Ann"]
	bob = w.S.players["Bob"]
	cat = w.S.players["Cat"]


func _reset(axe := "stone_axe") -> void:
	for key in w.S.cut.keys():
		w.clear_cut(key)
	w.S.chips.clear()
	w.S.falls.clear()
	w.S.ground.clear()
	w.S.builds.clear()
	w.S.fx.clear()
	w.S.erase("trees_safe")
	w.map.walls.clear()
	w.set_ap(true, 6)
	for p in [ann, bob, cat]:
		p["sxp"] = 0   # no Survival bonus carried over from an earlier check
		p.xp = {}
		p.act = ""
		p.cs = ""
		p.slots = [w._new_item(axe), null]
		p.sel = 0
		p.asleep = false
		p.down = false
		p.hp = 100.0
		p.fought = 0.0
		p.input = Vector2.ZERO
		p.erase("dbg")
		p.pos = w.map.test_ground + Vector2(0, 300)
		w.points[p.name] = 20


## The big trees placed for testing: 0 kapok, 1 fig.
func _giant(species: int) -> Dictionary:
	for tree in w.map.decor.trees_near(Vector2(2400, 2000), 700.0):
		if tree.size == "big" and tree.look == species and tree.pos.y < 2100 and tree.pos.x > 1900:
			return tree
	return {}


## One swing of `p`'s axe from `side` of the tree.
func _swing(p: Dictionary, tree: Dictionary, side := -1.0) -> void:
	p.pos = tree.pos + Vector2(side * (tree.block + 28.0), 0)
	p.aim = Vector2(-side, 0)
	p.swing_item = w._held_type(p)
	p.heavy = false
	w._resolve_strike(p)


func _swings(p: Dictionary, tree: Dictionary, n: int, side := -1.0) -> void:
	for i in n:
		_swing(p, tree, side)


func _cut_of(p: Dictionary, tree: Dictionary) -> int:
	return int(w.S.chips.get(tree.key, {}).get("by", {}).get(p.name, 0))


func _on_ground(kind: String) -> Array:
	return w.S.ground.filter(func(g): return g.item.type == kind)


func _fell(tree: Dictionary, side := -1.0) -> void:
	_swings(ann, tree, 12, side)
	_swings(bob, tree, 12, -side)


func _land() -> void:
	Felling.tick(w, T.LEAN_SECS + T.FALL_SECS + 0.01)


func _two_axes() -> void:
	_reset()
	var tree := _giant(0)
	check(not tree.is_empty() and not _giant(1).is_empty(), "the small island has one big tree of each kind")
	_swings(ann, tree, 12)
	check(_cut_of(ann, tree) == T.TREE_SIZES.big.most and w.S.falls.is_empty(), "one survivor cuts half of a giant in 12 swings")
	var uses: int = ann.slots[0].uses
	w.S.fx.clear()
	_swings(ann, tree, 3)
	check(_cut_of(ann, tree) == T.TREE_SIZES.big.most and w.S.fx.any(func(f): return f.kind == "bounce") and ann.slots[0].uses == uses, "then the axe bounces off")
	_swings(bob, tree, 6, 1.0)
	bob.pos = w.map.test_ground   # a swing that reaches him would never cut
	_swings(cat, tree, 5, 1.0)
	check(w.S.falls.is_empty(), "three can share the work")
	_swing(cat, tree, 1.0)
	check(w.S.falls.size() == 1 and w.S.falls[0].side == -1.0, "it falls to the side of the first cut")
	check(ann.slots[0].uses == 60 - T.TREE_SIZES.big.wear and bob.slots[0].uses == 60 - T.TREE_SIZES.big.wear and cat.slots[0].uses == 60 - T.TREE_SIZES.big.wear, "each axe that cut wears 5 uses")

	_reset("flint_axe")
	_swings(ann, tree, 16, 1.0)
	_swings(bob, tree, 15, -1.0)
	check(w.S.falls.is_empty(), "a flint axe needs 16 swings each")
	_swing(bob, tree, -1.0)
	check(w.S.falls.size() == 1 and w.S.falls[0].side == 1.0, "first cut on the right: it falls right")

	_reset()
	ann["dbg"] = {"alone": true}
	_swings(ann, tree, 24)
	check(w.S.falls.size() == 1, "\"one axe is enough\" lets one survivor fell a giant")
	_reset()
	check(Felling.most(ann, "stone_axe", "big") == T.TREE_SIZES.big.most and not T.TOOLS.stone_axe.get("fells_alone", false), "no axe can fell alone yet")
	_swings(ann, tree, 3)
	Felling.tick(w, T.CUT_HEAL_SECS + 1.0)
	check(w.S.chips.is_empty(), "a cut left alone closes up")


func _pay_at_the_fall() -> void:
	# a medium tree (2 points): one survivor can finish what another began
	for extra in [1, 2]:
		_reset()
		var tree := _one("medium")
		w.points["Ann"] = 20
		w.points["Bob"] = 20
		for i in extra:
			_swing_at(ann, tree)
		_until_down(bob, tree)
		check(w.points["Bob"] == 18 and w.points["Ann"] == (20 if extra == 1 else 18), "whoever swung %d time(s) before another felled it: %s" % [extra, "pays nothing" if extra == 1 else "pays too"])
	_reset()
	var t := _one("medium")
	w.points["Ann"] = 20
	for i in 2:
		_swing_at(ann, t)
	w.points["Ann"] = 1
	var before := _cut_of(ann, t)
	_swing_at(ann, t)
	check(_cut_of(ann, t) == before and w.points["Ann"] == 1, "points spent elsewhere halfway: the next swing bounces")
	_until_down(bob, t)
	check(w.points["Ann"] == 0, "a helper with 1 point left on a price of 2 ends at 0")
	_reset()
	t = _one("medium")
	w.points["Ann"] = 20
	for i in 2:
		_swing_at(ann, t)
	w.S.chips[t.key].paid.append("Ann")
	_until_down(bob, t)
	check(w.points["Ann"] == 20, "an old save's half-cut, already paid tree takes no second payment")


func _points_and_fights() -> void:
	_reset()
	var tree := _giant(1)
	_swings(ann, tree, 5)
	check(w.points["Ann"] == 20 and not w.S.chips.is_empty(), "a hit takes no points: they are taken when the tree falls")
	_pay_at_the_fall()
	_reset()
	w.points["Ann"] = 2
	_swing(ann, tree)
	check(w.S.chips.is_empty() and w.points["Ann"] == 2, "too few points: no cut")
	_reset()
	_swing(ann, tree)
	bob.pos = ann.pos + Vector2(30, 0)
	var hp: float = bob.hp
	var before := _cut_of(ann, tree)
	ann.aim = Vector2(1, 0)
	ann.swing_item = "stone_axe"
	w._resolve_strike(ann)
	check(bob.hp < hp and _cut_of(ann, tree) == before, "a swing that reaches a survivor never cuts")
	bob.pos = w.map.test_ground
	_swing(ann, tree)
	_swing(bob, tree, 1.0)
	check(_cut_of(ann, tree) == before and _cut_of(bob, tree) == 0 and w.points["Bob"] == 20, "no cutting right after a fight, at no cost")
	Felling.tick(w, T.FOUGHT_SECS + 0.1)
	_swing(ann, tree)
	check(_cut_of(ann, tree) > before, "5 seconds later it cuts again")


func _fall_and_drops() -> void:
	var counts := {}
	for n in 30:
		_reset()
		var tree := _giant(0)
		_fell(tree)
		check(n > 0 or (w.S.cut.is_empty() and w.S.ground.is_empty()), "nothing drops while it is still falling")
		_land()
		var logs := _on_ground("log")
		var leaves := _on_ground("palm_leaf")
		counts[leaves.size()] = true
		if n == 0:
			check(w.S.cut.has(tree.key) and w.S.big.has(tree.key) and logs.size() == T.TREE_SIZES.big.logs, "the giant is down: exactly 24 logs")
			check(logs.all(func(g): return w.map.walkable(g.pos) and g.pos.x < tree.pos.x), "all logs lie on open ground along the fall")
			check(not w.map.walkable(tree.pos), "its stump still blocks")
	check(counts.keys().all(func(k): return k >= 2 and k <= 4) and counts.size() == 3, "2 to 4 leaves (%s)" % [counts.keys()])
	check(T.ITEMS.palm_leaf.label == "Leaf", "the item is just called Leaf")

	# beside water and buildings: still 24 logs, none in the water or in a build
	_reset()
	var lake := _giant(1)
	w.S.builds.append({"id": 9002, "kind": "campfire", "pos": lake.pos + Vector2(120, 0), "owner": "Ann", "need": {}, "done": true, "fuel": 0.0, "out": true})
	for i in 5:
		Felling.land(w, {"key": Vector2i(2930, 1900), "size": "big", "side": -1.0}, false)
	var logs := _on_ground("log")
	check(logs.size() == 5 * T.TREE_SIZES.big.logs and logs.all(func(g): return w.map.walkable(g.pos)), "beside the lake every log is on dry ground")
	_reset()
	w.S.builds.append({"id": 9002, "kind": "campfire", "pos": lake.pos + Vector2(120, 0), "owner": "Ann", "need": {}, "done": true, "fuel": 0.0, "out": true})
	Felling.land(w, {"key": lake.key, "size": "big", "side": 1.0}, false)
	check(_on_ground("log").all(func(g): return g.pos.distance_to(lake.pos + Vector2(120, 0)) >= 30.0), "no log inside a build")


func _hurt() -> void:
	_reset()
	var tree := _giant(0)
	_fell(tree)     # falls left
	ann.pos = tree.pos + Vector2(-150, 20)
	bob.pos = tree.pos + Vector2(-180, -20)
	bob.asleep = true
	cat.pos = tree.pos + Vector2(150, 0)
	_land()
	check(ann.hp == 100.0 - T.TREE_HURT, "whoever stands where it lands loses 40")
	check(bob.hp == 100.0 and cat.hp == 100.0, "sleepers and the other side are unharmed")
	_reset()
	_fell(tree)
	ann.pos = tree.pos + Vector2(-150, 0)
	ann.hp = 30.0
	_land()
	check(ann.down and ann.hp == 0.0, "it can knock you out, not kill")
	_reset()
	w.S["trees_safe"] = true
	_fell(tree)
	ann.pos = tree.pos + Vector2(-150, 0)
	_land()
	check(ann.hp == 100.0 and _on_ground("log").size() == T.TREE_SIZES.big.logs, "with \"falling trees hurt\" off it only falls")


func _roof() -> void:
	_reset()
	var tree := _giant(1)
	var under: Vector2 = tree.pos + Vector2(0, -220)
	check(w.map.decor.under_canopy(under), "its leaves hide you")
	_fell(tree)
	_land()
	check(not w.map.decor.under_canopy(under) and w.map.decor.holes_in(Rect2(tree.pos - Vector2(300, 300), Vector2(600, 600))).size() == 1, "the hole in the roof shows people")
	ann.pos = tree.pos + Vector2(-70, 0)
	check(w.find_target(ann.pos, "Ann").get("kind", "") != "tree", "a stump can't be cut")


func _regrow() -> void:
	_reset()
	var tree := _giant(0)
	_fell(tree)
	_land()
	w.S.time += T.TREE_SIZES.small.days * T.DAY + 10.0
	w._spoil()
	check(w.S.cut.has(tree.key), "a big tree is not back after 3 days")
	w.S.ground.clear()
	w.S.time += (T.TREE_SIZES.big.days - T.TREE_SIZES.small.days) * T.DAY
	w.S.builds.append({"id": 9003, "kind": "campfire", "pos": tree.pos + Vector2(50, 0), "owner": "Ann", "need": {}, "done": true, "fuel": 0.0, "out": true})
	w._spoil()
	check(w.S.cut.has(tree.key), "it waits while something is built by the stump")
	w.S.builds.clear()
	ann.pos = tree.pos
	w._spoil()
	check(not w.S.cut.has(tree.key) and not w.S.big.has(tree.key), "after 10 days it grows back, even around a survivor")
	var out: Vector2 = ann.pos
	for i in 30:
		out = w.map.move(out, Vector2(-3, 0))
	check(out.x < tree.pos.x - 50.0, "who is inside can walk out")
	var back := out
	for i in 30:
		back = w.map.move(back, Vector2(3, 0))
	check(back.x <= tree.pos.x - 31.0, "and not in again")
	check(not w.map.walkable(tree.pos), "the trunk is solid")


func _saving() -> void:
	_reset()
	var tree := _giant(0)
	var other := _giant(1)
	_fell(tree)
	_land()
	_swings(ann, other, 3)
	var where: Vector2 = w.map.decor.trees_near(tree.pos + Vector2(0, -100), 800.0)[0].pos
	var third := _medium()
	_swings(ann, third, 12)     # saved in mid fall
	w._save()
	w.S = {}
	w._load_or_new()
	_people()
	check(w.S.cut.has(tree.key) and w.S.big.has(tree.key), "a felled giant stays felled after loading")
	check(w.S.cut.has(third.key) and w.S.falls.is_empty() and w.S.chips.is_empty(), "one caught mid fall is down; unfinished cuts are gone")
	var sent: Dictionary = bytes_to_var(w.snapshot().decompress_dynamic(-1, FileAccess.COMPRESSION_DEFLATE))
	check(not sent.has("cut") and not sent.has("big") and sent.has("chips"), "felled trees are not in the snapshot")
	check(where != Vector2.ZERO, "trees round about stay where they were")
	var old: Dictionary = str_to_var(FileAccess.get_file_as_string(SAVE))
	for k in ["cut", "big", "chips", "falls"]:
		old.erase(k)
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	f.store_string(var_to_str(old))
	f.close()
	w._load_or_new()
	_people()
	check(w.S.cut.is_empty() and w.S.big.is_empty(), "an old save loads with every tree standing")


func _dummy() -> void:
	_reset()
	var tree := _giant(0)
	_swings(ann, tree, 12)
	ann.pos = tree.pos + Vector2(-60, 60)
	ann["admin_mode"] = true
	ann.aim = Vector2(1, 0)
	w._on_debug(1, "dummy_mode", "chop")
	for i in 900:
		w._simulate(1.0 / 60.0)
		if w.S.cut.has(tree.key):
			break
	check(w.S.cut.has(tree.key), "the test survivor does the second axe's half")
	w._on_debug(1, "regrow", null)
	check(w.S.cut.is_empty(), "\"regrow trees\" brings it back")


# --- the four sizes ----------------------------------------------------------

## The test island's tree of a kind: the one nearest the spawn.
func _one(size: String, look := -1) -> Dictionary:
	var best := {}
	for tree in w.map.decor.trees_near(w.map.spawns[0], 1300.0):
		if tree.size == size and (look < 0 or tree.look == look) and (best.is_empty() or tree.pos.distance_to(w.map.spawns[0]) < best.pos.distance_to(w.map.spawns[0])):
			best = tree
	return best


func _medium() -> Dictionary:
	return _one("medium", 0)


## One person, standing at the near side of a tree or log.
func _swing_at(p: Dictionary, tree: Dictionary) -> void:
	var c: Array = tree.circles[tree.circles.size() / 2]
	p.pos = c[0] + Vector2(0, c[1] + 24.0)
	p.aim = Vector2.UP
	p.swing_item = w._held_type(p)
	p.heavy = false
	p.fought = 0.0
	w._resolve_strike(p)


## How many swings until it starts to come down, then it lands. 0: it never did.
func _until_down(p: Dictionary, tree: Dictionary, most := 40) -> int:
	for i in most:
		_swing_at(p, tree)
		if not w.S.falls.is_empty():
			Felling.tick(w, T.LEAN_SECS + T.FALL_SECS + 0.01)
			return i + 1
	return 0


func _sizes() -> void:
	Debug.remove_dummies(w)
	var want := {"fallen": [1, 0, 12, 4, 3, 1, 5.0, 1], "small": [1, 1, 24, 8, 6, 2, 3.0, 1],
		"medium": [1, 2, 40, 14, 10, 5, 5.0, 2], "big": [2, 3, 96, 16, 12, 24, 10.0, 5]}
	for size in want:
		var r: Dictionary = T.TREE_SIZES[size]
		var e: Array = want[size]
		var cost: int = w.ap_cost(r.ap) if r.ap != "" else 0
		var flint := ceili(float(r.most) / T.TOOLS.flint_axe.cut)
		var stone := ceili(float(r.most) / T.TOOLS.stone_axe.cut)
		check([2 if r.most < r.need else 1, cost, r.need, flint, stone, r.logs, r.days, r.wear] == e, "%s tree: people, points, cutting, swings with both axes, logs, days, wear" % size)
	# half widths of the stem: the only thing that says the size
	var halves := {"small": [3, 3], "medium": [6, 8], "big": [16, 17]}
	var fits := true
	for size in Decor.Trees.TREES:
		for k in Decor.Trees.TREES[size]:
			fits = fits and k.half >= halves[size][0] and k.half <= halves[size][1] and k.crowns.size() == 3
	check(fits and Decor.Trees.TREES.big.size() == 2 and Decor.Trees.TREES.medium.size() == 3 and Decor.Trees.TREES.small.size() == 3 and Decor.Trees.FALLEN.size() >= 4,
		"every standing tree's stem fits its size, with three crowns each, and there are four fallen ones")


func _free_wood() -> void:
	_reset("flint_axe")
	w.points["Ann"] = 0
	for size in ["small", "medium", "big"]:
		var tree := _one(size)
		_swing_at(ann, tree)
		check(w.S.chips.is_empty(), "with 0 points a %s tree can't be cut" % size)
	var logs := 0
	var uses: int = ann.slots[0].uses
	for look in [0, 2]:
		var tree := _one("fallen", look)
		ann["sxp"] = 0   # the first tree's XP must not speed up the second
		ann.xp = {}
		var n := _until_down(ann, tree)
		if n != 4:
			print("DBG n=", n, " look=", look, " xp=", ann.get("xp"), " sxp=", ann.get("sxp"), " tree=", tree)
		check(n == 4, "with 0 points a flint axe cuts a fallen dry tree in 4 swings")
	logs = _on_ground("log").size()
	check(logs == 2 and logs >= T.BUILDS.crafting_table.cost.log and w.points["Ann"] == 0, "two of them give the logs for a crafting table, for no points")
	check(_on_ground("palm_leaf").is_empty() and _on_ground("resin").is_empty() and ann.slots[0].uses == uses - 2, "no leaves or resin, and one use of the axe each")
	check(_on_ground("log").all(func(g): return w.map.walkable(g.pos)), "the logs lie where they can be picked up")


func _medium_and_small() -> void:
	for size in ["small", "medium"]:
		_reset("flint_axe")
		var tree := _one(size)
		var swings := _until_down(ann, tree)
		check(swings == {"small": 8, "medium": 14}[size], "a flint axe fells a %s tree in %d swings" % [size, swings])
		check(_on_ground("log").size() == T.TREE_SIZES[size].logs and ann.slots[0].uses == 30 - T.TREE_SIZES[size].wear, "%s: its logs and wear" % size)
		check(ann.hp == 100.0 and _on_ground("log").all(func(g): return g.pos.y < ann.pos.y + 40.0), "it falls away and hurts nobody")
	_reset()
	var big := _one("big", 0)
	_swing(ann, big)
	var told: bool = w.told_big.has(big.key)
	check(told, "someone alone at a big tree is told it takes two")


func _fallen() -> void:
	_reset()
	var tree := _one("fallen", 0)
	check(tree.circles.size() == 3 and tree.circles.all(func(c): return not w.map.walkable(c[0])), "a fallen tree blocks along its length")
	check(not w.map.decor.under_canopy(tree.pos), "and hides nobody")
	ann.pos = tree.pos + Vector2(0, 60)
	check(_until_down(ann, tree) == 3 and w.map.walkable(tree.circles[1][0]), "cut up with a stone axe in 3, it is gone")
	w.S.ground.clear()
	w.S.time += T.TREE_SIZES.fallen.days * T.DAY + 10.0
	ann.pos = tree.pos + Vector2(300, 0)
	bob.pos = tree.pos + Vector2(2000, 0)
	cat.pos = bob.pos
	w._spoil()
	check(w.S.cut.has(tree.key), "it does not come back while someone is near enough to see")
	ann.pos = tree.pos + Vector2(T.FALLEN_UNSEEN + 50.0, 0)
	w._spoil()
	check(not w.S.cut.has(tree.key), "and comes back when nobody is")


func _old_island() -> void:
	_reset()
	var tree := _one("small")
	var other := _one("medium")
	w.S.builds.append({"id": 9100, "kind": "campfire", "pos": tree.pos, "owner": "Ann", "cost": {}, "need": {}, "paid": 0, "placed": w.S.time, "done": true, "fuel": 0.0, "out": true})
	w.S.stashes.append({"id": 9101, "kind": "chest", "owner": "Bob", "pos": w.map.test_ground, "items": []})
	w.S.ground.append({"id": 9102, "pos": w.map.test_ground + Vector2(60, 0), "item": w._new_item("log")})
	w.set_cut(other.key, w.S.time, false)
	w.S.erase("tree_layout")
	w._save()
	w.S = {}
	w._load_or_new()
	_people()
	check(w.S.builds.size() == 1 and w.S.stashes.size() == 1 and w.S.ground.any(func(g): return g.item.type == "log"), "an old island keeps its builds, stashes and logs")
	check(w.S.cut.is_empty() and w.S.treeless.has(tree.key) and w.map.walkable(tree.pos + Vector2(10, 0)), "all trees stand again, but none where something is built")
	check(not w.map.decor.trees_near(tree.pos, 20.0).any(func(tr): return tr.key == tree.key), "not even a stump there")
	var once: Dictionary = w.S.treeless.duplicate()
	w.set_cut(other.key, w.S.time, false)
	w._save()
	w.S = {}
	w._load_or_new()
	_people()
	check(w.S.treeless == once and w.S.cut.has(other.key), "a second load changes nothing more")
	w.S.builds.clear()
	w.S.ground.clear()
	for p in w.S.players.values():
		p.pos = w.map.test_ground
	w._spoil()
	check(not w.S.treeless.has(tree.key), "the tree is back once the place is free")
	w.S.stashes.clear()


func _art() -> void:
	var used: Array = []
	for dir in ["res://scripts", "res://scripts/islands"]:
		for f in DirAccess.get_files_at(dir):
			if f.ends_with(".gd") and "spots/small_tree" in FileAccess.get_file_as_string(dir + "/" + f):
				used.append(f)
	check(used.is_empty() and not FileAccess.file_exists("res://art/spots/small_tree.png"), "the old small tree picture is used nowhere")
	for g in load("res://scripts/islands/groups.gd").GROUPS.values():
		check(not ([g.large] + g.mids + g.smalls).any(func(n): return n.begins_with("fallen_log")), "no fallen trunk is only scenery")


# --- where they grow, on sector 1 --------------------------------------------

func _sector() -> void:
	var IslandMap = World.IslandMap
	var m = IslandMap.new("sector1")
	var again = IslandMap.new("sector1")     # a second copy, as a client would build it
	var walk8: float = T.MOVE_SPEED * 8.0
	var walk12: float = T.MOVE_SPEED * 12.0
	var walk15: float = T.MOVE_SPEED * 15.0

	# spacing, on every square around the spawn and in the Great Forest, across square edges
	var apart_ok := true
	var same := true
	var counts := {}
	for centre in [m.spawns[0], Vector2(7253, 12878) * m.scale, Vector2(5300, 4700) * m.scale]:
		var list: Array = m.decor.trees_near(centre, 1800.0)
		for a in list:
			counts[a.size] = int(counts.get(a.size, 0)) + 1
		for i in list.size():
			for j in range(i + 1, list.size()):
				var a: Dictionary = list[i]
				var b: Dictionary = list[j]
				var d: float = a.pos.distance_to(b.pos)
				var pair := [a.size, b.size]
				var least := 0.0
				if pair == ["big", "big"]:
					least = 210.0
				elif "fallen" in pair:
					least = 100.0 if pair != ["fallen", "fallen"] else 0.0
				elif "small" in pair:
					least = 70.0
				else:
					least = 110.0
				if d < least - 1.5:
					apart_ok = false
					print("  too close: ", pair, " ", d, " at ", a.pos)
		var k := Vector2i((centre / m.decor.CELL).floor())
		for off in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1)]:
			same = same and m.decor.describe(k + off) == again.decor.describe(k + off)
	print("  trees round three places: ", counts)
	check(apart_ok, "trees keep their distances, big ones the widest")
	check(same, "server and client grow the same trees, fallen ones too")

	# walking time: from inland ground to wood, sampled over the whole sector
	var box: Rect2 = m.bounds
	var places := 0
	var near_wood := 0
	var near_medium := 0
	for y in range(1, 60):
		for x in range(1, 60):
			var p: Vector2 = box.position + box.size * Vector2(x, y) / 60.0
			if not m.inside(p) or not m.natural_ground(p) or not m.decor.ground_at(p) in ["grass", "forest"]:
				continue
			places += 1
			var list: Array = m.decor.trees_near(p, walk12)
			if list.any(func(t): return t.size in ["small", "fallen"] and t.pos.distance_to(p) <= walk8):
				near_wood += 1
			if list.any(func(t): return t.size == "medium"):
				near_medium += 1
	print("  inland places %d: wood within 8 s %d, medium within 12 s %d" % [places, near_wood, near_medium])
	check(places > 150 and near_wood >= places * 0.95, "from 95% of inland ground a small or fallen tree is 8 s away")
	check(near_medium >= places * 0.95, "and a medium tree 12 s away")
	for s in m.spawns:
		var logs: int = m.decor.trees_near(s, walk15).filter(func(t): return t.size == "fallen").size()
		check(logs >= 3, "each start point has 3 fallen dry trees within 15 s (%d)" % logs)

	# nothing to eat or drink is shut in
	var shut := 0
	for th in m.things:
		if m.inside(th.stand) and th.def.get("block", 0.0) == 0.0 and th.def.has("res") and not m.walkable(th.stand):
			shut += 1
			print("  cannot stand at ", th.kind, " ", th.stand)
	check(shut == 0, "every food and water place can still be stood at")
	for s in m.spawns:
		check(m.walkable(s), "every start point is free")
	m.decor.finish()
	again.decor.finish()
