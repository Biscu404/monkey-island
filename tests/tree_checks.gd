extends RefCounted
## Cutting trees down: the giants (two axes), the fall, what it leaves and how it grows back.
## Run by selftest.gd, on the small test island.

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
	w.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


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


## The three giants placed for testing: 0 kapok, 1 fig, 2 almond.
func _giant(species: int) -> Dictionary:
	for tree in w.map.decor.trees_near(Vector2(2400, 2000), 700.0) + w.map.decor.trees_near(Vector2(2400, 2000), 700.0):
		if tree.giant and w.map.decor.species_at(tree.key) == species and tree.pos.y < 2100 and tree.pos.x > 1900:
			return tree
	return {}


## One swing of `p`'s axe from `side` of the tree.
func _swing(p: Dictionary, tree: Dictionary, side := -1.0) -> void:
	p.pos = tree.pos + Vector2(side * 50.0, 0)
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
	check(not tree.is_empty() and not _giant(1).is_empty() and not _giant(2).is_empty(), "the small island has one giant of each kind")
	_swings(ann, tree, 12)
	check(_cut_of(ann, tree) == T.GIANT_ONE_MOST and w.S.falls.is_empty(), "one survivor cuts half of a giant in 12 swings")
	var uses: int = ann.slots[0].uses
	w.S.fx.clear()
	_swings(ann, tree, 3)
	check(_cut_of(ann, tree) == T.GIANT_ONE_MOST and w.S.fx.any(func(f): return f.kind == "bounce") and ann.slots[0].uses == uses, "then the axe bounces off")
	_swings(bob, tree, 6, 1.0)
	bob.pos = w.map.test_ground   # a swing that reaches him would never cut
	_swings(cat, tree, 5, 1.0)
	check(w.S.falls.is_empty(), "three can share the work")
	_swing(cat, tree, 1.0)
	check(w.S.falls.size() == 1 and w.S.falls[0].side == -1.0, "it falls to the side of the first cut")
	check(ann.slots[0].uses == 60 - T.GIANT_WEAR and bob.slots[0].uses == 60 - T.GIANT_WEAR and cat.slots[0].uses == 60 - T.GIANT_WEAR, "each axe that cut wears 5 uses")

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
	check(Felling.most(ann, "stone_axe", true) == T.GIANT_ONE_MOST and not T.TOOLS.stone_axe.get("fells_alone", false), "no axe can fell alone yet")
	_swings(ann, tree, 3)
	Felling.tick(w, T.CUT_HEAL_SECS + 1.0)
	check(w.S.chips.is_empty(), "a cut left alone closes up")


func _points_and_fights() -> void:
	_reset()
	var tree := _giant(1)
	_swings(ann, tree, 5)
	check(w.points["Ann"] == 17, "a giant costs 3 points, charged once")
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
			check(w.S.cut.has(tree.key) and w.S.big.has(tree.key) and logs.size() == T.GIANT_LOGS, "the giant is down: exactly 20 logs")
			check(logs.all(func(g): return w.map.walkable(g.pos) and g.pos.x < tree.pos.x), "all logs lie on open ground along the fall")
			check(not w.map.walkable(tree.pos), "its stump still blocks")
	check(counts.keys().all(func(k): return k >= 2 and k <= 4) and counts.size() == 3, "2 to 4 leaves (%s)" % [counts.keys()])
	check(T.ITEMS.palm_leaf.label == "Leaf", "the item is just called Leaf")

	# beside water and buildings: still 20 logs, none in the water or in a build
	_reset()
	var lake := _giant(1)
	w.S.builds.append({"id": 9002, "kind": "campfire", "pos": lake.pos + Vector2(120, 0), "owner": "Ann", "need": {}, "done": true, "fuel": 0.0, "out": true})
	for i in 5:
		Felling.land(w, {"key": Vector2i(2930, 1900), "giant": true, "side": -1.0}, false)
	var logs := _on_ground("log")
	check(logs.size() == 5 * T.GIANT_LOGS and logs.all(func(g): return w.map.walkable(g.pos)), "beside the lake every log is on dry ground")
	_reset()
	w.S.builds.append({"id": 9002, "kind": "campfire", "pos": lake.pos + Vector2(120, 0), "owner": "Ann", "need": {}, "done": true, "fuel": 0.0, "out": true})
	Felling.land(w, {"key": lake.key, "giant": true, "side": 1.0}, false)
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
	check(ann.hp == 100.0 and _on_ground("log").size() == T.GIANT_LOGS, "with \"falling trees hurt\" off it only falls")


func _roof() -> void:
	_reset()
	var tree := _giant(2)
	var under: Vector2 = tree.pos + Vector2(0, -90)
	check(w.map.decor.under_canopy(under), "its leaves hide you")
	_fell(tree)
	_land()
	check(not w.map.decor.under_canopy(under) and w.map.decor.holes_in(Rect2(tree.pos - Vector2(300, 300), Vector2(600, 600))).size() == 1, "the hole in the roof shows people")
	ann.pos = tree.pos + Vector2(-60, 0)
	check(w.find_target(ann.pos, "Ann").get("kind", "") != "tree", "a stump can't be cut")


func _regrow() -> void:
	_reset()
	var tree := _giant(0)
	_fell(tree)
	_land()
	w.S.time += T.TREE_REGROW_DAYS * T.DAY + 10.0
	w._spoil()
	check(w.S.cut.has(tree.key), "a giant is not back after 3 days")
	w.S.time += (T.GIANT_REGROW_DAYS - T.TREE_REGROW_DAYS) * T.DAY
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
	check(out.x < tree.pos.x - 40.0, "who is inside can walk out")
	var back := out
	for i in 30:
		back = w.map.move(back, Vector2(3, 0))
	check(back.x <= tree.pos.x - 21.0, "and not in again")
	check(not w.map.walkable(tree.pos), "the trunk is solid")


func _saving() -> void:
	_reset()
	var tree := _giant(0)
	var other := _giant(1)
	_fell(tree)
	_land()
	_swings(ann, other, 3)
	var where: Vector2 = w.map.decor.trees_near(tree.pos + Vector2(0, -100), 800.0)[0].pos
	var third := _giant(2)
	_fell(third)     # saved in mid fall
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
